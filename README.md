# EcoBuy AWS E-Commerce Proof of Concept

An individual student project for **Task 1: Solutions Architect for E-Commerce Startup**. It designs, builds, and evaluates a small AWS storefront for the fictional EcoBuy business, with implementation results linked to dated evidence.

**Status verified 25 December 2026:** The application is deployed in eu-north-1 (Stockholm). The [CloudFront storefront](https://d17lpky83qiyj0.cloudfront.net/) and tested API flows returned the expected responses in a small smoke check. This is a student proof of concept, not a production e-commerce service. Console screenshots, a paid-plan pricing estimate, the final university report, and the end-of-project cleanup decision are still outstanding.

## Scenario and objective

EcoBuy is a fictional German startup selling reusable household products. The assessment scenario assumes a small three-developer team, promotion-related traffic peaks, and a one-month AWS budget target of USD 1. Those are scenario assumptions; they do not mean that three people built this repository or that AWS charges are guaranteed to stay within USD 1.

The project objective is to test a cost-conscious design for a globally reachable static storefront and a small product and mock-order API. The implementation uses managed services so there is no always-on web server to administer. A promotion load test was not run, so the project does not claim that a particular peak traffic level has been proven.

## Implemented architecture

![EcoBuy AWS proof-of-concept architecture](docs/figures/architecture-overview.svg)

Static content is delivered through CloudFront from a private S3 bucket. The browser sends catalogue and mock-order requests to a regional API Gateway HTTP API. API Gateway invokes Lambda, which reads or writes synthetic records in DynamoDB. CloudWatch provides basic logs and service metrics.

| Area | Implemented design |
|---|---|
| Static delivery | CloudFront serves the storefront over HTTPS. The distribution uses **PriceClass_100**, which does not include every CloudFront edge location. |
| Static storage | S3 stores the site files. Block Public Access is enabled; a distribution-scoped bucket policy and Origin Access Control (OAC) let CloudFront read the origin. S3 server-side encryption is **AES256** (SSE-S3). |
| API | API Gateway HTTP API in eu-north-1 exposes **GET /products** and **POST /demo-orders**. Browser CORS is restricted to the deployed storefront. The stage throttle is 10 requests per second with a burst limit of 20. |
| Compute | AWS Lambda runs Node.js 24.x on ARM64 with 128 MB memory and a 5-second timeout. Its execution role limits DynamoDB data actions to the project table and logging actions to the function log group. |
| Data | One on-demand DynamoDB table stores four synthetic catalogue products and mock-order records. DynamoDB uses its default AWS-owned encryption key; no customer-managed KMS key is configured. |
| Operations | CloudWatch holds Lambda logs with seven-day retention and provides the metrics used in the dated smoke-test snapshot. |

The static delivery path is browser to CloudFront to the private S3 origin. The application path is browser to the regional API to Lambda to DynamoDB. CloudFront is global, but the API and data services are in one Region; dynamic API latency for distant users and regional recovery have not been measured or implemented. The [solution architecture](docs/04-solution-architecture.md) records the design rationale and maps the project to the six AWS Cloud Adoption Framework perspectives.

## Implementation evidence

The following results come from the sanitized CLI and HTTP evidence collected on 25 December 2026:

| Check | Observed result |
|---|---|
| HTTPS storefront | HTTP 200 |
| Product catalogue | HTTP 200; four synthetic products |
| Storefront CORS preflight | HTTP 204; allowed origin matched the storefront |
| Mock order | HTTP 201; a synthetic order was read back from DynamoDB with status **DEMO** and total 4,200 cents |
| S3 origin privacy | Anonymous direct request for an S3 object returned HTTP 403 |
| CloudWatch smoke-test snapshot | Six API Gateway requests, five Lambda invocations, zero Lambda errors, and zero API Gateway 5xx responses in the captured hour |

These are checks of specific requests, not a capacity, latency, availability, or resilience benchmark. The CLI and HTTP evidence is real and sanitized. AWS Console screenshots have not yet been captured.

The cost snapshot is limited: at 02:07 UTC on 25 December 2026, Cost Explorer returned USD 0.00 for account-level daily UnblendedCost. That value is not attributable to this project and is not a final one-month cost. The account plan was reported as Free and Active at the time. No AWS Budget was configured, and no paid-plan AWS Pricing Calculator estimate has been saved. The assignment's USD 1 target is therefore a design constraint, not a verified monthly bill or a hard spending cap.

See the [deployment verification record](evidence/aws/cli/deployment-verification-2026-12-25.md), [sanitized verification JSON](evidence/aws/cli/latest-verification.json), and [cost snapshot](evidence/aws/cli/cost-check-2026-12-25.json) for the evidence and its limits.

## Security and project boundaries

The storefront and demo API use synthetic catalogue data only. The mock-order route accepts product IDs and quantities; it does not collect customer details or process payment. The API has no user authentication and must not be used for real customers. CORS limits browser origins but is not user authentication.

The deployed S3 origin is private, HTTPS is used for the storefront and API, and the Lambda role has narrowly scoped data and logging permissions. The PoC does not include payment handling, real customer accounts, production inventory controls, a multi-Region API or database, a tested disaster-recovery plan, or a formal security assessment.

Resources remain deployed for portfolio access. A final retention or cleanup decision is still required. Before production use, the design would need a new security and privacy review, authenticated user flows, payment and inventory controls, a cost model based on an agreed traffic scenario, and tested operational and recovery procedures.

## Start here

1. Read the [project documentation index](docs/README.md).
2. Review the [solution architecture](docs/04-solution-architecture.md) and [architecture decisions](docs/05-architecture-decisions.md).
3. Review the [security and IAM plan](docs/06-security-and-iam.md), [cost plan and observed-cost limits](docs/07-cost-and-free-tier.md), and [verification register](docs/10-verification-and-evidence.md).
4. For implementation details, use the [application source guide](src/README.md), [infrastructure guide](infra/README.md), and [implementation runbook](docs/09-implementation-runbook.md).
5. For the university submission, use the [report outline](docs/11-report-outline.md), [submission checklist](docs/12-submission-checklist.md), [APA 7 reference list](docs/14-research-references.md), and [citation matrix](docs/15-citation-matrix.md), then confirm current requirements in the university portal.

The deployment scripts target the project's AWS account configuration. Before running them, read the runbook and verify the authenticated AWS profile, account plan, Region, and cost constraints. Do not assume that credentials or the generated local application configuration are included in a fresh clone.

## Repository contents

| Path | Contents |
|---|---|
| docs/ | Project charter, requirements, architecture, decisions, security, cost plan, delivery plan, evidence, report structure, and references |
| docs/figures/ | Architecture, request-sequence, and delivery-plan diagrams |
| src/ | Static storefront and Lambda API source |
| infra/ | CloudFormation templates and deployment notes |
| scripts/ | PowerShell deployment and verification scripts |
| evidence/aws/cli/ | Sanitized dated CLI and HTTP evidence; no AWS Console screenshots yet |

The public repository is [RavinLabs/EcoBuy-Solutions](https://github.com/RavinLabs/EcoBuy-Solutions). Review files and screenshots for private or account-sensitive information before adding further material. Do not commit credentials, session tokens, generated local configuration, or unredacted evidence.
