variable "newrelic_parent_account_id" {
  type        = number
  description = "Parent (organization) New Relic account ID the provider authenticates against."
}

variable "newrelic_api_key" {
  type        = string
  description = "New Relic USER API key (NRAK-...) of an organization admin."
  sensitive   = true
}

variable "newrelic_region" {
  type        = string
  description = "Provider region: US or EU."
  default     = "US"

  validation {
    condition     = contains(["US", "EU"], var.newrelic_region)
    error_message = "newrelic_region must be US or EU."
  }
}

variable "account_name" {
  type        = string
  description = "Name of the New Relic sub-account to create."
}

variable "app_name" {
  type        = string
  description = "APM application name the alert conditions monitor."
}

variable "alert_emails" {
  type        = list(string)
  description = "Email addresses that receive alert notifications."
  default     = []
}

variable "alert_webhook_url" {
  type        = string
  description = "Optional webhook URL that receives alert notifications."
  default     = null
}
