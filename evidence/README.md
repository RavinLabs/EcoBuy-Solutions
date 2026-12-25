# AWS evidence folder

Sanitized AWS CLI and HTTP evidence has been captured in `evidence/aws/cli/`. No AWS Console screenshots have been captured yet.

Suggested layout:

- evidence/aws/private/ — original console screenshots; keep local and untracked
- evidence/aws/report-ready/ — redacted copies reviewed for the report
- evidence/aws/cli/ — sanitized AWS CLI output, if useful

`evidence/aws/cli/predeployment-baseline-2026-12-25.md`, `evidence/aws/cli/latest-verification.json`, `evidence/aws/cli/deployment-verification-2026-12-25.md`, and `evidence/aws/cli/cost-check-2026-12-25.json` record real account and deployment results. `evidence/aws/report-ready/` still contains only guidance; prepare redacted screenshots there if the final report needs them.

Use the evidence IDs in [the verification register](../docs/10-verification-and-evidence.md). Record the capture time and result, and remove sensitive account details from report-ready copies. Never store AWS credentials here.
