module "newrelic_account" {
  source = "./Module/terraform-newrelic-account"

  name               = var.account_name
  region             = var.newrelic_region == "EU" ? "eu01" : "us01"
  create_license_key = true
  create_browser_key = false
}

module "newrelic_alerts" {
  source = "./Module/terraform-newrelic-alert-policy"

  account_id          = module.newrelic_account.account_id
  policy_name         = "${var.app_name}-alerts"
  incident_preference = "PER_CONDITION"

  nrql_conditions = {
    "${var.app_name} - High error rate" = {
      query    = "SELECT percentage(count(*), WHERE error IS true) FROM Transaction WHERE appName = '${var.app_name}'"
      critical = { threshold = 5 }
      warning  = { threshold = 2 }
    }

    "${var.app_name} - High p95 latency" = {
      query    = "SELECT percentile(duration, 95) FROM Transaction WHERE appName = '${var.app_name}'"
      critical = { threshold = 2, threshold_duration = 600 }
    }

    "${var.app_name} - No traffic" = {
      query                        = "SELECT count(*) FROM Transaction WHERE appName = '${var.app_name}'"
      fill_option                  = "static"
      fill_value                   = 0
      expiration_duration          = 600
      open_violation_on_expiration = true
      critical                     = { threshold = 1, operator = "below" }
    }
  }

  email_recipients = var.alert_emails
  webhooks         = var.alert_webhook_url == null ? {} : { webhook = { url = var.alert_webhook_url } }
}
