# 16. Word report appendices and portfolio packaging

This file maps the project artifacts to a concise, reviewable Word appendix. Use only material that supports a design decision, demonstrates implementation, or verifies a result. The final appendix must distinguish proposed design from completed work.

## 16.1 Suggested appendix order

| Appendix | Material | Source / evidence path | Include when |
|---|---|---|---|
| A | Architecture and request-flow figures | docs/figures/architecture-overview.svg; docs/figures/request-sequence.svg | Always; label as author-created proposed design |
| B | Actual AWS implementation screenshots | evidence/aws/report-ready/ | After the resource is actually configured; caption date, resource, and what the image proves |
| C | Source code index and selected listings | src/web/; src/lambda/ | Include a short index and only code excerpts needed to explain key behavior; retain the full source in the repository |
| D | Verification results and monitoring evidence | docs/10-verification-and-evidence.md; actual CloudWatch exports/screenshots in evidence/aws/report-ready/ | After controlled requests have been made and observed values recorded |
| E | Cost estimate and actual spend | docs/07-cost-and-free-tier.md; actual billing/budget evidence in evidence/aws/report-ready/ | Show forecast inputs separately from account-observed charges or credits |
| F | Delivery plan | docs/figures/delivery-timeline.svg | Include if the schedule helps explain method and sequencing; replace planning baseline with actual dates/status in the report |

Do not paste every source file into Word. The report should explain the important parts, such as route handling, validation, least-privilege access, and data shape. The repository provides the complete, reviewable source; the appendix provides enough context to assess the implementation.

## 16.2 Screenshot capture and naming

Capture a screenshot only after the relevant action has been completed in the real AWS account. Keep an unmodified original in a private local folder. Make a separate redacted report copy if account IDs, email addresses, private resource identifiers, or console details should not appear in the report.

| Evidence ID | Suggested report-copy name | Caption should state |
|---|---|---|
| E-01 | E01-s3-security-properties.png | Date, Region, public-access block, and encryption setting visible |
| E-02 | E02-cloudfront-origin-oac.png | Distribution and private S3 origin relationship |
| E-03 | E03-lambda-runtime-and-role.png | Runtime, memory/timeout, and selected execution role |
| E-04 | E04-lambda-role-permissions.png | Scoped table and logging permissions |
| E-05 | E05-http-api-routes-cors.png | Routes, Lambda integration, stage, and storefront-specific CORS |
| E-06 | E06-dynamodb-synthetic-records.png | Key schema and synthetic catalogue/mock-order items |
| E-07 | E07-storefront-cloudfront.png | Running storefront served through the deployed CloudFront URL |
| E-08 | E08-api-request-response.png | Controlled catalogue or mock-order request and response |
| E-09 | E09-cloudwatch-demo-metrics.png | Time range, metric names, and actual request/error observations |
| E-10 | E10-budget-and-billing.png | Budget threshold and the observed billing period/status |
| E-11 | E11-cleanup-inventory.png | Resources removed or explicitly retained with owner/reason |

Suggested folders: evidence/aws/private/ for unmodified local originals, evidence/aws/report-ready/ for redacted report copies, and evidence/aws/cli/ for sanitized command output. Do not commit originals, credentials, or account-sensitive output to a public repository.

Do not include access keys, session tokens, credential files, private key material, or unredacted account information in GitHub or Word. A screenshot is supporting evidence, not a substitute for recording a result in the verification matrix.

## 16.3 Figure captions and source notes

Suggested captions:

1. **Figure A1. Proposed EcoBuy AWS proof-of-concept architecture.** Source: Author's own illustration.
2. **Figure A2. Static storefront and dynamic API request sequence.** Source: Author's own illustration.
3. **Figure F1. Four-week delivery baseline and evidence gate.** Source: Author's own project plan.

Insert the original SVG when Word supports it. If a raster copy is required, export the SVG at 2560 × 1440 pixels or higher, check legibility at final page size, and retain the SVG master in the repository.

## 16.4 Source code listing plan

| Code item | Explanation to include in report | Full source |
|---|---|---|
| Static storefront | Displays synthetic catalogue data and clearly labels the order path as a demo | src/web/ |
| Catalogue route | Reads only catalogue records from the fixed CATALOG partition | src/lambda/index.mjs |
| Mock-order route | Validates allowed input, reloads catalogue prices, stores a DEMO record, and accepts no customer details | src/lambda/index.mjs |
| Synthetic seed records | Demonstrates the PK/SK data shape and integer-cent prices | src/lambda/seed-data.example.json |
| Dependencies/runtime | Shows the Node.js runtime and locked AWS SDK dependency versions | src/lambda/package.json; src/lambda/package-lock.json |

Include code excerpts only after the deployment and verification status is known. Mark the source as proposed if it has not been deployed. Do not describe a source file as “working” until its behavior has been exercised in the target environment.

## 16.5 Cost and metric chart rule

The plan figure is a schedule, not an outcome chart. Do not create a performance graph, latency claim, availability claim, or actual cost chart from invented or sample numbers. After deployment, record the measurement period, source, units, request volume, and any limitations before adding a chart. Keep estimate, AWS Free Tier credit, and billed amount as separate values.

## 16.6 Final appendix quality gate

- Every screenshot is real, dated, readable, relevant, and captioned.
- Figure and appendix labels match the report references.
- All reported values trace to an account screen, command output, or clearly cited estimate.
- Sensitive information has been removed from report copies and any public repository copy.
- The source, diagram, and evidence status agree with the implementation section.
- APA citations are present for external claims; author-created diagrams are labeled as such.
