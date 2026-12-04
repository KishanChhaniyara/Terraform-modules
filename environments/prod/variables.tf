variable "environment" {
  type        = string
  description = "Deployment environment."

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "project" {
  type        = string
  description = "Project name, used for naming and the Project tag."

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,40}$", var.project))
    error_message = "project must be lowercase alphanumeric/hyphens, 2-41 chars, starting with a letter."
  }
}

variable "owner" {
  type        = string
  description = "Owning team, used for the Owner tag."
}

variable "newrelic_region" {
  type        = string
  description = "New Relic provider region: US or EU."
  default     = "US"

  validation {
    condition     = contains(["US", "EU"], var.newrelic_region)
    error_message = "newrelic_region must be US or EU."
  }
}

variable "newrelic_api_key" {
  type        = string
  description = "Org-admin New Relic USER API key (NRAK-...). Set via TF_VAR_newrelic_api_key."
  sensitive   = true
  ephemeral   = true

  validation {
    condition     = startswith(var.newrelic_api_key, "NRAK-")
    error_message = "newrelic_api_key must be a USER API key starting with NRAK-."
  }
}

variable "newrelic_account_id" {
  type        = number
  description = "Parent New Relic account ID. Set via TF_VAR_newrelic_account_id."
  ephemeral   = true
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
