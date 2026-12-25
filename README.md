# EcoBuy AWS PoC

A student project built as a practical, evidence-led AWS solutions architecture exercise for Task 1: a scalable e-commerce startup. The portfolio version uses a fictional eco-friendly shop and a deliberately small proof of concept.

## What the PoC demonstrates

- Global delivery of a static storefront through Amazon CloudFront.
- A private Amazon S3 origin protected by CloudFront Origin Access Control (OAC).
- A regional API Gateway HTTP API integrated with AWS Lambda.
- A small Amazon DynamoDB single-table model for a synthetic catalogue and mock orders.
- IAM least privilege, encryption, basic CloudWatch monitoring, budget review, and resource cleanup.

The demo does not accept customer information, process payments, or claim production readiness. It is designed to demonstrate service choices and operational evidence at student-project scale.

## Architecture

![EcoBuy AWS architecture](docs/figures/architecture-overview.svg)

The detailed request sequence and four-week delivery baseline are in [docs/figures](docs/figures/README.md). The diagram shows the deployed design; live results are recorded in the evidence files.

## Project state

The PoC is deployed in `eu-north-1` under an active AWS Free account plan. The storefront is [live on CloudFront](https://d17lpky83qiyj0.cloudfront.net/). Live checks returned HTTP 200 for the site and catalogue, four products, a successful CORS preflight, a stored and read-back mock order, and HTTP 403 for direct S3 access. See [the verification evidence](evidence/aws/cli/deployment-verification-2026-12-25.md).

The CloudWatch smoke-test snapshot showed five Lambda invocations, zero Lambda errors, and zero API Gateway 5xx responses. Cost Explorer showed USD 0.00 account-level daily cost for 25 December 2026; this is not a one-month final bill or project-only attribution. The account has no configured AWS Budget and must not be upgraded for this PoC. The project is published at [RavinLabs/EcoBuy-Solutions](https://github.com/RavinLabs/EcoBuy-Solutions); Console screenshots and the final university report remain to be prepared.

## Start here

1. Read [the project documentation index](docs/README.md).
2. Read [the implementation runbook](docs/09-implementation-runbook.md), [cost controls](docs/07-cost-and-free-tier.md), and [security plan](docs/06-security-and-iam.md).
3. Use [the source README](src/README.md) for the app and [the infrastructure README](infra/README.md) for deployment.
4. Run `scripts/verify.ps1` to repeat the live checks; inspect [the evidence register](docs/10-verification-and-evidence.md) before preparing the Word submission.

## Repository hygiene

The IU exam task PDFs, course guideline files, submissions, local credentials, and unredacted AWS screenshots are not portfolio source files. Repository exclusions are listed in .gitignore. Review every file and screenshot before publishing a public repository.
