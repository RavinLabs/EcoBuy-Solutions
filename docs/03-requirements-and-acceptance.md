# 3. Requirements and acceptance criteria

These requirements translate the Task 1 assessment brief into evidence that can be checked during implementation (IU International University of Applied Sciences [IU], n.d.-b).

## 3.1 Functional requirements

| ID | Requirement | Acceptance evidence |
|---|---|---|
| FR-01 | A user can open the EcoBuy storefront over HTTPS. | Browser capture showing the CloudFront URL and loaded page |
| FR-02 | A user can retrieve the synthetic product catalogue. | Browser/API response with sample product records |
| FR-03 | A user can submit a mock order containing product IDs and quantities only. | API response containing a generated order ID; no personal/payment fields |
| FR-04 | The mock-order record is persisted in DynamoDB. | DynamoDB item view or a read-back through the authorized API path |
| FR-05 | Site content and product images are stored in S3 and delivered through CloudFront. | S3 object list and CloudFront distribution evidence |
| FR-06 | The report describes how an ordinary promotion spike is handled. | Architecture explanation of CloudFront caching, API Gateway, Lambda, and DynamoDB behavior |

## 3.2 Non-functional requirements

| ID | Requirement | Acceptance evidence |
|---|---|---|
| NFR-01 | Static assets are globally accessible with reduced origin requests. | CloudFront distribution and cache behavior description |
| NFR-02 | The design can scale from low idle activity to a higher request rate without a manually provisioned web-server fleet. | Service design evidence and observed service metrics; describe limits honestly |
| NFR-03 | The S3 origin is private and accessible through the intended CloudFront distribution. | Block Public Access settings, OAC configuration, and direct-origin denial evidence |
| NFR-04 | Data is encrypted in transit and at rest using suitable service defaults/configuration. | HTTPS endpoint and storage encryption settings |
| NFR-05 | Human and service permissions follow least privilege. | IAM role/policy screenshots and a short permission explanation |
| NFR-06 | The build has a cost estimate and actual spend review against USD 1. | AWS Pricing Calculator export and billing/Free Tier view, with dates |
| NFR-07 | The deployed resources are removed after evidence collection unless continued operation is intentionally approved. | Cleanup checklist marked complete and final resource inventory |

## 3.3 Design assumptions to validate

- The AWS project is provisioned in eu-north-1 (Stockholm); use the project's assigned Region for the PoC and recheck it in AWS Settings before deployment (AWS, n.d.-d).
- The application has a low-volume PoC workload and a temporary promotion peak.
- Public access is required only to the storefront and public catalogue API.
- The API handles synthetic product data and mock orders. It does not collect identity or payment information.
- CloudFront serves static files globally; the Lambda and DynamoDB backend remain in one region.
- The AWS account’s actual Free Tier offer, service access, and billing controls must be checked before deployment.

## 3.4 Acceptance review

For every requirement, record one of: **Met**, **Partly met**, **Not met**, or **Not tested**. Add the date, evidence ID, observed result, and explanation. Do not label an item “Met” based only on the architecture plan.

## 3.5 Acceptance review — 25 December 2026

The following status reflects the deployed PoC and sanitized evidence LIVE-001. A passed smoke check does not establish production capacity or a full-month cost.

| ID | Status | Observed result and limitation |
|---|---|---|
| FR-01 | Met | CloudFront storefront returned HTTP 200 over HTTPS. Console screenshot not captured. |
| FR-02 | Met | `GET /products` returned HTTP 200 and four synthetic products. |
| FR-03 | Met | `POST /demo-orders` returned HTTP 201; the request contains product IDs and quantities only and does not take payment. |
| FR-04 | Met | A mock-order item was read back from DynamoDB with status `DEMO` and total 4,200 cents. |
| FR-05 | Partly met | HTML, CSS, JavaScript, and configuration are stored in the private S3 bucket and delivered through CloudFront. Product images are not part of this design. |
| FR-06 | Partly met | API Gateway uses 10 requests/second with a burst limit of 20; Lambda is request-driven. No promotion load test was run. |
| NFR-01 | Partly met | CloudFront is deployed with `PriceClass_100`; there is no measured global latency or cache-hit evidence. |
| NFR-02 | Partly met | The managed services can scale without an always-on web-server fleet, but the small smoke test does not validate peak capacity. |
| NFR-03 | Met | S3 Block Public Access is enabled; OAC is configured; direct S3 object access returned HTTP 403. |
| NFR-04 | Met | CloudFront and API requests use HTTPS; S3 SSE-S3 is `AES256`; DynamoDB uses its documented AWS-owned encryption default. |
| NFR-05 | Met | Lambda data actions are limited to `GetItem`, `PutItem`, and `Query` on the project table; log actions are scoped to the function log group. |
| NFR-06 | Partly met | The account Free plan was active and Cost Explorer returned USD 0.00 account-level daily cost on 25 December. No AWS Budget exists and the one-month cost is not final. |
| NFR-07 | Not met | Resources remain deployed for portfolio access. A final retention or cleanup decision and inventory are still required. |

AWS Console screenshots have not been captured. The CLI and HTTP evidence is available, but screenshot-only evidence requested by the assessment should be added before the report is submitted.
