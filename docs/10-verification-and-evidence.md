# 10. Verification and evidence register

## 10.1 Evidence rules

- Capture screenshots from the actual AWS Console or CLI after the relevant action.
- Keep original evidence files unedited in a private working folder. Redact copies used in the report or portfolio if they expose account identifiers, email addresses, unique URLs, or other private information.
- Each screenshot must have a date, resource/context, configuration shown, and a short caption explaining why the evidence matters.
- Do not present an architecture diagram as proof that a resource exists.
- Do not invent metric values, cost values, test outcomes, or screenshots.
- Store evidence using the layout and captions in [the appendix packaging plan](16-appendix-packaging.md). The working folder currently has no AWS screenshots.

## 10.2 Verification matrix

| Check ID | Check | Expected outcome | Actual result |
|---|---|---|---|
| V-01 | Open the CloudFront URL over HTTPS | Storefront loads and static assets render | PASS — HTTP 200; CloudFront status `Deployed` |
| V-02 | Request the catalogue route | API returns the seeded synthetic product list | PASS — HTTP 200; four products returned |
| V-03 | Submit a valid mock order | API returns success and generated order ID | PASS — HTTP 201; the response returned a demo order ID |
| V-04 | Read back the mock order | Corresponding DynamoDB item exists | PASS — item read back with status `DEMO` and total 4,200 cents |
| V-05 | Request an S3 object through the direct S3 URL | Direct public access is denied | PASS — HTTP 403 |
| V-06 | Inspect Lambda execution role | Only required table and logging permissions are present | PASS — `GetItem`, `PutItem`, `Query` scoped to the table; log write actions scoped to the EcoBuy log group |
| V-07 | Inspect storage encryption | S3 and DynamoDB encryption settings are enabled | PASS — S3 SSE-S3 (`AES256`); DynamoDB uses its default AWS-owned encryption key (documented default; `DescribeTable` returned no explicit SSE description) |
| V-08 | Review CloudWatch metrics | API request/latency/error and Lambda metrics reflect the demo requests | PASS — last-hour snapshot: API Count 6, Lambda invocations 5, Lambda Errors 0, API 5xx 0 |
| V-09 | Review billing and budget | Actual usage and charges/credits are recorded for the defined period | PARTIAL — account-level Cost Explorer daily amount USD 0.00 for 25 Dec 2026; Free plan active; no AWS Budget; not a final monthly project cost |
| V-10 | Review cleanup inventory | Every temporary resource is removed or explicitly retained with owner and reason | PARTIAL — resources remain intentionally deployed for the live portfolio PoC; final retention/cleanup decision is pending |

## 10.3 Screenshot plan

| Evidence ID | Screenshot | What it proves |
|---|---|---|
| E-00 | CloudFormation stack status | Both project stacks exist and are `CREATE_COMPLETE`; use the stack list or separate status screenshots |
| E-01A | S3 bucket Permissions | Bucket level Block Public Access settings |
| E-01B | S3 bucket Properties | Bucket Region and default encryption |
| E-02 | CloudFront distribution and origin | Global delivery setup and OAC origin relationship |
| E-03 | Lambda configuration | Function runtime, memory, timeout, and role selection |
| E-04 | Lambda execution-role policy | Scoped DynamoDB and logging permissions |
| E-05 | API Gateway routes and stage | HTTPS API routes and Lambda integration |
| E-06 | DynamoDB table and synthetic records | Data model and persisted catalogue/order data |
| E-07 | Browser storefront | Actual application delivered by CloudFront |
| E-08 | API request/response | Functional catalogue or mock-order flow |
| E-09 | CloudWatch metrics | Request count, errors, duration, and throttles as available |
| E-10 | Cost Explorer and Budgets view | Dated account-level cost snapshot and whether a budget exists; redact account identifiers |
| E-11 | Resource inventory/cleanup | End-of-project resource status |

## 10.4 Evidence register

| ID | File name | Capture date/time | Resource | Result supported | Redaction needed? | Report location |
|---|---|---|---|---|---|---|
| PRE-001 | [predeployment-baseline-2026-12-25.md](../evidence/aws/cli/predeployment-baseline-2026-12-25.md) | 25 Dec 2026 | AWS account plan and scoped resource inventory | AWS CLI authentication, account plan status, assigned Region, no budget, and no existing EcoBuy resources in checked services | No account ID or credentials included | Section 5 / appendix |
| LIVE-001 | [deployment-verification-2026-12-25.md](../evidence/aws/cli/deployment-verification-2026-12-25.md), [latest-verification.json](../evidence/aws/cli/latest-verification.json) | 25 Dec 2026; JSON captured 02:04 UTC | CloudFormation stacks and live app | Storefront/API success, CORS, DDB order readback, S3 privacy, IAM scope, and CloudWatch snapshot | IDs and order ID omitted | Implementation / appendix |
| COST-001 | [cost-check-2026-12-25.json](../evidence/aws/cli/cost-check-2026-12-25.json) | 25 Dec 2026, 02:07 UTC | Cost Explorer | Account-level daily UnblendedCost result and its scope | No account ID included | Cost section / appendix |
| E-01 | [fill] | [fill] | [fill] | [fill] | [yes/no] | [section/appendix] |

Keep the original screenshot local under evidence/aws/private/. Put only reviewed, redacted copies under evidence/aws/report-ready/. Do not commit originals, credentials, or account-sensitive output to a public repository.

## 10.5 Minimal behavior demonstration

Use a small, controlled number of manual requests. The goal is to show functional behavior and service metrics, not to conduct an unbounded load test. If a peak-response experiment is later approved, define a request limit and cost boundary first, use synthetic data, and record the tool, load profile, and result.
