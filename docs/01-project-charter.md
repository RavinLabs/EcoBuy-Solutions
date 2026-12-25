# 1. Project charter

## 1.1 Project title

**Design and implementation of a low-cost, serverless e-commerce proof of concept on AWS**

## 1.2 Scenario

EcoBuy is a fictional start-up based in Germany that sells reusable kitchen, cleaning, and personal-care products. It has three developers with limited cloud experience. A marketing promotion may produce short traffic peaks; the company wants a public storefront that can serve users internationally without paying for idle application servers.

The scenario is adapted from the requirements in the Task 1 assessment brief (IU International University of Applied Sciences [IU], n.d.-b). The company name and operational details below are project assumptions.

The project is a one-month proof of concept with a target AWS service budget of **USD 1** as stated in the assignment scenario. This is a spending target to validate, not an assurance that any deployment will cost exactly that amount. Cost depends on the account offer, region, request volume, data transfer, and enabled features.

## 1.3 Problem statement

EcoBuy needs a small, globally reachable web storefront that remains responsive during a modest promotion spike, protects its storage and administrative access, and can be understood and operated by a small team. A server-based design may require more administration and can incur charges while idle. The PoC will assess whether a small serverless design fits the stated requirements.

## 1.4 Project objective

Design, build, document, and evaluate a working AWS PoC that:

- serves a product catalogue and static site assets through a globally distributed content delivery network;
- provides a small HTTPS API for reading products and submitting mock orders;
- stores catalogue and mock-order records in managed storage;
- uses least-privilege service access and encryption;
- exposes useful traffic, latency, error, and compute metrics;
- makes actual resource usage and cost visible; and
- records limitations and a reasoned production-improvement path.

## 1.5 Scope

### In scope

- One public storefront with a small synthetic catalogue.
- Product-detail or catalogue retrieval.
- Mock checkout that returns a generated order identifier.
- AWS serverless compute and managed storage.
- Global delivery of static content.
- Basic IAM, encryption, monitoring, cost planning, implementation screenshots, and cleanup.
- A one-month implementation plan and a written project report.

### Out of scope

- Payment card handling, payment-provider integration, or real purchases.
- Real customer accounts, addresses, contact details, or personal data.
- Production-grade fraud controls, tax calculation, fulfilment integration, and customer support.
- Multi-region active-active database replication or a production service-level objective.
- A claim that the PoC has passed a formal security, privacy, or compliance audit.

## 1.6 Stakeholders and roles

| Role | Responsibility in the scenario |
|---|---|
| Product owner | Defines catalogue, user journey, promotion assumptions, and business acceptance |
| Solution architect | Documents requirements, architecture, trade-offs, risk, and cost |
| Developer 1 | Implements the storefront and API integration |
| Developer 2 | Implements the Lambda logic and DynamoDB data model |
| Developer 3 | Configures AWS resources, IAM, monitoring, and evidence |
| Reviewer/tutor | Provides general procedural or technical guidance; does not replace independent project work |

For an individual submission, these are scenario roles, not a claim that three people performed the work. The report must describe the student's real work accurately.

## 1.7 Success measures

Success is demonstrated only after implementation evidence confirms that:

1. The public CloudFront URL serves the storefront.
2. Product data can be retrieved through the intended application flow.
3. A mock order is accepted and a record is written to DynamoDB.
4. The S3 origin is not publicly readable directly.
5. The Lambda role has only the required data and logging permissions.
6. CloudWatch shows request and function metrics, including errors and latency-related measures.
7. The cost estimate and observed billing data are recorded, and actual charges are compared with the USD 1 target.
8. The report explains what worked, what did not, and what should change before production.

If a target is not met, document the actual result and cause rather than changing the record to imply success.
