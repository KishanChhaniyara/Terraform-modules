output "policy_id" {
  description = "ID of the alert policy."
  value       = newrelic_alert_policy.this.id
}

output "policy_name" {
  description = "Name of the alert policy."
  value       = newrelic_alert_policy.this.name
}

output "condition_ids" {
  description = "Map of NRQL condition name => condition ID."
  value       = { for k, c in newrelic_nrql_alert_condition.this : k => c.id }
}

output "channel_ids" {
  description = "IDs of all notification channels created."
  value       = local.channel_ids
}

output "workflow_id" {
  description = "ID of the workflow (null when no notification targets are configured)."
  value       = try(newrelic_workflow.this[0].id, null)
}
