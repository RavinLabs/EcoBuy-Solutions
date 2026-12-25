# 7. Cost and Free Tier plan

## 7.1 Budget statement

The assignment scenario sets a target of **USD 1 for one month**. The design is for a low-volume PoC, not commercial traffic. No architecture can be guaranteed to cost USD 1 without the account’s current offer, Region, traffic, data-transfer volume, retention settings, and actual deployment configuration.

## 7.2 Current offer versus assignment wording

The task brief refers to a general 12-month Free Tier. AWS's current sign-up experience has a separate Free account plan with limited service access and a six-month maximum term; do not apply the task's 12-month description to this account (Amazon Web Services [AWS], n.d.-b, n.d.-r, n.d.-s). On 25 December 2026, the CLI returned account plan `FREE`, status `ACTIVE`, and expiry date 19 June 2027. This account-level result is recorded in evidence PRE-001. The Free Tier usage API returned no usage rows at baseline. The response did not include a remaining-credit amount, so no credit balance is claimed.

AWS describes the Free account plan as having no charges before the account is upgraded to a Paid plan. The PoC will remain on the Free plan and use only services listed for this account experience. AWS documents S3, CloudFront, API Gateway, Lambda, DynamoDB, CloudWatch, IAM, and AWS Budgets as included services; cross-Region features are not supported (AWS, n.d.-b, n.d.-d, n.d.-s). The account plan is scheduled to expire on 19 June 2027; capture evidence and clean up before that date. Do not upgrade the account to pursue this assignment.

The task’s reference to a USD 1 card charge should not be treated as the project’s cloud budget. AWS’s current sign-up page describes a temporary USD 1 authorization hold when verification is requested; that is separate from ongoing service charges. Verify the actual sign-up flow and account terms (AWS, n.d.-r).

## 7.3 Deployed cost inputs and estimate status

The values below describe the deployed PoC and the available smoke-test evidence. They are not a month-long traffic forecast and are not an AWS Pricing Calculator result. No calculator estimate was saved, so the paid-plan estimate remains an open item for the final report (AWS, n.d.-c).

| Service | Deployed configuration or observed input | Limitation for a monthly estimate |
|---|---|---|
| Amazon S3 | One private static storefront bucket; Block Public Access enabled; SSE-S3 encryption | Monthly stored bytes and request volume were not measured for a full month |
| Amazon CloudFront | One distribution using `PriceClass_100`; live HTTPS storefront | End-user data transfer and monthly request volume were not measured |
| API Gateway | Regional HTTP API with two routes; stage throttle set to 10 requests/second and burst 20; smoke-test metric showed 6 requests in the captured hour | The smoke-test count is not a representative monthly demand forecast |
| AWS Lambda | `nodejs24.x`, ARM64, 128 MB, 5-second timeout; the captured hour showed 5 invocations and 0 errors | Average billed duration and month-long invocation count were not established |
| Amazon DynamoDB | On-demand table; four synthetic catalogue products and a verified demo-order flow | Table bytes, monthly read/write units, and a month-long order rate were not measured |
| Amazon CloudWatch | Lambda log group configured with 7-day retention | Log ingestion and stored log volume were not measured over a full month |
| Other | No NAT Gateway, load balancer, EC2 instance, RDS database, custom domain, or multi-Region replica is part of this deployment | Any future addition needs a revised estimate |

For a defensible paid-plan estimate, use the actual deployed settings above and state a separate, clearly labelled traffic scenario. Save the calculator export or estimate link with its date, Region, assumptions, and exclusions; compare it with billing after a representative period. Do not present the small smoke-test sample as a forecast (AWS, n.d.-c).

## 7.4 Cost controls

- Build only the resources in the approved design.
- Do not create an EC2 instance, NAT Gateway, load balancer, RDS database, paid WAF configuration, or custom domain unless the estimate is updated and the task requires it.
- Use a small synthetic catalogue and short demo period.
- Set CloudWatch log retention to the shortest period that still supports the assignment evidence.
- No AWS Budget existed at baseline. The current Free plan is the account-level cost guardrail; do not describe a USD 1 Budget or email alert as configured. If the account is ever upgraded, stop deployment and re-check the spend limit and alert configuration first.
- Review current-month cost, credits, and service usage in Billing and Cost Management.
- Tag project resources and keep an inventory.
- Stop the demo and remove unneeded resources after capturing evidence.

If the plan changes, an AWS Budget can provide a warning but does not by itself guarantee a hard USD 1 spending cap. Treat alerts as a reporting control, not a substitute for low usage and cleanup (AWS, n.d.-m).

## 7.5 Evidence to collect

- Pricing Calculator export/link and assumptions.
- Account Free Tier/credits status with sensitive details redacted.
- Account plan evidence and, if the account plan later changes, any actual budget configuration and threshold alerts.
- Cost Explorer or Billing view after the implementation period.
- Resource inventory before cleanup and cleanup confirmation.
- Actual amount charged or credited, with the time period and known limitations.

## 7.6 Observed cost snapshot

At 02:07 UTC on 25 December 2026, Cost Explorer returned **USD 0.00** as the account-level daily UnblendedCost for 25 December. The result is recorded in `evidence/aws/cli/cost-check-2026-12-25.json`. It is not project-attributed and does not establish the final cost for a full month. The AWS Free plan was active at the time, and no AWS Budget was configured. Recheck Cost Explorer after the PoC period and before any account-plan change. Do not describe the USD 1 scenario as a configured hard cap.

If the actual amount exceeds USD 1, record the amount and cause accurately, stop further usage, and explain the corrective action. Do not describe a charge as zero unless billing evidence supports it.
