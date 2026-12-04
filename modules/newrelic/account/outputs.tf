output "account_id" {
  description = "ID of the New Relic account (created or existing)."
  value       = local.account_id
}

output "account_name" {
  description = "Name of the created account (null when using an existing account)."
  value       = var.create_account ? newrelic_account_management.this[0].name : null
}

output "license_key" {
  description = "Ingest LICENSE key."
  value       = try(newrelic_api_access_key.license[0].key, null)
  sensitive   = true
}

output "browser_key" {
  description = "Ingest BROWSER key."
  value       = try(newrelic_api_access_key.browser[0].key, null)
  sensitive   = true
}

output "user_api_keys" {
  description = "Map of USER API keys keyed by the names passed in user_api_keys."
  value       = { for k, v in newrelic_api_access_key.user : k => v.key }
  sensitive   = true
}
