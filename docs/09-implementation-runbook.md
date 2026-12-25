# 9. AWS implementation runbook

The planned build is now deployed through the CloudFormation templates in `infra/`. Use `scripts/deploy.ps1` for the guarded deployment and `scripts/verify.ps1` for repeatable live checks. The steps below describe the resource choices and the manual evidence review; actual results are recorded in the implementation log and evidence register.

## 9.1 Local tooling and authentication

### Current verified state

- AWS CLI 2.44.8 is installed for the current Windows user from the official AWS installer (Amazon Web Services [AWS], n.d.-j).
- The command aws --version succeeded.
- The AWS project is provisioned in eu-north-1 (Stockholm).
- The `ecobuy-poc` profile authenticated successfully through `aws login`; STS confirmed the intended project account. The profile Region is `eu-north-1`.
- The account plan is Free/Active and expires on 19 June 2027. The Free Tier usage API returned no usage rows at baseline. No AWS Budget was found.
- A read-only inventory found no pre-existing EcoBuy resources in the scoped S3, Lambda, DynamoDB, API Gateway, and CloudFront checks.
- The `ecobuy-poc-assets` and `ecobuy-poc` CloudFormation stacks are `CREATE_COMPLETE`. CloudFront is `Deployed`; the storefront and API checks passed. See LIVE-001 and the sanitized verification JSON.
- The last observed account-level daily Cost Explorer result was USD 0.00 for 25 December 2026; this is not a final monthly project cost. No AWS Budget exists.

### Sign-in

The AWS CLI is installed under the current Windows user and the user PATH contains its install directory. If an already-open terminal does not find aws, close and reopen PowerShell so it reloads the updated PATH. The current Codex shell did not inherit that user PATH, but the installed executable reports version 2.44.8.

1. In a PowerShell or Windows Terminal session, run aws login --profile ecobuy-poc --region eu-north-1.
2. Complete the AWS browser-based sign-in using the account identity that owns the student project account. If AWS Sign-ins opens and lists existing projects, select the intended project/account to authorize the CLI session, then return to the terminal (AWS, n.d.-l).
3. Return to the terminal and run aws sts get-caller-identity --profile ecobuy-poc.
4. Confirm the returned account is the intended account. Do not paste credentials or session tokens into chat, Markdown files, or Git.
5. If the account uses IAM Identity Center instead, use the assigned start URL and SSO Region with aws configure sso, then run aws sso login --profile PROFILE_NAME.

The browser sign-in is complete and the expected account was confirmed with STS. AWS documents browser-based CLI sign-in and temporary credentials for local development (Amazon Web Services [AWS], n.d.-l). Do not create or use root access keys. Do not continue to resource creation if the account identity changes or the role lacks permission.

## 9.2 Pre-deployment gates

- [x] Confirm the student has permission to use this AWS project account for the PoC.
- [x] Confirm the account plan and supported services. Account plan is Free/Active; no credit balance was returned; no AWS Budget exists. Do not upgrade the account for this PoC (AWS, n.d.-b, n.d.-s).
- [x] Confirm primary Region: eu-north-1 (Stockholm), and verify that the AWS project is provisioned there.
- [x] Confirm the project plan supports S3, CloudFront, API Gateway, Lambda, DynamoDB, CloudWatch, IAM, and AWS Budgets (AWS, n.d.-s).
- [ ] Confirm a cost estimate for the actual service settings and small demo traffic.
- [x] Record that no AWS Budget exists and that the PoC remains on the Free account plan. Do not represent a USD 1 Budget or alert as configured.
- [ ] Verify root MFA and use the least-privilege working identity.
- [ ] Establish a resource naming/tagging convention.
- [x] Save the sanitized baseline evidence register as PRE-001.

## 9.3 Build order

The actual deployment ran through `scripts/deploy.ps1` and the two templates in `infra/`. The private package bucket was created first; then the main stack created the table, execution role, Lambda function, HTTP API, private website bucket, OAC, and CloudFront distribution. The script seeded four synthetic products and uploaded the storefront. `scripts/verify.ps1` then tested the live endpoints and data path.

### Step 1 — Create project inventory

Record proposed resource names, Region, owner, tag values, expected deletion date, and service purpose. Use an EcoBuyPoC project tag.

### Step 2 — Create DynamoDB table

1. In eu-north-1, create a table named EcoBuyPoC.
2. Define partition key PK (string) and sort key SK (string).
3. Select on-demand capacity, if available and cost-approved.
4. Confirm DynamoDB encryption at rest. Record the default AWS-owned key; do not create a customer-managed KMS key for this synthetic-data PoC (AWS, n.d.-g).
5. Add a few synthetic catalogue records using PK=CATALOG and SK=PRODUCT#product-id. Match the attributes and numeric priceCents values in src/lambda/seed-data.example.json.
6. Record the table ARN privately in the working environment, not in public portfolio screenshots.

