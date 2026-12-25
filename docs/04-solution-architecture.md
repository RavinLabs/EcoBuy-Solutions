# 4. Solution architecture

## 4.1 Architecture summary

The PoC uses a small serverless application. Amazon CloudFront delivers static content from a private Amazon S3 bucket using Origin Access Control (OAC). The browser calls an HTTPS API endpoint in API Gateway. API Gateway invokes AWS Lambda, which reads or writes sample records in Amazon DynamoDB. CloudWatch provides application and API metrics and logs (Amazon Web Services [AWS], n.d.-i, n.d.-n, n.d.-o, n.d.-p, n.d.-u, n.d.-v).

![EcoBuy deployed AWS proof of concept architecture](figures/architecture-overview.svg)

**Figure 1. EcoBuy AWS proof of concept architecture.** Source: Author's own illustration. The diagram summarizes the deployed design; refer to the dated implementation evidence in [LIVE-001](../evidence/aws/cli/deployment-verification-2026-12-25.md) for verified resources and outcomes.

## 4.2 Request flows

![Static storefront and dynamic API request sequence](figures/request-sequence.svg)

**Figure 2. Static storefront and dynamic API request sequence.** Source: Author's own illustration. CloudFront may answer from its cache; on a cache miss it uses OAC to read the private S3 origin.

### Static storefront

1. A user requests the storefront.
2. DNS and CloudFront route the request to an edge location that can serve it.
3. CloudFront returns a cached object when available; edge caching can reduce latency and direct origin requests (AWS, n.d.-v).
4. On a cache miss, CloudFront requests the object from the S3 origin using OAC.
5. S3 remains private; the bucket policy permits the intended distribution to read the website objects (AWS, n.d.-o).

### Catalogue API

1. The browser sends an HTTPS request to API Gateway.
2. API Gateway invokes the Lambda function.
3. Lambda performs a DynamoDB Query against the catalogue partition. API Gateway supports Lambda proxy integrations for HTTP API routes; use payload format version 2.0 for the handler described here (AWS, n.d.-f, n.d.-i).
4. Lambda returns the response through API Gateway.

### Mock-order API

1. The browser submits product IDs and quantities to the demo endpoint.
2. API Gateway invokes Lambda.
3. Lambda validates request shape, allowed product IDs, and quantity limits.
4. Lambda creates an order identifier and writes an order item to DynamoDB.
5. The response returns the identifier and confirms that this is a demo order.

## 4.3 Service roles

| Concern | Service | Reason for selection |
|---|---|---|
| Global static delivery | CloudFront | Edge caching reduces latency for static content and reduces direct origin requests |
| Static object storage | S3 | Stores the website files; product images can be added later if owned or licensed assets are selected |
| Origin protection | CloudFront OAC and S3 bucket policy | Keeps the S3 bucket private and authorizes the distribution to fetch content |
| HTTPS API | API Gateway HTTP API | Provides a managed API endpoint and Lambda integration |
| Compute | AWS Lambda | Runs request logic on demand without managing an always-on server |
| Application data | DynamoDB on-demand | Stores the small catalogue and mock orders with request-based capacity |
| Monitoring | CloudWatch | Collects standard API and Lambda metrics and application logs |
| Cost oversight | Billing console and AWS Budgets | Estimates, tracks, and alerts on usage and spend |

## 4.4 DynamoDB data model

Use one table, provisionally named **EcoBuyPoC**, with a partition key **PK** and sort key **SK**:

| Record | PK | SK | Example attributes |
|---|---|---|---|
| Catalogue item | CATALOG | PRODUCT#product-id | productId, name, category, priceCents, description |
| Mock order | ORDER#<orderId> | META | createdAt, items, totalCents, status=DEMO |

The catalogue query uses the fixed CATALOG partition. Prices are represented as integer cents to avoid floating-point currency calculations. A mock order snapshots product identifiers, names, quantities, and unit prices under its order partition. Orders can be read by their order identifier. This is an intentionally small PoC model; future search, inventory consistency, authorization, and transactional requirements would need additional design.

DynamoDB encrypts table data at rest by default with an AWS-owned key. This PoC uses that default for synthetic catalogue and order data and does not create a customer-managed KMS key (AWS, n.d.-g).

## 4.5 Networking and scaling

- CloudFront provides global edge delivery for static site assets.
- The API and database are in one selected AWS Region. A user far from that Region may experience greater dynamic API latency than static-content latency.
- API Gateway and Lambda remove the need for a self-managed load balancer for this PoC. API Gateway receives API requests; Lambda provides request-driven compute and scales with incoming requests until account and function quotas apply (AWS, n.d.-t).
- DynamoDB on-demand removes manual provisioned-capacity planning for this low-volume proof of concept, but it does not remove account quotas or application-level limits (AWS, n.d.-h).
- Use API throttling and input validation for the demo API. Do not run uncontrolled load tests under a USD 1 target.
- A future production design could evaluate multi-region API deployment, regional data replication, domain routing, and a tested recovery plan. These are not part of the PoC.

## 4.6 AWS CAF application

| AWS CAF perspective | EcoBuy project application |
|---|---|
| Business | Define promotion response, global storefront outcome, PoC budget, and order-demo value |
| People | Assign developer, operations, and reviewer roles; identify training needed by the small team |
| Governance | Set budget ownership, tags, resource expiry, data scope, and change/review process |
| Platform | Select S3, CloudFront, API Gateway, Lambda, and DynamoDB; define deployment and region |
| Security | Apply least-privilege IAM, private S3 origin, TLS, encryption, and synthetic-only data |
| Operations | Track metrics, errors, cost, resource inventory, cleanup, and future improvement work |

AWS CAF groups its guidance into these six perspectives to help frame cloud-readiness and transformation work (AWS, n.d.-a).

## 4.7 Architecture limitations

This PoC demonstrates an architecture pattern, not a production e-commerce platform. It has no real authentication, payment processing, inventory transaction workflow, multi-region API, formal availability target, or independent penetration test. These limitations must appear in the report’s evaluation and conclusion.
