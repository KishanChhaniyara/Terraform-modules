resource "newrelic_account_management" "this" {
  count = var.create_account ? 1 : 0

  name   = var.name
  region = var.region

  lifecycle {
    precondition {
      condition     = var.name != null
      error_message = "name is required when create_account = true."
    }
  }
}

locals {
  account_id = var.create_account ? tonumber(newrelic_account_management.this[0].id) : var.existing_account_id
  key_prefix = coalesce(var.key_name_prefix, var.name, "account-${coalesce(var.existing_account_id, 0)}")
}

resource "newrelic_api_access_key" "license" {
  count = var.create_license_key ? 1 : 0

  account_id  = local.account_id
  key_type    = "INGEST"
  ingest_type = "LICENSE"
  name        = "${local.key_prefix}-license"
  notes       = "Ingest license key managed by Terraform"

  lifecycle {
    precondition {
      condition     = local.account_id != null
      error_message = "existing_account_id is required when create_account = false."
    }
  }
}

resource "newrelic_api_access_key" "browser" {
  count = var.create_browser_key ? 1 : 0

  account_id  = local.account_id
  key_type    = "INGEST"
  ingest_type = "BROWSER"
  name        = "${local.key_prefix}-browser"
  notes       = "Browser ingest key managed by Terraform"
}

resource "newrelic_api_access_key" "user" {
  for_each = var.user_api_keys

  account_id = local.account_id
  key_type   = "USER"
  user_id    = each.value.user_id
  name       = "${local.key_prefix}-${each.key}"
  notes      = each.value.notes
}
