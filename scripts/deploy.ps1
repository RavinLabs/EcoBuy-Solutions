param(
    [string]$Profile = 'ecobuy-poc',
    [string]$Region = 'eu-north-1'
)

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$awsPath = Join-Path $env:LOCALAPPDATA 'Programs\Amazon\AWSCLIV2\aws.exe'
if (-not (Test-Path -LiteralPath $awsPath)) {
    $awsCommand = Get-Command aws -ErrorAction SilentlyContinue
    if ($awsCommand) {
        $awsPath = $awsCommand.Source
    } else {
        throw 'AWS CLI was not found. Install AWS CLI v2 or reopen PowerShell after updating PATH.'
    }
}

function Invoke-Aws {
    param(
        [Parameter(Mandatory = $true)][string]$Service,
        [Parameter(Mandatory = $true)][string]$Operation,
        [Parameter()][string[]]$Arguments = @(),
        [Parameter()][string]$CommandRegion = $Region,
        [switch]$Capture
    )

    if ($Capture) {
        $result = & $script:awsPath $Service $Operation @Arguments --profile $script:Profile --region $CommandRegion --no-cli-pager
    } else {
        & $script:awsPath $Service $Operation @Arguments --profile $script:Profile --region $CommandRegion --no-cli-pager
    }
    if ($LASTEXITCODE -ne 0) {
        throw "AWS CLI command failed: $Service $Operation (exit $LASTEXITCODE). Review the AWS CLI output above."
    }
    if ($Capture) {
        return $result
    }
    return $null
}

$planJson = Invoke-Aws -Service freetier -Operation get-account-plan-state -CommandRegion us-east-1 -Arguments @('--query', '{Plan:accountPlanType,Status:accountPlanStatus,Expires:accountPlanExpirationDate}', '--output', 'json') -Capture
$plan = ($planJson -join "`n") | ConvertFrom-Json
if ($plan.Plan -ne 'FREE' -or $plan.Status -ne 'ACTIVE') {
    throw "Deployment stopped: expected an active Free account plan; received plan '$($plan.Plan)' with status '$($plan.Status)'."
}
$planExpiry = [DateTimeOffset]::Parse([string]$plan.Expires)
if ($planExpiry -le [DateTimeOffset]::UtcNow.AddDays(30)) {
    throw "Deployment stopped: the Free account plan expires within 30 days ($($planExpiry.ToString('yyyy-MM-dd')))."
}

$identity = Invoke-Aws -Service sts -Operation get-caller-identity -Arguments @('--query', 'Account', '--output', 'text') -Capture
if ($identity -notmatch '^\d{12}$') {
    throw 'Deployment stopped: STS did not return a valid AWS account identifier.'
}

$lambdaPath = Join-Path $repoRoot 'src\lambda'
$zipPath = Join-Path $lambdaPath 'ecobuy-lambda.deploy.zip'
$nodeModulesPath = Join-Path $lambdaPath 'node_modules'
if (-not [System.IO.Directory]::Exists($nodeModulesPath)) {
    Push-Location -LiteralPath $lambdaPath
    try {
        npm ci --omit=dev --no-audit --no-fund
        if ($LASTEXITCODE -ne 0) { throw 'npm dependency installation failed.' }
    } finally {
        Pop-Location
    }
}
Push-Location -LiteralPath $lambdaPath
try {
    tar.exe -a -c -f $zipPath index.mjs package.json package-lock.json node_modules
    if ($LASTEXITCODE -ne 0) { throw 'Lambda deployment package creation failed.' }
} finally {
    Pop-Location
}

$assetsTemplate = Join-Path $repoRoot 'infra\deployment-assets-bucket.yaml'
$assetsStackName = 'ecobuy-poc-assets'
Invoke-Aws -Service cloudformation -Operation deploy -Arguments @(
    '--template-file', $assetsTemplate,
    '--stack-name', $assetsStackName,
    '--no-fail-on-empty-changeset',
    '--tags', 'Project=EcoBuyPoC', 'Environment=StudentDemo'
)
$assetsStackJson = Invoke-Aws -Service cloudformation -Operation describe-stacks -Arguments @('--stack-name', $assetsStackName, '--output', 'json') -Capture
$assetsStack = ($assetsStackJson -join "`n") | ConvertFrom-Json
$artifactBucket = ($assetsStack.Stacks[0].Outputs | Where-Object OutputKey -eq 'DeploymentAssetsBucketName').OutputValue
if (-not $artifactBucket) { throw 'CloudFormation did not return the deployment-artifact bucket name.' }

