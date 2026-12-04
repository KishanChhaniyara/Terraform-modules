variable "account_id" {
  type        = number
  description = "New Relic account ID. Defaults to the provider's account_id when null."
  default     = null
}

variable "policy_name" {
  type        = string
  description = "Name of the alert policy."
}

variable "incident_preference" {
  type        = string
  description = "How incidents are grouped: PER_POLICY, PER_CONDITION or PER_CONDITION_AND_TARGET."
  default     = "PER_CONDITION"

  validation {
    condition     = contains(["PER_POLICY", "PER_CONDITION", "PER_CONDITION_AND_TARGET"], var.incident_preference)
    error_message = "incident_preference must be PER_POLICY, PER_CONDITION or PER_CONDITION_AND_TARGET."
  }
}

variable "nrql_conditions" {
  type = map(object({
    query                          = string
    description                    = optional(string)
    enabled                        = optional(bool, true)
    runbook_url                    = optional(string)
    violation_time_limit_seconds   = optional(number, 86400)
    aggregation_window             = optional(number, 60)
    aggregation_method             = optional(string, "event_flow")
    aggregation_delay              = optional(number, 120)
    fill_option                    = optional(string, "none")
    fill_value                     = optional(number)
    expiration_duration            = optional(number)
    open_violation_on_expiration   = optional(bool, false)
    close_violations_on_expiration = optional(bool, true)

    critical = object({
      threshold             = number
      operator              = optional(string, "above")
      threshold_duration    = optional(number, 300)
      threshold_occurrences = optional(string, "all")
    })

    warning = optional(object({
      threshold             = number
      operator              = optional(string, "above")
      threshold_duration    = optional(number, 300)
      threshold_occurrences = optional(string, "all")
    }))
  }))
  description = "Static NRQL alert conditions keyed by condition name."
  default     = {}

  validation {
    condition = alltrue([
      for c in values(var.nrql_conditions) : alltrue([
        for t in compact([c.critical.operator, try(c.warning.operator, null)]) :
        contains(["above", "above_or_equals", "below", "below_or_equals", "equals", "not_equals"], t)
      ])
    ])
    error_message = "operator must be one of: above, above_or_equals, below, below_or_equals, equals, not_equals."
  }

  validation {
    condition = alltrue([
      for c in values(var.nrql_conditions) : contains(["event_flow", "event_timer", "cadence"], c.aggregation_method)
    ])
    error_message = "aggregation_method must be one of: event_flow, event_timer, cadence."
  }

  validation {
    condition = alltrue([
      for c in values(var.nrql_conditions) : contains(["none", "last_value", "static"], c.fill_option)
    ])
    error_message = "fill_option must be one of: none, last_value, static."
  }
}

# ---------------------------------------------------------------------------
# Notifications
# ---------------------------------------------------------------------------

variable "email_recipients" {
  type        = list(string)
  description = "Email addresses to notify. Leave empty to skip the email destination/channel."
  default     = []
}

variable "webhooks" {
  type = map(object({
    url     = string
    payload = optional(string)
  }))
  description = "Webhook destinations keyed by name. payload overrides the default JSON template."
  default     = {}
}

variable "workflow_enabled" {
  type        = bool
  description = "Enable the workflow that routes this policy's issues to the notification channels."
  default     = true
}

variable "notification_triggers" {
  type        = list(string)
  description = "Issue events that trigger notifications."
  default     = ["ACTIVATED", "ACKNOWLEDGED", "CLOSED"]
}

variable "muting_rules_handling" {
  type        = string
  description = "NOTIFY_ALL_ISSUES, DONT_NOTIFY_FULLY_MUTED_ISSUES or DONT_NOTIFY_FULLY_OR_PARTIALLY_MUTED_ISSUES."
  default     = "NOTIFY_ALL_ISSUES"
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to every NRQL condition entity (e.g. Environment, ManagedBy, Owner, Project)."
  default     = {}
}
