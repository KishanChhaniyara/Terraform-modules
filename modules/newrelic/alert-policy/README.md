# terraform-newrelic-alert-policy

Creates a New Relic alert policy with NRQL conditions and wires notifications (email / webhook)
through a workflow filtered on the policy.

## Resources
- `newrelic_alert_policy`
- `newrelic_nrql_alert_condition` (static, one per map entry)
- `newrelic_notification_destination` + `newrelic_notification_channel` (email, webhooks)
- `newrelic_workflow` (created only when at least one notification target is set)
- `newrelic_entity_tags` (one per condition, when `tags` is set; policies themselves are not taggable)

## Requirements
- Terraform >= 1.3, provider `newrelic/newrelic` ~> 3.0

## Usage
```hcl
module "nr_account" {
  source = "../../modules/newrelic/account"
  name   = "payments-prod"
}

module "payments_alerts" {
  source = "../../modules/newrelic/alert-policy"

  account_id          = module.nr_account.account_id
  policy_name         = "payments-api"
  incident_preference = "PER_CONDITION"

  nrql_conditions = {
    "High error rate" = {
      query       = "SELECT percentage(count(*), WHERE error IS true) FROM Transaction WHERE appName = 'payments-api'"
      runbook_url = "https://wiki.example.com/runbooks/payments-errors"
      critical    = { threshold = 5 }
      warning     = { threshold = 2 }
    }

    "High p95 latency" = {
      query    = "SELECT percentile(duration, 95) FROM Transaction WHERE appName = 'payments-api'"
      critical = { threshold = 2, threshold_duration = 600 }
    }

    "No traffic" = {
      query                        = "SELECT count(*) FROM Transaction WHERE appName = 'payments-api'"
      fill_option                  = "static"
      fill_value                   = 0
      expiration_duration          = 600
      open_violation_on_expiration = true
      critical                     = { threshold = 1, operator = "below" }
    }
  }

  email_recipients = ["oncall@example.com"]

  webhooks = {
    pagerduty-bridge = { url = "https://hooks.example.com/newrelic" }
  }

  tags = {
    Environment = "prod"
    ManagedBy   = "Terraform"
    Owner       = "platform-team"
    Project     = "payments"
  }
}
```

## Inputs
| Name | Type | Default | Description |
|---|---|---|---|
| account_id | number | `null` | Account ID (falls back to provider) |
| policy_name | string | – | Policy name |
| incident_preference | string | `PER_CONDITION` | `PER_POLICY` / `PER_CONDITION` / `PER_CONDITION_AND_TARGET` |
| nrql_conditions | map(object) | `{}` | NRQL conditions keyed by name (see `variables.tf`) |
| email_recipients | list(string) | `[]` | Email addresses |
| webhooks | map(object) | `{}` | `{ name = { url, payload? } }` |
| workflow_enabled | bool | `true` | Enable workflow |
| notification_triggers | list(string) | `ACTIVATED, ACKNOWLEDGED, CLOSED` | Events that notify |
| muting_rules_handling | string | `NOTIFY_ALL_ISSUES` | Muting behaviour |
| tags | map(string) | `{}` | Tags applied to each condition entity via `newrelic_entity_tags` |

### nrql_conditions defaults
`enabled = true`, `aggregation_method = "event_flow"`, `aggregation_window = 60`, `aggregation_delay = 120`,
`fill_option = "none"`, `violation_time_limit_seconds = 86400`, thresholds: `operator = "above"`,
`threshold_duration = 300`, `threshold_occurrences = "all"`.
With `aggregation_method = "event_timer"`, `aggregation_window` is also used as `aggregation_timer`.

## Outputs
`policy_id`, `policy_name`, `condition_ids`, `channel_ids`, `workflow_id`

## Notes
Slack destinations need an OAuth handshake in the New Relic UI, so they are not created here;
create the destination manually and add a channel referencing its ID if needed.
