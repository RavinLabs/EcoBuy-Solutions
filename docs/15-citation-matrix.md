# 15. In-text citation and source-claim matrix

This file is a working citation guide for the Word report. Matching APA 7 reference entries are in 14-research-references.md. Keep the author/date markers identical in the report and reference list.

## APA 7 author-date patterns

First parenthetical citation for AWS:

CloudFront distributes content through edge locations near viewers (Amazon Web Services [AWS], n.d.-v).

Later parenthetical citations for AWS:

CloudFront caching can reduce requests to the origin (AWS, n.d.-v).

Narrative citation:

Amazon Web Services (AWS, n.d.-h) describes DynamoDB on-demand capacity as a request-based option that scales with workload demand.

DynamoDB encrypts table data at rest by default with an AWS-owned key; this PoC does not configure a customer-managed KMS key (AWS, n.d.-g).

First IU citation:

The task asks for a concrete scenario, implementation evidence, and a conclusion with future recommendations (IU International University of Applied Sciences [IU], n.d.-b).

Later IU citation:

The project report should reflect on the completed practical work (IU, n.d.-a).

For several works by the same author with no date, keep suffixes in reference-list order: (AWS, n.d.-o, n.d.-v). For different authors, separate citations with semicolons. Do not use a raw URL as an in-text citation.

## Claim-to-source matrix

| Report claim | Suggested citation |
|---|---|
| Task 1 scenario, budget, deliverables, and assessment criteria | (IU International University of Applied Sciences [IU], n.d.-b) |
| Project-report structure, third-person style, page numbering, report proportions, and affidavit requirement | (IU, n.d.-a) |
| AWS CAF six perspectives | (Amazon Web Services [AWS], n.d.-a) |
| CloudFront global edge network and cached content | (AWS, n.d.-v) |
| CloudFront OAC restriction for an S3 origin | (AWS, n.d.-o) |
| API Gateway HTTP API routes to Lambda | (AWS, n.d.-f, n.d.-i, n.d.-p) |
| HTTP API CORS behavior | (AWS, n.d.-e) |
| Supported Lambda runtime and dependency packaging | (AWS, n.d.-k) |
| Lambda scaling and concurrency limits | (AWS, n.d.-t) |
| DynamoDB on-demand capacity | (AWS, n.d.-h) |
| DynamoDB encryption at rest with the default AWS-owned key | (AWS, n.d.-g) |
| API Gateway and Lambda metrics | (AWS, n.d.-n, n.d.-u) |
| Shared responsibility | (AWS, n.d.-q) |
| Current AWS Free Tier offer and sign-up terms | (AWS, n.d.-b, n.d.-r) |
| Pricing Calculator estimates | (AWS, n.d.-c) |
| AWS Budgets notifications and timing | (AWS, n.d.-m) |
| AWS CLI installation and browser sign-in | (AWS, n.d.-j, n.d.-l) |
| AWS project Region assignment and supported services | (AWS, n.d.-d, n.d.-s) |
| APA webpage reference guidance | (American Psychological Association, 2026) |

## Report-ready wording examples

These are short patterns to adapt to the actual build. Do not treat them as findings until implementation evidence verifies them.

### Global delivery

CloudFront was selected for the static storefront because its edge network can deliver cached content near viewers (Amazon Web Services [AWS], n.d.-v). The catalogue and order APIs remain in the Stockholm Region (eu-north-1) in this PoC, so their latency is still influenced by distance from that Region.

### S3 origin protection

The S3 bucket is configured as a private origin. CloudFront Origin Access Control and a distribution-scoped bucket policy allow the distribution to retrieve website objects without making the bucket publicly readable (AWS, n.d.-o).

### Compute and scaling

API Gateway routes the HTTP API request to Lambda, which performs the application logic and accesses DynamoDB (AWS, n.d.-f, n.d.-i, n.d.-p). Lambda can add execution environments as request concurrency rises, but the design remains subject to account quotas and scaling limits; therefore, the PoC does not claim unlimited capacity (AWS, n.d.-t).

### Monitoring

API Gateway metrics include request count, latency, integration latency, and 4xx/5xx counts. Lambda metrics include invocations, duration, errors, and throttles (AWS, n.d.-n, n.d.-u). Replace this general description with the actual metrics observed during the demo.

### Cost

AWS Pricing Calculator was used to estimate the selected services from stated request, storage, and duration assumptions (AWS, n.d.-c). AWS Budgets provides alerts, but actual costs may change after an alert is triggered, so alerts are paired with low usage and cleanup controls (AWS, n.d.-m).

## Figure, table, and screenshot notes

- For the student-created architecture diagram, add a numbered figure caption and a note that identifies the diagram as the student's own work based on cited AWS documentation.
- Cite external data and design concepts in the text or a table note.
- Label AWS Console screenshots as the student's own implementation evidence with date, resource, and a short description. Cite AWS documentation in the paragraph that explains the configuration.
- State estimate date, Region, usage assumptions, excluded items, and whether values are estimates or actual bill data in cost tables.

## Final citation audit

- [ ] Every non-obvious technical or policy claim has a nearby in-text citation.
- [ ] Every in-text citation has one matching entry in 14-research-references.md.
- [ ] Every reference entry is cited at least once in the report, unless IU’s rules require otherwise.
- [ ] The AWS abbreviation is introduced once in the report and used consistently after that.
- [ ] The n.d. suffix letters match the final alphabetized reference list.
- [ ] Sources with a visible publication/update date are checked again before submission.
- [ ] Claims about implementation, performance, or cost are supported by the project’s own evidence as well as documentation where relevant.
