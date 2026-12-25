# PRE-001 — Sanitized AWS pre-deployment baseline

**Captured:** 25 December 2026<br>
**Profile:** `ecobuy-poc`<br>
**AWS Region:** `eu-north-1` (Stockholm)<br>
**Purpose:** Record the real account and project baseline before creating EcoBuy resources.

## Commands used

```powershell
aws sts get-caller-identity --profile ecobuy-poc --region eu-north-1
aws configure get region --profile ecobuy-poc
aws freetier get-account-plan-state --profile ecobuy-poc --region us-east-1
aws budgets describe-budgets --account-id <redacted> --profile ecobuy-poc --region us-east-1
```

The account identifier and role ARN were checked locally and intentionally omitted from this evidence file. The temporary credentials are not recorded.

## Sanitized results

- CLI sign-in completed successfully; STS returned the intended project account.
- Profile Region: `eu-north-1`.
- Free Tier account plan: `FREE`; status: `ACTIVE`; expiry: `2027-06-19`.
- The Free Tier usage query returned an empty result at baseline. The account-plan response did not include a remaining-credit amount.
- The Budgets query succeeded and returned no budgets.
- Scoped inventory found zero matching `ecobuy*` resources in S3, Lambda, DynamoDB, and API Gateway in `eu-north-1`; it found zero CloudFront distributions with an EcoBuy comment.
- No EcoBuy resource was created by these checks.

## Limits of this evidence

The resource inventory checks only the named services and the `ecobuy*` prefix. It is not a full account inventory. This CLI record is not a console screenshot and does not prove a deployed application. AWS documents the Free account plan and supported services separately (Amazon Web Services, n.d.-b, n.d.-s in the project reference list).
