# 6. Security and IAM plan

## 6.1 Security objectives

- Prevent unauthorized changes to AWS resources.
- Limit the impact of a compromised application component.
- Keep static objects private at the S3 origin.
- Encrypt user-to-service traffic and stored application data.
- Avoid collecting information that this PoC does not need.
- Collect useful operational evidence without logging sensitive user data.

## 6.2 Human and service identities

| Principal | Intended access | Controls |
|---|---|---|
| AWS account root user | Account recovery and exceptional account administration only | MFA; no access keys; not used for normal project work |
| Project operator/deployer | Create and configure only the project’s required services | MFA or short-lived console credentials; no shared credentials; record the actual profile/role |
| Reviewer/read-only role | Inspect resources and evidence | Read-only access scoped to the project where practical |
| Lambda execution role | Query catalogue items, get selected product records, write mock orders, and write its CloudWatch logs | Trust policy limited to Lambda; permissions limited to required table and log group |
| CloudFront service principal | Read objects from the static S3 origin | Bucket policy scoped to the distribution ARN through OAC |

Do not put access keys, session tokens, passwords, or other credentials in source files, screenshots, logs, or the report. Do not share a root login among fictional developers.

## 6.3 Minimum security configuration

- Turn on S3 Block Public Access for the website bucket.
- Use an S3 REST endpoint and CloudFront OAC, not a public S3 website endpoint, for the selected design.
- Require HTTPS from viewers to CloudFront and from the application client to API Gateway.
- Confirm the S3 bucket's server-side encryption and DynamoDB's default encryption-at-rest setting. DynamoDB uses an AWS-owned key by default, so the PoC does not create a customer-managed KMS key (Amazon Web Services [AWS], n.d.-g).
- Give Lambda only the table operations it needs: Query and GetItem for catalogue/product reads and PutItem for mock-order writes, plus required log-write actions.
- Do not give the Lambda role broad administrator access.
- Validate API request fields and cap the number of items/quantity in a mock order.
- Configure a modest API throttle for the demonstration. Keep detailed request bodies out of logs.
- Use a short CloudWatch log retention period, provisionally seven days, and record the selected value.
- Use resource tags such as Project=EcoBuyPoC, Owner, and ExpiryDate.

## 6.4 Shared responsibility

AWS protects the underlying cloud infrastructure. EcoBuy’s project owner remains responsible for application code, IAM, data classification, service configuration, encryption choices, monitoring, and response procedures (Amazon Web Services [AWS], n.d.-q). The report should apply this model to the services actually used, rather than say simply that “AWS handles security.”

CloudFront OAC can restrict S3 origin access to the intended distribution when paired with a distribution-scoped bucket policy (AWS, n.d.-o).

## 6.5 Security evidence

Capture:

1. Root MFA or account-security status without exposing recovery information.
2. Human role/policy summary, with identifiers redacted where appropriate.
3. Lambda execution-role policy showing only required data and logging actions.
4. S3 Block Public Access and OAC/bucket-policy configuration.
5. S3 server-side encryption and DynamoDB encryption-at-rest setting, with the key type recorded.
6. API HTTPS endpoint configuration and throttling/input validation details.
7. CloudWatch log-retention setting.

Never capture or submit secret values. Redact account identifiers, email addresses, unique URLs, or other information that the student does not want published in a portfolio.
