# New Relic modules

- Provider `newrelic/newrelic` `~> 3.0`, Terraform `>= 1.3` (modules use `optional()` object attributes). Do not change these to match other provider folders.
- Modules declare `required_providers` only. No `provider` or `backend` blocks (CI enforces this); those live in `environments/<env>/`.
- Environments take the New Relic API key and parent account ID as **ephemeral** input variables (Terraform >= 1.10 in `environments/` only), injected by CI as `TF_VAR_newrelic_api_key` / `TF_VAR_newrelic_account_id`. Don't read them through data sources, which would store them in state.

## How the pieces connect
- `account/` creates a sub-account (`newrelic_account_management`) or targets `existing_account_id` when `create_account = false`, and issues ingest LICENSE/BROWSER and USER keys. Its `account_id` output feeds `alert-policy`.
- `alert-policy/` creates the policy, one static `newrelic_nrql_alert_condition` per `nrql_conditions` key, email/webhook destinations and channels, and a `newrelic_workflow` filtered on `labels.policyIds`. The workflow exists only when at least one email or webhook is set.
- With `aggregation_method = "event_timer"`, `aggregation_window` is reused as `aggregation_timer`; `aggregation_delay` is dropped.
- Policies and accounts can't be tagged. The required tags go on condition entities via `newrelic_entity_tags`.
- Accounts can't be deleted through the API, so `terraform destroy` won't remove them.
- Slack destinations need OAuth in the UI and are not managed here.
