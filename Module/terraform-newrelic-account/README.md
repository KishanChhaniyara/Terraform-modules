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
provider "newrelic" {
  account_id = var.parent_account_id   # or NEW_RELIC_ACCOUNT_ID
  api_key    = var.newrelic_api_key    # or NEW_RELIC_API_KEY
  region     = "US"
}

module "nr_account" {
  source = "./Module/terraform-newrelic-account"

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
  source              = "./Module/terraform-newrelic-account"
  create_account      = false
  existing_account_id = 1234567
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
