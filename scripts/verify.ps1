param(
    [string]$Profile = 'ecobuy-poc',
    [string]$Region = 'eu-north-1'
)

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$awsPath = Join-Path $env:LOCALAPPDATA 'Programs\Amazon\AWSCLIV2\aws.exe'
if (-not [System.IO.File]::Exists($awsPath)) {
    $awsCommand = Get-Command aws -ErrorAction SilentlyContinue
    if ($awsCommand) {
        $awsPath = $awsCommand.Source
    } else {
        throw 'AWS CLI was not found. Install AWS CLI v2 or reopen PowerShell after updating PATH.'
    }
}

$planRaw = & $awsPath freetier get-account-plan-state --profile $Profile --region us-east-1 --query '{Plan:accountPlanType,Status:accountPlanStatus}' --output json --no-cli-pager
if ($LASTEXITCODE -ne 0) { throw 'Could not verify the AWS Free account plan.' }
$plan = ($planRaw -join "`n") | ConvertFrom-Json
if ($plan.Plan -ne 'FREE' -or $plan.Status -ne 'ACTIVE') {
    throw "Verification stopped because the account plan is not active Free (plan=$($plan.Plan), status=$($plan.Status))."
}

$stackRaw = & $awsPath cloudformation describe-stacks --stack-name ecobuy-poc --profile $Profile --region $Region --output json --no-cli-pager
if ($LASTEXITCODE -ne 0) { throw 'Could not read the deployed EcoBuy stack outputs.' }
$stack = ($stackRaw -join "`n") | ConvertFrom-Json
$outputs = @{}
foreach ($output in $stack.Stacks[0].Outputs) {
    $outputs[$output.OutputKey] = $output.OutputValue
}

$distributionStatus = & $awsPath cloudfront get-distribution --id $outputs.StorefrontDistributionId --profile $Profile --region $Region --query 'Distribution.Status' --output text --no-cli-pager
if ($LASTEXITCODE -ne 0 -or $distributionStatus -ne 'Deployed') {
    throw "CloudFront is not deployed yet (status=$distributionStatus)."
}

$siteResponse = Invoke-WebRequest -Uri $outputs.StorefrontUrl -UseBasicParsing -Method Get
$catalogue = Invoke-RestMethod -Uri "$($outputs.ApiBaseUrl)/products" -UseBasicParsing -Method Get
$preflight = Invoke-WebRequest -Uri "$($outputs.ApiBaseUrl)/products" -UseBasicParsing -Method Options -Headers @{
    Origin = $outputs.StorefrontUrl
    'Access-Control-Request-Method' = 'GET'
    'Access-Control-Request-Headers' = 'content-type'
}
if ($preflight.StatusCode -notin @(200, 204)) { throw "CORS preflight failed with HTTP $($preflight.StatusCode)." }
$corsOrigin = $preflight.Headers['Access-Control-Allow-Origin']
if ($corsOrigin -ne $outputs.StorefrontUrl) { throw 'CORS did not allow the deployed storefront origin.' }

$requestBody = @{ items = @(
    @{ productId = 'reusable-bottle'; quantity = 1 },
    @{ productId = 'bamboo-brush'; quantity = 2 }
) } | ConvertTo-Json -Compress
$orderResponse = Invoke-WebRequest -Uri "$($outputs.ApiBaseUrl)/demo-orders" -UseBasicParsing -Method Post -ContentType 'application/json' -Body $requestBody
if ($orderResponse.StatusCode -ne 201) { throw "Mock order request returned HTTP $($orderResponse.StatusCode)." }
$order = $orderResponse.Content | ConvertFrom-Json

$keyObject = @{
    PK = @{ S = "ORDER#$($order.orderId)" }
    SK = @{ S = 'META' }
}
$keyJson = $keyObject | ConvertTo-Json -Compress -Depth 4
$keyFile = Join-Path ([System.IO.Path]::GetTempPath()) ("ecobuy-order-readback-{0}.json" -f [guid]::NewGuid().ToString('N'))
[System.IO.File]::WriteAllText($keyFile, $keyJson, [System.Text.UTF8Encoding]::new($false))
try {
    $storedRaw = & $awsPath dynamodb get-item --table-name $outputs.CatalogOrdersTableName --key "file://$keyFile" --profile $Profile --region $Region --query 'Item.{Status:status.S,TotalCents:totalCents.N}' --output json --no-cli-pager
    if ($LASTEXITCODE -ne 0) { throw 'DynamoDB order readback failed.' }
} finally {
    [System.IO.File]::Delete($keyFile)
}
$stored = ($storedRaw -join "`n") | ConvertFrom-Json
if ($stored.Status -ne 'DEMO' -or [int]$stored.TotalCents -ne [int]$order.totalCents) {
    throw 'The DynamoDB order readback did not match the API response.'
}

$directS3Url = "https://$($outputs.StorefrontBucketName).s3.$Region.amazonaws.com/index.html"
try {
    $directS3Response = Invoke-WebRequest -Uri $directS3Url -UseBasicParsing -Method Get -ErrorAction Stop
    $directS3Status = [int]$directS3Response.StatusCode
} catch {
    if ($_.Exception.Response) {
        $directS3Status = [int]$_.Exception.Response.StatusCode
    } else {
        throw 'The direct S3 access check did not return an HTTP response.'
    }
}
if ($directS3Status -ne 403) { throw "Direct S3 access returned HTTP $directS3Status instead of 403." }

$verification = [ordered]@{
    CapturedAtUtc = [DateTimeOffset]::UtcNow.ToString('yyyy-MM-ddTHH:mm:ssZ')
    AccountPlan = $plan.Plan
    AccountPlanStatus = $plan.Status
    Region = $Region
    CloudFrontStatus = $distributionStatus
    StorefrontHttpStatus = [int]$siteResponse.StatusCode
    CatalogueHttpStatus = 200
    ProductCount = @($catalogue.products).Count
    CorsPreflightHttpStatus = [int]$preflight.StatusCode
    CorsOriginMatchesStorefront = $true
    MockOrderHttpStatus = [int]$orderResponse.StatusCode
    DynamoDbReadbackStatus = $stored.Status
    DynamoDbReadbackTotalCents = [int]$stored.TotalCents
    DirectS3HttpStatus = $directS3Status
}
if ($verification.ProductCount -ne 4) { throw "Expected four seeded products; found $($verification.ProductCount)." }

$evidencePath = Join-Path $repoRoot 'evidence\aws\cli\latest-verification.json'
$verificationJson = $verification | ConvertTo-Json -Depth 5
[System.IO.File]::WriteAllText($evidencePath, $verificationJson, [System.Text.UTF8Encoding]::new($false))
$verificationJson | Write-Output
