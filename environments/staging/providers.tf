# Credentials are ephemeral input variables injected by CI as environment variables
# (TF_VAR_newrelic_api_key, TF_VAR_newrelic_account_id). They are never written to state or plan files.
provider "newrelic" {
  account_id = var.newrelic_account_id
  api_key    = var.newrelic_api_key
  region     = var.newrelic_region
}
