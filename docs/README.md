# EcoBuy AWS Proof of Concept — project workspace

**Selected task:** Task 1, Solutions Architect for E-Commerce Startup<br>
**Project state:** EcoBuy is deployed and the live checks passed. The account remains on the active Free plan in `eu-north-1`.<br>
**Last verified:** 25 December 2026

## What this project is

EcoBuy is a fictional small e-commerce startup selling eco-friendly household products. This one-month proof of concept (PoC) demonstrates a globally reachable product storefront and a safe mock-order flow. It is designed to show practical AWS architecture, implementation, cost awareness, security, monitoring, evaluation, and reflection.

The PoC will not process real payments, store real customer personal information, or claim production readiness. This boundary keeps the implementation suitable for a small student project while preserving a credible path to a future production design.

## How to use these files

1. Read the charter and assumptions before choosing resources.
2. Confirm the current AWS account plan, region, permissions, and cost rules.
3. Use the architecture and decision records to explain why each service is selected.
4. Follow the runbook in order. Record the actual configuration and outcome at each step.
5. Capture real screenshots and measurements using the evidence register. Do not fill evidence fields with invented values.
6. Write the final Word report using the outline and verify it against the current MyCampus submission instructions.
7. Clean up the PoC resources after collecting the final evidence.

## Document map

| File | Purpose |
|---|---|
| [01-project-charter.md](01-project-charter.md) | Scenario, objectives, scope, stakeholders, and success definition |
| [02-mindmap-and-brainstorm.md](02-mindmap-and-brainstorm.md) | Mind map, options considered, and scope control |
| [03-requirements-and-acceptance.md](03-requirements-and-acceptance.md) | Functional and non-functional requirements with acceptance evidence |
| [04-solution-architecture.md](04-solution-architecture.md) | Architecture, request flow, data model, and CAF mapping |
| [05-architecture-decisions.md](05-architecture-decisions.md) | Decision records, alternatives, trade-offs, and open decisions |
| [06-security-and-iam.md](06-security-and-iam.md) | IAM roles, encryption, shared responsibility, and security checks |
| [07-cost-and-free-tier.md](07-cost-and-free-tier.md) | Budget model, current Free Tier caveat, calculator inputs, and cost controls |
| [08-delivery-plan.md](08-delivery-plan.md) | Phases, milestones, responsibilities, and one-month schedule |
| [09-implementation-runbook.md](09-implementation-runbook.md) | Ordered AWS Console build steps and CLI readiness checks |
| [10-verification-and-evidence.md](10-verification-and-evidence.md) | Acceptance checks and screenshot/evidence register |
| [11-report-outline.md](11-report-outline.md) | Report chapter plan and Word layout based on the local IU guidance |
| [12-submission-checklist.md](12-submission-checklist.md) | Final academic, technical, cost, and upload checks |
| [13-risk-register.md](13-risk-register.md) | Project risks, owners, triggers, and responses |
| [14-research-references.md](14-research-references.md) | APA 7 reference-list entries for the report sources |
| [15-citation-matrix.md](15-citation-matrix.md) | In-text citation examples and claim-to-source map |
| [16-appendix-packaging.md](16-appendix-packaging.md) | Word appendix plan, screenshot handling, source listings, and chart rules |
| [17-console-evidence-walkthrough.md](17-console-evidence-walkthrough.md) | Exact AWS Console screenshot sequence for the deployed PoC |
| [figures/](figures/README.md) | High-resolution architecture, request sequence, and delivery plan SVGs |
| [infra/](../infra/README.md) | CloudFormation templates for the deployment-artifact bucket and the EcoBuy application stack |
| [scripts/deploy.ps1](../scripts/deploy.ps1) | Guarded AWS deployment, synthetic catalogue seed, and storefront upload |
| [scripts/verify.ps1](../scripts/verify.ps1) | Repeatable live storefront, API, CORS, DynamoDB, and S3 privacy checks |

Application source is in the repository-level [src/](../src/README.md) folder. The [evidence/](../evidence/README.md) folder defines where real, reviewed AWS evidence belongs; it currently contains no deployment screenshots.

## Current blockers and decisions

- AWS CLI 2.44.8 was installed from the official AWS installer and its version command succeeds.
- AWS CLI profile `ecobuy-poc` authenticated successfully; STS confirmed access to the intended project account. The profile Region is `eu-north-1` (Stockholm).
- The account plan is `FREE` and `ACTIVE`, with an expiry date of 19 June 2027. AWS Free Tier usage returned no rows at baseline. The account plan check is documented in [sanitized CLI evidence](../evidence/aws/cli/predeployment-baseline-2026-12-25.md).
- The account's supported-service list includes S3, CloudFront, API Gateway, Lambda, DynamoDB, CloudWatch, IAM, and AWS Budgets. Multi-Region features are unavailable for this project account (AWS, n.d.-d, n.d.-s).
- No AWS Budget was found. The PoC will remain on the Free plan; the task's USD 1 scenario is a design constraint, not evidence that a USD 1 AWS Budget is configured. The account plan and actual billing behavior must be described as observed, not as the older 12-month Free Tier wording (AWS, n.d.-b).
- The CloudFormation stacks `ecobuy-poc-assets` and `ecobuy-poc` are deployed. The public storefront is [live on CloudFront](https://d17lpky83qiyj0.cloudfront.net/).
- The verification script returned HTTP 200 for the storefront and catalogue, four products, a successful CORS preflight, a demo order stored and read back from DynamoDB, and HTTP 403 for direct public S3 access. See [LIVE-001](../evidence/aws/cli/latest-verification.json).
- CloudWatch's last-hour snapshot showed five Lambda invocations, zero Lambda errors, and zero API Gateway 5xx responses. Cost Explorer reported USD 0.00 account-level daily UnblendedCost for 25 December 2026; it is not a full-month, project-attributed final bill (COST-001).
- The task and the local IU report guideline do not specify a numeric word-count limit. The task says to comply with word-count requirements, so confirm the course-specific value in MyCampus before finalizing the report.
- The assignment brief describes a general 12-month Free Tier. This account's current plan is verified as Free/Active and expires on 19 June 2027; do not upgrade it for this PoC.
- AWS Console screenshots have not been captured. The CLI and HTTP evidence is real and sanitized; add console screenshots only after checking that no account identifiers, credentials, or unwanted personal details are visible.
- The deployed configuration and measured cost evidence are documented, but a paid-plan AWS Pricing Calculator estimate still needs a clearly labelled traffic scenario.
- The final Word report, AWS Console screenshots, and end-of-project cleanup review remain outstanding. The repository is published at [RavinLabs/EcoBuy-Solutions](https://github.com/RavinLabs/EcoBuy-Solutions).

## Evidence and academic integrity

This folder contains the project plan and real implementation evidence. The final report must distinguish planned configuration from completed configuration, cite sources, and include the student's own analysis and reflection. Use the university’s current academic integrity and AI-use rules.
