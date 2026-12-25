# 5. Architecture decision records

## ADR-001 — Use serverless request-driven compute

**Status:** Accepted for the deployed PoC<br>
**Decision:** Use API Gateway HTTP API with Lambda for application requests.

**Context:** The startup is small, traffic is variable, and the PoC budget is very low. The core request logic is short and stateless.

**Alternatives considered:** EC2, ECS/Fargate, static-only S3 hosting.

**Reasoning:** Lambda avoids operating-system patching and paying for a web server that is idle. API Gateway provides a managed HTTP API entry point, and AWS serverless guidance describes API Gateway and Lambda as a web application pattern (Amazon Web Services [AWS], n.d.-i, n.d.-p). Lambda scales with request volume up to applicable quotas (AWS, n.d.-t). This design directly demonstrates compute and scaling.

**Trade-offs:** Runtime and concurrency quotas still apply; the team must understand event/request handlers, permissions, deployment, and CloudWatch. API calls remain tied to the selected Region.

## ADR-002 — Keep static content in a private S3 origin behind CloudFront

**Status:** Accepted for the deployed PoC<br>
**Decision:** Use an S3 REST origin with CloudFront OAC; keep S3 Block Public Access enabled.

**Reasoning:** Static assets can be cached close to users. OAC authorizes CloudFront to read from the bucket without making the bucket public (AWS, n.d.-o, n.d.-v).

**Trade-offs:** CloudFront distribution setup and deployment propagation take time. A custom domain and Route 53 are omitted to avoid extra configuration and cost.

## ADR-003 — Use DynamoDB on-demand for a small PoC data model

**Status:** Accepted for the Free-plan PoC; paid-plan estimate required before any upgrade<br>
**Decision:** Store a small synthetic catalogue and mock orders in one DynamoDB table using a simple partition/sort-key model and on-demand capacity.

**Reasoning:** The data access patterns are key-based and small. On-demand capacity avoids manual throughput provisioning for this prototype (AWS, n.d.-h).

**Trade-offs:** No relational joins, reporting, or complex inventory transactions. On-demand capacity is usage-priced, so an unexpected request spike still requires cost monitoring.

## ADR-004 — Use synthetic data and a mock checkout

**Status:** Accepted for the deployed PoC<br>
**Decision:** Do not collect customer names, email addresses, physical addresses, or payment details.

**Reasoning:** The project is intended to demonstrate cloud architecture, not launch a commercial store. Synthetic-only data reduces privacy risk and keeps the implementation focused.

## ADR-005 — Keep the backend in one Region

**Status:** Accepted for the deployed PoC<br>
**Decision:** Use eu-north-1 (Stockholm), the Region assigned to the AWS project, for API Gateway, Lambda, DynamoDB, and S3. Use CloudFront for global static delivery.

**Reasoning:** The AWS project is provisioned in eu-north-1. Using its assigned Region avoids a sign-in/configuration mismatch and keeps the PoC in one Region. Recheck the project Region in AWS Settings before deployment (AWS, n.d.-d).

**Trade-offs:** CloudFront is global, but dynamic API calls still travel to the regional API. Multi-region API and data replication are future work, not an implemented feature.

## ADR-006 — Use managed metrics before adding paid observability features

**Status:** Accepted for the deployed PoC<br>
**Decision:** Start with standard API Gateway and Lambda metrics and short-retention CloudWatch logs. Add detailed route metrics, dashboards, or tracing only if the cost estimate permits and the feature is needed.

**Reasoning:** The assignment requires monitoring, but the USD 1 target requires a small observability footprint. Some detailed metrics and advanced tools can incur additional charges.

**Trade-offs:** Standard metrics may not provide enough detail for production incident response. Detailed HTTP API metrics can incur additional CloudWatch charges (AWS, n.d.-n).
