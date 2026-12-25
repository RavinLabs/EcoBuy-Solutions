# Infrastructure deployment

The PoC uses two CloudFormation stacks in `eu-north-1`:

1. `ecobuy-poc-assets` creates a private, encrypted S3 bucket for the Lambda deployment package.
2. `ecobuy-poc` creates the private storefront bucket, CloudFront distribution with Origin Access Control, HTTP API, Lambda function, least-privilege execution role, CloudWatch log group, and DynamoDB table.

Run `scripts/deploy.ps1` from the repository root after completing the AWS CLI browser sign-in. The script refuses to deploy unless the `ecobuy-poc` profile reports an active Free account plan. It does not upgrade the account plan. Run `scripts/verify.ps1` after deployment to check the storefront, CORS, catalogue, mock-order write/readback, and private S3 origin.

The deploy script writes the API URL to ignored `src/web/config.js`, seeds only synthetic catalogue items, and uploads the static storefront. The verification script records a sanitized JSON result at `evidence/aws/cli/latest-verification.json`. Do not commit the generated config or unredacted command output.

The deployment is a student PoC. It does not process payments or personal data, and it is not production-ready. CloudFront is globally distributed; the API, Lambda, and DynamoDB table remain in the assigned Stockholm Region. The API has a low initial throttle limit and no multi-Region failover.

The resources remain deployed for the live portfolio PoC. When cleanup is approved, disable the CloudFront distribution in the console and wait for its status to return to `Deployed`. Empty the storefront bucket, then delete the `ecobuy-poc` stack. Empty the private deployment-artifact bucket, then delete the `ecobuy-poc-assets` stack. Recheck Cost Explorer and the resource inventory. The deployment script does not perform cleanup.
