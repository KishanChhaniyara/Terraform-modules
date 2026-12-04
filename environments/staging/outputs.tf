output "account_id" {
  description = "ID of the created New Relic sub-account."
  value       = module.newrelic_account.account_id
}

output "license_key" {
  description = "Ingest license key for agents in the new account."
  value       = module.newrelic_account.license_key
  sensitive   = true
}

output "alert_policy_id" {
  description = "ID of the alert policy."
  value       = module.newrelic_alerts.policy_id
}

output "alert_condition_ids" {
  description = "Map of condition name => ID."
  value       = module.newrelic_alerts.condition_ids
}

output "workflow_id" {
  description = "ID of the notification workflow."
  value       = module.newrelic_alerts.workflow_id
}
