# Non-secret settings only. Credentials come from CI environment variables:
#   TF_VAR_newrelic_api_key, TF_VAR_newrelic_account_id
environment = "staging"
project     = "payments"
owner       = "platform-team"

newrelic_region = "US"

app_name          = "payments-api"
alert_emails      = ["oncall-staging@example.com"]
alert_webhook_url = null
