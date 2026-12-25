# EcoBuy AWS Online Retail Proof of Concept

An individual student project for Task 1, the university assignment on AWS architecture for an online retail startup. This repository explains the EcoBuy business scenario, the selected design, the deployed resources, the evidence collected, the cost observations, and the limitations that remain.

**Status verified on 25 December 2026:** The application is deployed in eu-north-1 (Stockholm). The [CloudFront storefront](https://d17lpky83qiyj0.cloudfront.net/) and the tested API flows returned the expected responses during smoke checks. This is a student proof of concept, not a production online retail service. AWS Console screenshots, a monthly pricing estimate, the final university report, and the final resource cleanup review remain outstanding.

## Scenario and objective

EcoBuy is a fictional German startup that sells reusable household products. The assignment scenario assumes a team of three developers, seasonal promotion traffic, and an AWS spending target of USD 1 for one month. These describe the business scenario. They do not mean that three people built this repository, and they do not prove that AWS charges stayed within USD 1.

The project implements a storefront, a synthetic product catalogue, and a mock order flow. It evaluates global delivery for static content and managed services for the regional API and data. A promotion load test was not performed, so no peak traffic level has been proven.

## Implemented architecture

![EcoBuy AWS proof of concept architecture](docs/figures/architecture-overview.svg)

CloudFront delivers static content from a private S3 bucket. The browser sends catalogue and mock order requests to an API Gateway HTTP API. API Gateway invokes Lambda, which reads or writes synthetic records in DynamoDB. CloudWatch provides logs and service metrics.

### Static delivery

CloudFront serves the storefront over HTTPS. The distribution uses PriceClass_100. This class does not include every CloudFront edge location.

### Static storage

S3 stores the site files. Block Public Access is enabled. A bucket policy scoped to the CloudFront distribution and Origin Access Control let CloudFront read the private origin. S3 server side encryption uses AES256.

### API

API Gateway HTTP API runs in eu-north-1 and exposes GET /products and POST /demo-orders. Browser CORS is restricted to the deployed storefront. The stage throttle is 10 requests per second with a burst limit of 20.

### Compute

AWS Lambda runs Node.js 24.x on ARM64 with 128 MB of memory and a timeout of 5 seconds. Its execution role limits DynamoDB actions to the project table and logging actions to the function log group.

### Data

One on demand DynamoDB table stores four synthetic catalogue products and mock order records. DynamoDB uses its default AWS owned encryption key. No customer managed KMS key is configured.

### Operations and regional scope

CloudWatch retains Lambda logs for seven days and provides the metrics recorded in the smoke check. CloudFront distributes static content globally, but the API and data services run in one Region. Dynamic API latency for distant users and regional recovery have not been measured or implemented.

The [solution architecture](docs/04-solution-architecture.md) records the design rationale and maps the project to the six AWS Cloud Adoption Framework perspectives.

## Implementation evidence

The following results come from sanitized CLI and HTTP evidence collected on 25 December 2026:

* The HTTPS storefront returned HTTP 200.
* The product catalogue returned HTTP 200 and four synthetic products.
* The storefront CORS preflight returned HTTP 204 with the expected origin.
* A mock order returned HTTP 201. Its DynamoDB record was read back with status DEMO and a total of 4,200 cents.
* An anonymous request to a direct S3 object URL returned HTTP 403.
* The CloudWatch snapshot for the captured hour showed six API Gateway requests, five Lambda invocations, zero Lambda errors, and zero API Gateway 5xx responses.

These results confirm the tested requests only. They are not a capacity, latency, availability, or resilience benchmark. The CLI and HTTP records are real and sanitized. AWS Console screenshots have not yet been captured.

At 02:07 UTC on 25 December 2026, Cost Explorer reported USD 0.00 account level daily UnblendedCost. This result is not specific to EcoBuy and is not the final cost for a month. The AWS account plan was reported as Free and Active at that time. No AWS Budget was configured, and no AWS Pricing Calculator estimate has been saved. The assignment's USD 1 target is a planning requirement, not a verified monthly bill or a hard spending cap.

See the [deployment verification record](evidence/aws/cli/deployment-verification-2026-12-25.md), [sanitized verification data](evidence/aws/cli/latest-verification.json), and [cost snapshot](evidence/aws/cli/cost-check-2026-12-25.json) for the recorded evidence and its limits.

## Security and project boundaries

The storefront and demo API use synthetic catalogue data only. The mock order route accepts product IDs and quantities. It does not collect customer details or process payment. The API has no user authentication and must not be used for real customers. CORS limits browser origins but does not authenticate API users.

The deployed S3 origin is private. HTTPS is used for the storefront and API. The Lambda role has limited data and logging permissions. The project does not include payment handling, real customer accounts, production inventory controls, an API or database in multiple Regions, a tested disaster recovery plan, or a formal security assessment.

Resources remain deployed for portfolio access. The project still needs a final decision on whether to retain or remove them. Before production use, the design would need a security and privacy review, authenticated user flows, payment and inventory controls, a cost model based on an agreed traffic scenario, and tested operational and recovery procedures.

## Start here

1. Read the [project documentation index](docs/README.md).
2. Review the [solution architecture](docs/04-solution-architecture.md) and [architecture decisions](docs/05-architecture-decisions.md).
3. Review the [security and IAM plan](docs/06-security-and-iam.md), [cost plan](docs/07-cost-and-free-tier.md), and [verification register](docs/10-verification-and-evidence.md).
4. For implementation details, use the [application source guide](src/README.md), [infrastructure guide](infra/README.md), and [implementation runbook](docs/09-implementation-runbook.md).
5. For the university submission, use the [report outline](docs/11-report-outline.md), [submission checklist](docs/12-submission-checklist.md), [APA 7 reference list](docs/14-research-references.md), and [citation matrix](docs/15-citation-matrix.md). Confirm current submission requirements in the university portal.

The deployment scripts use the AWS account configuration created for this project. Before running them, read the runbook and verify the authenticated AWS profile, account plan, Region, and cost constraints. A fresh clone does not include credentials or the generated local application configuration.

## Repository contents

* [docs/](docs/README.md) contains the project charter, requirements, architecture, decisions, security, cost plan, delivery plan, evidence register, report structure, and references.
* [docs/figures/](docs/figures/README.md) contains architecture, request flow, and delivery plan diagrams.
* [src/](src/README.md) contains the storefront and Lambda API source.
* [infra/](infra/README.md) contains CloudFormation templates and deployment notes.
* [scripts/](scripts/) contains the PowerShell deployment and verification scripts.
* [evidence/aws/cli/](evidence/aws/cli/README.md) contains sanitized CLI and HTTP evidence. AWS Console screenshots have not yet been added.

The public repository is [RavinLabs/EcoBuy-Solutions](https://github.com/RavinLabs/EcoBuy-Solutions). Review files and screenshots for private or account sensitive information before adding further material. Do not commit credentials, session tokens, generated local configuration, or unredacted evidence.
