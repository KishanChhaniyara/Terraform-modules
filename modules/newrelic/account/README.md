# terraform-newrelic-account

Creates a New Relic sub-account (or targets an existing one) and provisions its API keys.

## Resources
- `newrelic_account_management` – sub-account (optional)
- `newrelic_api_access_key` – ingest LICENSE / BROWSER keys and USER keys

## Requirements
- Terraform >= 1.3, provider `newrelic/newrelic` ~> 3.0
- The provider's USER API key must belong to an **organization admin** to create accounts.
- New Relic does not allow account deletion via API; `terraform destroy` may fail or only drop
  the account from state — cancel it in the New Relic UI if needed.

## Usage
```hcl
# Credentials are ephemeral variables set from CI env vars
# (TF_VAR_newrelic_api_key, TF_VAR_newrelic_account_id); see environments/
provider "newrelic" {
  account_id = var.newrelic_account_id
  api_key    = var.newrelic_api_key
  region     = "US"
}

module "nr_account" {
  source = "../../modules/newrelic/account"

  name               = "payments-prod"
  region             = "us01"
  create_license_key = true
  create_browser_key = true

  user_api_keys = {
    ci = { user_id = 1001234, notes = "CI pipeline key" }
  }
}

# Existing account – keys only
module "nr_keys" {
  source              = "../../modules/newrelic/account"
  create_account      = false
  existing_account_id = var.existing_account_id
  key_name_prefix     = "legacy"
}
```

## Inputs
| Name | Type | Default | Description |
|---|---|---|---|
| create_account | bool | `true` | Create a new sub-account |
| name | string | `null` | Account name (required when creating) |
| region | string | `"us01"` | `us01` or `eu01` |
| existing_account_id | number | `null` | Existing account ID (when not creating) |
| create_license_key | bool | `true` | Create ingest LICENSE key |
| create_browser_key | bool | `false` | Create ingest BROWSER key |
| key_name_prefix | string | `null` | Key name prefix (defaults to account name) |
| user_api_keys | map(object) | `{}` | USER keys: `{ name = { user_id, notes } }` |

## Outputs
`account_id`, `account_name`, `license_key` (sensitive), `browser_key` (sensitive), `user_api_keys` (sensitive)
