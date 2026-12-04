# Infrastructure as Code (IaC) Guidelines


## Multi-Version Terraform Management
- **Version Isolation:** This repository uses different Terraform CLI and provider versions across modules (e.g., New Relic vs. Azure). **NEVER** globally upgrade or overwrite `required_version` across the repo.
- **Version Detection:** Before running any `terraform` CLI command (`init`, `validate`, `plan`), inspect the target directory's `versions.tf` (or `.terraform-version` / `.tool-versions`) and switch to the matching binary using `tfenv use` or `asdf`.
- **Subdirectory Rules:** Always check for and obey local `CLAUDE.md` files inside specific provider/module directories (`modules/newrelic/`, `modules/azure/`, etc.).

## Tech Stack & Tooling
- **Cloud Provider:** AWS/Azure
- **Validation & Linting:** `tflint`, `checkov`, `tfsec`, `terraform fmt`
- **State Backend:** Remote S3 + DynamoDB locking (never configure local state)

## Repository Structure
- `modules/` — Reusable, opinionated infrastructure modules (must contain `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, and `README.md`).
- `environments/` — Environment-specific root configurations (`dev/`, `staging/`, `prod/`).
- `policies/` — OPA / Sentinel or Checkov custom security policies.

## Validation & CLI Commands
Always run these commands after generating or modifying `.tf` files:
- Format code: `terraform fmt -recursive`
- Validate syntax: `terraform validate`
- Lint resources: `tflint --recursive`
- Security scan: `checkov -d . --quiet`

## Coding & Naming Conventions
- **Naming:** Use `snake_case` for all Terraform resources, variables, outputs, and local values.
- **Resource Names:** Name singular resources `this` when a module creates only one instance of that resource type (e.g., `resource "aws_vpc" "this"`).
- **Variables:** Every variable MUST include a `description` and an explicit `type`. Add `validation` blocks for environment names, CIDR blocks, and instance sizes.
- **Tagging:** Enforce default tags (`Environment`, `ManagedBy = "Terraform"`, `Owner`, `Project`) via provider `default_tags` or a centralized `locals` block.
- **Pinning:** Pin exact provider versions in `versions.tf` using `~>` constraints.

## Security & Guardrails (Strict Rules)
- **DO NOT** hardcode secrets, API keys, account IDs, or credentials. Always pull sensitive values from AWS Secrets Manager or SSM Parameter Store data sources.
- **DO NOT** create IAM policies with `"Action": "*"` or `"Resource": "*"`. Follow strict least-privilege principles.
- **DO NOT** expose storage buckets, databases, or internal load balancers to `0.0.0.0/0` unless explicitly requested for a public-facing ingress.
- **DO NOT** run `terraform apply` or `terraform destroy` automatically; stop at `terraform plan` and output the summary for human review.
- **ALWAYS** enable encryption at rest (KMS) and encryption in transit (TLS 1.2+) by default on storage, databases, and queues.

## Output Expectations
When generating new infrastructure:
1. Create modular, reusable code rather than monolithic files.
2. Generate or update the module's `README.md` documenting inputs, outputs, and usage examples.
3. Summarize any required manual prerequisites (e.g., pre-existing KMS keys or state buckets).
