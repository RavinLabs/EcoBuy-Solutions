# EcoBuy application source

This directory contains the deployed static storefront and Node.js Lambda handler for the EcoBuy PoC. The live checks and sanitized outcomes are recorded in `evidence/aws/cli/deployment-verification-2026-12-25.md`.

## Layout

| Path | Purpose |
|---|---|
| src/web/index.html | Accessible storefront shell and mock-order notice |
| src/web/styles.css | Responsive, dependency-free storefront styling |
| src/web/app.js | Loads the catalogue and submits a synthetic mock order |
| src/web/config.example.js | Example API base URL configuration; copy locally to ignored config.js |
| src/lambda/index.mjs | HTTP API v2 Lambda handler for GET /products and POST /demo-orders |
| src/lambda/package.json | Lambda runtime and AWS SDK for JavaScript v3 dependencies |
| src/lambda/package-lock.json | Resolved dependency versions for repeatable packaging |
| src/lambda/seed-data.example.json | Synthetic DynamoDB catalogue records for the PoC |

## API contract

### GET /products

Returns { "products": [...] }. Each product has a productId, name, category, description, and integer priceCents.

### POST /demo-orders

Accepts only an items array. Each entry contains a productId and integer quantity from 1 through 5. Duplicate product IDs are rejected; the maximum is 10 distinct line items. The handler reloads the listed products, calculates an integer-cent total, and writes a mock order. It rejects extra request properties so callers cannot submit customer details.

The operation does not authorize or capture a payment. Do not connect a payment provider or enter real customer information in this PoC.

## Configuration and deployment assumptions

- Lambda runtime: Node.js 24.x; deployed and verified on 25 December 2026.
- Lambda environment variable: TABLE_NAME, set to the actual DynamoDB table name.
- DynamoDB keys: string partition key PK and string sort key SK.
- HTTP API routes: GET /products and POST /demo-orders.
- API Gateway HTTP API CORS is restricted to the deployed CloudFront storefront origin, GET and POST, and the Accept and Content-Type headers; no wildcard origin is used.
- Copy src/web/config.example.js to src/web/config.js and set the deployed API base URL. config.js is intentionally ignored by Git.
- Bundle the Lambda code and its dependencies according to the final console packaging steps in the runbook. Do not commit credentials or deployment archives.

`infra/ecobuy-poc.yaml` defines the application stack. Run `scripts/deploy.ps1` to deploy or update it and `scripts/verify.ps1` to check the live flows. Do not commit the generated `config.js`, dependency archive, AWS credentials, account identifiers, or unredacted evidence.
