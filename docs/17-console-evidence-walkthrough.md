# 17. AWS Console evidence walkthrough

## 17.1 Purpose

The PoC was deployed and verified through the AWS CLI. This walkthrough collects the Console screenshots requested by the assignment so the report can show the actual deployed services and configuration. The screenshots supplement the CLI evidence; they do not replace the verification results already recorded.

## 17.2 Before capturing

1. Open the AWS Console using the same project sign-in that has access to the EcoBuy resources.
2. Set the Region selector to **Europe (Stockholm) `eu-north-1`** for regional services. CloudFront is global.
3. If the sign-in page shows a region mismatch, the project is assigned to `eu-north-1`. The matching CLI command is `aws login --profile ecobuy-poc --region eu-north-1`. The CLI profile is already authenticated and the deployed stack is healthy, so do not create another sign-in unless the CLI reports that the session expired.
4. Capture PNG screenshots at 1920x1080 or higher; use 2560x1440 when the display supports it. Keep text readable and include the relevant service name, resource name, and configuration in the frame. Do not upscale a smaller screenshot.
5. Save untouched originals under `evidence/aws/private/console/`. Create reviewed copies under `evidence/aws/report-ready/`. Redact the AWS account number, personal email, session or order identifiers, and any unrelated browser tabs from copies intended for the report or public portfolio.
6. Do not edit values or combine separate console screens into a screenshot that could imply a configuration that was not actually shown.

## 17.3 Capture sequence

| Evidence ID | Console path and resource | Show in the screenshot | Caption and limitation |
|---|---|---|---|
| E-00 | CloudFormation, Stacks, `ecobuy-poc` and `ecobuy-poc-assets` | Both stack names and their `CREATE_COMPLETE` status | Use the stack list or capture each stack status page separately. Capture a fresh view. |
| E-01A | S3, bucket `ecobuy-poc-storefrontbucket-xpskypi1hldj`, Permissions | All four bucket level Block Public Access settings | Supports the private storefront origin. Do not change any setting. |
| E-01B | S3, bucket `ecobuy-poc-storefrontbucket-xpskypi1hldj`, Properties | Region and default encryption set to AES256 | Supports the encrypted storage design. Do not change any setting. |
| E-02 | CloudFront, distribution `E1NMK3B9104AI8`, General and Origins tabs | Deployed status, HTTPS behavior, S3 origin, and Origin Access Control | CloudFront is a global service; the Region selector does not apply to the distribution. |
| E-03 | Lambda, function `ecobuy-poc-api`, Configuration | Runtime, architecture, memory, timeout, and execution role | Shows the deployed compute configuration. |
| E-04 | IAM, Roles, role attached to `ecobuy-poc-api` | Allowed DynamoDB actions and the table/log-group scope | The role ARN contains an account number. Keep the original private and redact that number in the report copy. |
| E-05 | API Gateway, HTTP API `t6ksm1hx60`, Routes and Stages | `GET /products`, `POST /demo-orders`, Lambda integration, and stage throttling | Shows the API surface and configured request limit. |
| E-06 | DynamoDB, table `ecobuy-poc-catalog-orders` | Table status, on-demand capacity mode, and synthetic records | Do not expose real personal data. Only the demo catalogue and mock order belong in this PoC. |
| E-07 | Browser, `https://d17lpky83qiyj0.cloudfront.net/` | The loaded storefront and a visible product catalogue | Demonstrates the live user-facing page. |
| E-08 | Browser, open `https://t6ksm1hx60.execute-api.eu-north-1.amazonaws.com/products` | HTTP response with the four synthetic products | Caption this as a functional smoke check, not a load or performance test. |
| E-09 | CloudWatch, Lambda/API metrics for the EcoBuy smoke-test period | Invocation/request count, errors, and time range | The captured sample is small: it records smoke-test behavior only and does not prove peak capacity. |
| E-10 | Billing and Cost Management, Cost Explorer and Budgets | Cost date/range and account-level amount; Budgets list showing whether a budget exists | Redact account identifiers. The recorded USD 0.00 is a daily account-level snapshot, not a final monthly EcoBuy bill. No AWS Budget was configured at the recorded baseline. |
| E-11 | CloudFormation, Stacks and resource inventory | Current stack/resource state | Resources are intentionally retained for the live PoC. Do not caption this as successful cleanup; the cleanup decision remains open. |

## 17.4 File names and register update

Use descriptive names such as `E-01A-s3-public-access-original.png` and `E-01B-s3-encryption-original.png` for private originals. Use matching names ending in `report.png` for reviewed copies. Add capture time, resource, result supported, and redaction status to the evidence register in [10-verification-and-evidence.md](10-verification-and-evidence.md). Keep the original screenshots out of public GitHub.

## 17.5 Final screenshot review

- Confirm the image is legible at normal report size and does not show a loading state or stale error.
- Confirm the console Region and resource name agree with the report.
- Confirm every caption states the actual result and its scope.
- Confirm redaction did not hide the service setting that the screenshot is intended to prove.
- Recheck `.gitignore` before any GitHub publication. Private evidence and unredacted originals must not be committed.
