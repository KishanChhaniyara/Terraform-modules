variable "create_account" {
  type        = bool
  description = "Create a new New Relic sub-account. Set to false to manage keys for an existing account."
  default     = true
}

variable "name" {
  type        = string
  description = "Name of the New Relic sub-account to create (used when create_account = true)."
  default     = null

  validation {
    condition     = var.name == null ? true : length(trimspace(var.name)) > 0
    error_message = "name must not be empty."
  }
}

variable "region" {
  type        = string
  description = "Data center region for the new account: us01 or eu01."
  default     = "us01"

  validation {
    condition     = contains(["us01", "eu01"], var.region)
    error_message = "region must be one of: us01, eu01."
  }
}

variable "existing_account_id" {
  type        = number
  description = "ID of an existing New Relic account (used when create_account = false)."
  default     = null
}

variable "create_license_key" {
  type        = bool
  description = "Create an ingest LICENSE key for APM agents, infrastructure and log forwarding."
  default     = true
}

variable "create_browser_key" {
  type        = bool
  description = "Create an ingest BROWSER key for Browser monitoring."
  default     = false
}

variable "key_name_prefix" {
  type        = string
  description = "Prefix used when naming API keys. Defaults to the account name."
  default     = null
}

variable "user_api_keys" {
  type = map(object({
    user_id = number
    notes   = optional(string, "Managed by Terraform")
  }))
  description = "USER API keys to create, keyed by a short name (e.g. { ci = { user_id = 1001234 } })."
  default     = {}
}
