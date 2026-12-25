# 13. Risk register

| ID | Risk | Probability / impact | Early signal | Mitigation | Owner |
|---|---|---|---|---|---|
| R-01 | AWS credentials are unavailable or the account lacks service permissions | Medium / High | STS identity call fails or console access is restricted | Complete browser login; verify account/role before resource creation; ask the tutor/account owner about permitted services | Student/project operator |
| R-02 | Actual AWS charges exceed USD 1 | Medium / High | Estimate exceeds target, budget alert, or usage appears unexpectedly | Estimate first; restrict features and usage; set alerts; monitor billing; clean up promptly; report actual cost | Student/project operator |
| R-03 | Assignment’s Free Tier note conflicts with current account offer | High / Medium | Billing console shows different Free Tier period or eligible services | Record the assignment assumption separately from account facts; use current account page and official pricing docs | Student/architect |
| R-04 | S3 bucket is accidentally public | Low / High | Public access test succeeds or console shows public access | Keep Block Public Access on; use CloudFront OAC and a distribution-scoped bucket policy; capture proof | Developer/operator |
| R-05 | Lambda permissions are broader than required | Medium / High | Role has administrator or wildcard data permissions | Grant only needed DynamoDB actions/table and log actions; review policy screenshot | Developer/operator |
| R-06 | A demo API is abused or receives malformed input | Medium / Medium | Unexpected request volume or validation errors | Keep data synthetic; validate fields/quantities; set API throttling; monitor 4xx/5xx and counts | Developer |
| R-07 | Report claims are stronger than evidence | Medium / High | Text says “implemented,” “secure,” or “under budget” without a corresponding record | Maintain evidence register; use “planned,” “observed,” and “not tested” accurately; review claims before submission | Student/author |
| R-08 | Course-specific word/page/template requirement is missed | Medium / High | Current MyCampus instructions differ from local general guideline | Check course room and Turnitin instructions before final Word formatting | Student |
| R-09 | Student uses real personal/payment data in the PoC | Low / High | Demo form requests name, address, email, or card data | Keep mock order payload to synthetic product IDs and quantities; remove unnecessary fields | Developer |
| R-10 | Cleanup is incomplete and resources continue to incur cost | Medium / High | Resource inventory still contains project items after the demo | Use tagged inventory and cleanup checklist; verify every service and Region; retain only authorized resources | Student/operator |

## Risk review cadence

Review risks at scope approval, before deployment, after implementation, and before report submission. Record changes to probability, impact, mitigation, and owner in the implementation log.
