# 2. Mind map and design brainstorm

## 2.1 Mind map

~~~mermaid
mindmap
  root((EcoBuy AWS PoC))
    Business
      Eco products
      Three developers
      Promotion traffic spikes
      One-month PoC
      USD 1 target
    User journey
      Open storefront
      Browse sample products
      View product details
      Submit mock order
      Receive order ID
    Architecture
      Global static delivery
        CloudFront
        Private S3 origin
        Origin Access Control
      Regional API
        API Gateway HTTP API
        Lambda
        DynamoDB
      Observability
        CloudWatch metrics
        Short-retention logs
        Billing and budget review
    Security
      Root account protected with MFA
      Temporary human credentials
      Least-privilege Lambda role
      HTTPS and encryption at rest
      No real customer or payment data
    Delivery
      Discover
      Design
      Estimate
      Implement
      Verify
      Reflect
      Clean up
    Submission
      Word report
      APA references
      Real screenshots
      Appendix and evidence index
      MyCampus affidavit
      Turnitin upload
~~~

## 2.2 Brainstormed options

| Option | Benefit | Cost/complexity concern | Decision |
|---|---|---|---|
| EC2 web server | Familiar compute example; operating-system and network skills are visible | Runs while idle, requires patching and security-group administration, and may not fit the USD 1 target | Not selected for the primary design |
| S3 website only | Very small static demo and easy screenshot | No server-side order handling; does not demonstrate a functional compute service | Too limited as the complete PoC |
| S3 + CloudFront + API Gateway + Lambda + DynamoDB | Shows global static delivery, HTTPS API, serverless compute, managed data, and request-based scaling | Several services and cost lines to estimate; API remains regional | Selected, subject to account access and cost validation |
| Containers on ECS/Fargate | Strong production deployment skills and container workflow | More moving parts and cost uncertainty than needed for a one-month, USD 1 PoC | Future option |
| Multi-region active-active | Strong resilience and global API performance | Database replication, routing, testing, and cost exceed this PoC’s scope | Future recommendation only |

## 2.3 Small product features

### PoC minimum

- Home/catalogue page with a small number of synthetic products.
- Product image and short description.
- Mock-order button that sends product identifiers and quantities.
- API response with a generated order ID and timestamp.
- Visible note that the checkout is a demonstration only.

### Optional improvement if time remains

- Add a low-stock field to the mock catalogue and return a clear validation response.
- Add a simple promotion banner and describe its cache invalidation/update process.
- Add a request identifier to API responses so a demo request can be traced in CloudWatch.

### Do not add to the first build

- Real payments, email notifications, user accounts, and personal details.
- A load balancer, NAT Gateway, relational database, WAF, custom domain, or multi-region database without a written requirement and cost estimate.
- Features added only to make the architecture diagram look larger.

## 2.4 Scope rule

The core demonstration must be complete before optional features begin. Each proposed feature must map to a requirement, evidence item, and cost implication.