$packageHash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
$artifactKey = "lambda/ecobuy-$packageHash.zip"
Invoke-Aws -Service s3 -Operation cp -Arguments @($zipPath, "s3://$artifactBucket/$artifactKey", '--sse', 'AES256')

$mainTemplate = Join-Path $repoRoot 'infra\ecobuy-poc.yaml'
Invoke-Aws -Service cloudformation -Operation deploy -Arguments @(
    '--template-file', $mainTemplate,
    '--stack-name', 'ecobuy-poc',
    '--parameter-overrides',
    "ArtifactBucket=$artifactBucket",
    "ArtifactKey=$artifactKey",
    '--capabilities', 'CAPABILITY_IAM',
    '--no-fail-on-empty-changeset',
    '--tags', 'Project=EcoBuyPoC', 'Environment=StudentDemo'
)

$stackJson = Invoke-Aws -Service cloudformation -Operation describe-stacks -Arguments @('--stack-name', 'ecobuy-poc', '--output', 'json') -Capture
$stack = ($stackJson -join "`n") | ConvertFrom-Json
$outputs = @{}
foreach ($output in $stack.Stacks[0].Outputs) {
    $outputs[$output.OutputKey] = $output.OutputValue
}

$configPath = Join-Path $repoRoot 'src\web\config.js'
$configText = "window.ECOBUY_CONFIG = Object.freeze({ apiBaseUrl: `"$($outputs.ApiBaseUrl)`" });`r`n"
[System.IO.File]::WriteAllText($configPath, $configText, [System.Text.UTF8Encoding]::new($false))

$seedDataPath = Join-Path $lambdaPath 'seed-data.example.json'
$seedItems = Get-Content -LiteralPath $seedDataPath -Raw | ConvertFrom-Json
$writeRequests = @()
foreach ($item in $seedItems) {
    $attributes = @{}
    foreach ($property in $item.PSObject.Properties) {
        if ($property.Value -is [string]) {
            $attributes[$property.Name] = @{ S = $property.Value }
        } elseif ($property.Value -is [int] -or $property.Value -is [long]) {
            $attributes[$property.Name] = @{ N = [string]$property.Value }
        } else {
            throw "Unsupported seed attribute type for $($property.Name)."
        }
    }
    $writeRequests += @{ PutRequest = @{ Item = $attributes } }
}
$seedRequestObject = @{}
$seedRequestObject[$outputs.CatalogOrdersTableName] = $writeRequests
$seedRequest = $seedRequestObject | ConvertTo-Json -Depth 12
$seedFile = Join-Path ([System.IO.Path]::GetTempPath()) ("ecobuy-seed-{0}.json" -f [guid]::NewGuid().ToString('N'))
[System.IO.File]::WriteAllText($seedFile, $seedRequest, [System.Text.UTF8Encoding]::new($false))
try {
    Invoke-Aws -Service dynamodb -Operation batch-write-item -Arguments @('--request-items', "file://$seedFile", '--output', 'json')
} finally {
    Remove-Item -LiteralPath $seedFile -Force -ErrorAction SilentlyContinue
}

$siteBucket = $outputs.StorefrontBucketName
$webPath = Join-Path $repoRoot 'src\web'
$siteObjects = @(
    @{ File = 'index.html'; ContentType = 'text/html; charset=utf-8'; CacheControl = 'public,max-age=300' },
    @{ File = 'styles.css'; ContentType = 'text/css; charset=utf-8'; CacheControl = 'public,max-age=300' },
    @{ File = 'app.js'; ContentType = 'application/javascript; charset=utf-8'; CacheControl = 'public,max-age=300' },
    @{ File = 'config.js'; ContentType = 'application/javascript; charset=utf-8'; CacheControl = 'no-store' }
)
foreach ($siteObject in $siteObjects) {
    $filePath = Join-Path $webPath $siteObject.File
    Invoke-Aws -Service s3 -Operation cp -Arguments @(
        $filePath,
        "s3://$siteBucket/$($siteObject.File)",
        '--content-type', $siteObject.ContentType,
        '--cache-control', $siteObject.CacheControl,
        '--sse', 'AES256'
    )
}

$summary = [ordered]@{
    Plan = $plan.Plan
    PlanStatus = $plan.Status
    Region = $Region
    StorefrontUrl = $outputs.StorefrontUrl
    ApiBaseUrl = $outputs.ApiBaseUrl
    TableName = $outputs.CatalogOrdersTableName
    LambdaFunction = $outputs.ApiFunctionName
}
$summary | ConvertTo-Json | Write-Output
