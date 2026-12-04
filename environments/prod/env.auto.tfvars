# Non-secret settings only. Credentials come from CI environment variables:
#   TF_VAR_newrelic_api_key, TF_VAR_newrelic_account_id
environment = "prod"
project     = "payments"
owner       = "platform-team"

newrelic_region = "US"

app_name          = "payments-api"
alert_emails      = ["oncall-prod@example.com"]
alert_webhook_url = null
