# LIVE-001 — EcoBuy deployment verification

**Verified:** 25 December 2026<br>
**Region:** `eu-north-1` (Stockholm)<br>
**Account plan:** Free / Active<br>
**Application:** [EcoBuy CloudFront storefront](https://d17lpky83qiyj0.cloudfront.net/)<br>
**Automated result:** [latest-verification.json](latest-verification.json)

## Deployed resources

- CloudFormation stacks: `ecobuy-poc-assets` and `ecobuy-poc`.
- Private S3 storefront bucket with all four Block Public Access settings enabled and SSE-S3 (`AES256`) encryption.
- CloudFront distribution with Origin Access Control, HTTPS redirection, IPv6, and `PriceClass_100`; distribution status was `Deployed`.
- API Gateway HTTP API in `eu-north-1`, with CORS restricted to the CloudFront storefront and stage throttles of 10 requests/second with a burst limit of 20.
- Lambda function `ecobuy-poc-api`, runtime Node.js 24.x, 128 MB memory, 5-second timeout, ARM64 architecture.
- DynamoDB on-demand table `ecobuy-poc-catalog-orders` with synthetic catalogue and mock order records.
- CloudWatch log group for the Lambda function with seven-day retention.

## Live checks

| Check | Result |
|---|---|
| Storefront HTTPS request | HTTP 200 |
| `GET /products` | HTTP 200; four products |
| CORS preflight from the storefront | HTTP 204; allowed origin matched the storefront |
| `POST /demo-orders` | HTTP 201; no payment was taken |
| DynamoDB order readback | Status `DEMO`; total 4,200 cents |
| Anonymous direct request to S3 object | HTTP 403 |
| Lambda role data permissions | `GetItem`, `PutItem`, and `Query`, scoped to the EcoBuy table |
| Lambda role logging permissions | `CreateLogStream` and `PutLogEvents`, scoped to the EcoBuy log group |

## Monitoring and cost snapshot

CloudWatch's last-hour query showed six API Gateway requests, five Lambda invocations, zero Lambda errors, and zero API Gateway 5xx responses. This is a small smoke-test sample, not a capacity or performance benchmark.

Cost Explorer returned USD 0.00 account-level daily UnblendedCost for 25 December 2026 at 02:07 UTC. The value is not project-attributed and does not establish a final one-month cost. The account was on its Free plan and no AWS Budget was configured. See [COST-001](cost-check-2026-12-25.json).

## Encryption note

S3's configured server-side encryption was observed as `AES256`. The table was created without a customer-managed KMS key or an explicit `SSESpecification`; DynamoDB encrypts table data at rest by default with an AWS-owned key. `DescribeTable` did not return an explicit `SSEDescription` in this account, so the encryption mode is documented from the AWS default rather than claimed as a separately observed key ARN (AWS, n.d.-g).

## Evidence limits

This file and its JSON companion are sanitized CLI and HTTP evidence. They contain no account ID, role ARN, endpoint ID, credentials, or order ID. AWS Console screenshots have not been captured yet. These checks do not prove global load capacity, production resilience, end-to-end browser execution, or a full-month cost. The project remains single-Region for API and data services; CloudFront is global. The configured `PriceClass_100` is a cost control and does not use every CloudFront edge location.
