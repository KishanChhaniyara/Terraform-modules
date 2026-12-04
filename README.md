# Terraform-modules
AI Assisted Development

| Path | Purpose |
|---|---|
| `modules/newrelic/` | New Relic account and alert-policy modules |
| `modules/azure/` | Azure modules (work in progress, excluded from CI) |
| `environments/{dev,staging,prod}/` | Root configs per environment (S3 backend, ephemeral env-var secrets, Terraform >= 1.10) |
| `policies/` | OPA/Conftest compliance policies |

## Prerequisites
- S3 bucket and DynamoDB lock table (set in `environments/backend.hcl` for local runs)
- GitHub **Environments** `dev`, `staging`, `prod`, each with secrets `NEW_RELIC_API_KEY` (org-admin `NRAK-` key) and `NEW_RELIC_ACCOUNT_ID`
- GitHub repo **variables** `AWS_ROLE_ARN` (OIDC role with state-bucket/lock-table access), `TF_STATE_BUCKET`, `TF_STATE_REGION`, `TF_STATE_LOCK_TABLE`

Credentials are ephemeral input variables: they are read from `TF_VAR_*` env vars and never stored in state or plan files. CI only plans; nothing is applied automatically.

## Running a plan in CI
Checks run on every push and pull request. `terraform plan` only runs when triggered manually:
**Actions → Terraform CI → Run workflow**, then pick `dev`, `staging` or `prod` (default `none` skips the plan).

## Local usage
```sh
cd environments/dev
export TF_VAR_newrelic_api_key="NRAK-..."
export TF_VAR_newrelic_account_id="1234567"
terraform init -backend-config=../backend.hcl
terraform plan
```