### Step 3 — Create the Lambda execution role

1. Create a role trusted by AWS Lambda.
2. Attach only the log-write permissions required by the chosen function/log group.
3. Allow DynamoDB Query, GetItem, and PutItem only on the EcoBuyPoC table.
4. Do not attach administrator or broad full-access policies.
5. Capture the policy summary with sensitive identifiers redacted.

### Step 4 — Create the Lambda function

1. Select Node.js 24.x if it remains supported in the Region on the deployment date; confirm the current runtime list before creation (AWS, n.d.-k).
2. Use the proposed handler in src/lambda/index.mjs and set its handler name to index.handler.
3. From the project root, install the declared production dependencies and create the deployment ZIP:

~~~powershell
Set-Location .\src\lambda
npm ci --omit=dev
tar.exe -a -c -f ecobuy-lambda.deploy.zip index.mjs package.json package-lock.json node_modules
~~~

The ZIP must contain index.mjs, package.json, package-lock.json, and node_modules at its root. Upload it through the Lambda console's code upload option. The ZIP and node_modules are excluded from Git; keep package-lock.json as the dependency record.
4. Set the TABLE_NAME environment variable to the actual EcoBuyPoC table name.
5. Validate request fields and quantities; reject unexpected fields. Do not log request payloads.
6. Return a generated order ID and a clear demo-only status.
7. Set a short, appropriate timeout and small memory setting, then record the actual configuration.

### Step 5 — Create API Gateway HTTP API

1. Create an HTTP API in eu-north-1.
2. Integrate the API with Lambda.
3. Create routes for GET /products and POST /demo-orders, with a Lambda proxy integration using payload format version 2.0 (AWS, n.d.-f).
4. Create the $default stage with auto-deploy so the base API URL matches the frontend config format.
5. Confirm the endpoint uses HTTPS and save its URL in the private project record.
6. Set reasonable throttling and keep request validation in the application.
7. Configure CORS after the CloudFront distribution is available: allow only that storefront origin, GET and POST, and the Accept and Content-Type headers. API Gateway handles preflight OPTIONS requests when CORS is configured (AWS, n.d.-e).

### Step 6 — Create the S3 static-content bucket

1. Create a uniquely named S3 bucket in the selected Region.
2. Keep Block Public Access enabled.
3. Confirm default encryption.
4. Copy src/web/config.example.js to the local ignored src/web/config.js and set the API base URL. Upload index.html, styles.css, app.js, and config.js from src/web. Do not upload the placeholder API URL from config.example.js. The current storefront uses CSS product tiles and has no image files; add only owned or licensed images if the scope later changes.
5. Do not configure public website access for this design.

### Step 7 — Create CloudFront distribution with OAC

1. Create a CloudFront distribution using the S3 bucket REST endpoint as origin.
2. Enable Origin Access Control and signed requests.
3. Apply the distribution-scoped bucket policy generated or documented by the console.
4. Set the default root object to index.html.
5. Require HTTPS for viewer access.
6. Use a cache policy suitable for static objects. Avoid caching dynamic API responses in this PoC.
7. Record propagation time and verify the site after distribution deployment.
8. Add the deployed CloudFront origin to API Gateway's CORS allow-origin list, then confirm the browser can call the API.

### Step 8 — Monitoring

1. Confirm standard API Gateway request, latency, 4xx, and 5xx metrics are visible.
2. Confirm Lambda Invocations, Duration, Errors, and Throttles are visible.
3. Set a short log retention period.
4. Add only the alarms or dashboard options that fit the cost estimate.
5. Capture a time range and actual metric values after the demo requests.

### Step 9 — Verify and record

Follow the acceptance checks in 10-verification-and-evidence.md. Store each screenshot under the agreed private evidence folder and add its ID, timestamp, and result to the register.

### Step 10 — Cleanup

After evidence capture, disable the CloudFront distribution, save the change, and wait until its status is Deployed. Then delete the distribution and wait for deletion to finish. Empty and delete the S3 bucket. Delete the API, Lambda function, DynamoDB table, and dedicated log group; remove project alarms or dashboards, then remove the Lambda role's project policies and the role when unused. Delete the PoC budget if it is no longer needed. Review billing and record every removed or intentionally retained resource in the cleanup inventory. Confirm no project resource remains that can incur charges.

## 9.4 Implementation log

| Date/time | Step | Resource | Actual outcome | Evidence ID | Issue/decision |
|---|---|---|---|---|---|
| 25 Dec 2026 | Deploy and verify | CloudFormation stacks `ecobuy-poc-assets`, `ecobuy-poc` | CloudFront `Deployed`; site/API pass; four products; mock order stored/read back; S3 direct request denied | LIVE-001 | DynamoDB uses its default at-rest encryption; explicit `SSEType: AES256` was rejected and removed from the template |
| [fill] | [fill] | [fill] | [fill] | [fill] | [fill] |
