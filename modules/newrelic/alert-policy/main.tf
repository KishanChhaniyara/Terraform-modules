resource "newrelic_alert_policy" "this" {
  account_id          = var.account_id
  name                = var.policy_name
  incident_preference = var.incident_preference
}

resource "newrelic_nrql_alert_condition" "this" {
  for_each = var.nrql_conditions

  account_id  = var.account_id
  policy_id   = newrelic_alert_policy.this.id
  type        = "static"
  name        = each.key
  description = each.value.description
  enabled     = each.value.enabled
  runbook_url = each.value.runbook_url

  violation_time_limit_seconds   = each.value.violation_time_limit_seconds
  aggregation_window             = each.value.aggregation_window
  aggregation_method             = each.value.aggregation_method
  aggregation_delay              = each.value.aggregation_method == "event_timer" ? null : each.value.aggregation_delay
  aggregation_timer              = each.value.aggregation_method == "event_timer" ? each.value.aggregation_window : null
  fill_option                    = each.value.fill_option
  fill_value                     = each.value.fill_option == "static" ? each.value.fill_value : null
  expiration_duration            = each.value.expiration_duration
  open_violation_on_expiration   = each.value.open_violation_on_expiration
  close_violations_on_expiration = each.value.close_violations_on_expiration

  nrql {
    query = each.value.query
  }

  critical {
    operator              = each.value.critical.operator
    threshold             = each.value.critical.threshold
    threshold_duration    = each.value.critical.threshold_duration
    threshold_occurrences = each.value.critical.threshold_occurrences
  }

  dynamic "warning" {
    for_each = each.value.warning == null ? [] : [each.value.warning]
    content {
      operator              = warning.value.operator
      threshold             = warning.value.threshold
      threshold_duration    = warning.value.threshold_duration
      threshold_occurrences = warning.value.threshold_occurrences
    }
  }
}

# ---------------------------------------------------------------------------
# Email
# ---------------------------------------------------------------------------

resource "newrelic_notification_destination" "email" {
  count = length(var.email_recipients) > 0 ? 1 : 0

  account_id = var.account_id
  name       = "${var.policy_name}-email"
  type       = "EMAIL"

  property {
    key   = "email"
    value = join(",", var.email_recipients)
  }
}

resource "newrelic_notification_channel" "email" {
  count = length(var.email_recipients) > 0 ? 1 : 0

  account_id     = var.account_id
  name           = "${var.policy_name}-email"
  type           = "EMAIL"
  destination_id = newrelic_notification_destination.email[0].id
  product        = "IINT"

  property {
    key   = "subject"
    value = "[{{ priority }}] {{ issueTitle }}"
  }
}

# ---------------------------------------------------------------------------
# Webhooks
# ---------------------------------------------------------------------------

locals {
  default_webhook_payload = <<-EOT
    {
      "id": {{ json issueId }},
      "issueUrl": {{ json issuePageUrl }},
      "title": {{ json annotations.title.[0] }},
      "priority": {{ json priority }},
      "state": {{ json state }},
      "trigger": {{ json triggerEvent }},
      "policyName": {{ json accumulations.policyName.[0] }},
      "conditionName": {{ json accumulations.conditionName.[0] }}
    }
  EOT
}

resource "newrelic_notification_destination" "webhook" {
  for_each = var.webhooks

  account_id = var.account_id
  name       = "${var.policy_name}-${each.key}"
  type       = "WEBHOOK"

  property {
    key   = "url"
    value = each.value.url
  }
}

resource "newrelic_notification_channel" "webhook" {
  for_each = var.webhooks

  account_id     = var.account_id
  name           = "${var.policy_name}-${each.key}"
  type           = "WEBHOOK"
  destination_id = newrelic_notification_destination.webhook[each.key].id
  product        = "IINT"

  property {
    key   = "payload"
    value = coalesce(each.value.payload, local.default_webhook_payload)
    label = "Payload Template"
  }
}

# ---------------------------------------------------------------------------
# Workflow: routes this policy's issues to every channel above
# ---------------------------------------------------------------------------

locals {
  channel_ids = concat(
    newrelic_notification_channel.email[*].id,
    [for c in newrelic_notification_channel.webhook : c.id],
  )
  create_workflow = length(var.email_recipients) > 0 || length(var.webhooks) > 0
}

resource "newrelic_workflow" "this" {
  count = local.create_workflow ? 1 : 0

  account_id            = var.account_id
  name                  = "${var.policy_name}-workflow"
  enabled               = var.workflow_enabled
  muting_rules_handling = var.muting_rules_handling

  issues_filter {
    name = "${var.policy_name}-filter"
    type = "FILTER"

    predicate {
      attribute = "labels.policyIds"
      operator  = "EXACTLY_MATCHES"
      values    = [newrelic_alert_policy.this.id]
    }
  }

  dynamic "destination" {
    for_each = local.channel_ids
    content {
      channel_id            = destination.value
      notification_triggers = var.notification_triggers
    }
  }
}

# ---------------------------------------------------------------------------
# Tags: alert policies are not taggable entities, so tags go on the conditions
# ---------------------------------------------------------------------------

resource "newrelic_entity_tags" "condition" {
  for_each = { for k, c in newrelic_nrql_alert_condition.this : k => c.entity_guid if length(var.tags) > 0 }

  guid = each.value

  dynamic "tag" {
    for_each = var.tags
    content {
      key    = tag.key
      values = [tag.value]
    }
  }
}
