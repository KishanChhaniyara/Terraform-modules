# Policy unit tests: conftest verify --policy policies
# Inputs mirror conftest's hcl2 parser output (single block = object, repeated block = array).
package main

import rego.v1

good_variable := {"type": "${string}", "description": "A value."}

# --- Variables ---------------------------------------------------------------

test_variable_with_description_and_type_passes if {
	count(deny) == 0 with input as {"variable": {"name": good_variable}}
}

test_variable_missing_description_denied if {
	"variable \"name\" must have a description" in deny with input as {"variable": {"name": {"type": "${string}"}}}
}

test_variable_missing_type_denied if {
	"variable \"name\" must declare a type" in deny with input as {"variable": {"name": {"description": "A value."}}}
}

test_secret_variable_not_sensitive_denied if {
	msg := "variable \"newrelic_api_key\" looks like a secret and must be marked sensitive = true"
	msg in deny with input as {"variable": {"newrelic_api_key": good_variable}}
}

test_secret_variable_sensitive_passes if {
	v := object.union(good_variable, {"sensitive": true, "ephemeral": true})
	count(deny) == 0 with input as {"variable": {"newrelic_api_key": v}}
}

test_repeated_block_array_shape_checked if {
	"variable \"name\" must declare a type" in deny with input as {"variable": {"name": [good_variable, {"description": "x"}]}}
}

# --- Outputs -----------------------------------------------------------------

test_output_with_description_passes if {
	count(deny) == 0 with input as {"output": {"account_id": {"description": "ID.", "value": "${local.account_id}"}}}
}

test_output_missing_description_denied if {
	"output \"account_id\" must have a description" in deny with input as {"output": {"account_id": {"value": "${local.account_id}"}}}
}

test_key_output_not_sensitive_denied if {
	msg := "output \"license_key\" exposes a key/secret and must be marked sensitive = true"
	msg in deny with input as {"output": {"license_key": {"description": "Key.", "value": "${x}"}}}
}

# --- Terraform block ---------------------------------------------------------

good_terraform := {
	"required_version": ">= 1.10",
	"required_providers": {"newrelic": {"source": "newrelic/newrelic", "version": "~> 3.0"}},
}

test_terraform_block_passes if {
	count(deny) == 0 with input as {"terraform": good_terraform}
}

test_missing_required_version_denied if {
	"terraform block must set required_version" in deny with input as {"terraform": {"required_providers": good_terraform.required_providers}}
}

test_provider_missing_version_denied if {
	t := {"required_version": ">= 1.3", "required_providers": {"newrelic": {"source": "newrelic/newrelic"}}}
	"provider \"newrelic\" must have a version constraint" in deny with input as {"terraform": t}
}

test_s3_backend_only_block_passes if {
	count(deny) == 0 with input as {"terraform": {"backend": {"s3": {"key": "newrelic/dev/terraform.tfstate", "encrypt": true}}}}
}

test_local_backend_denied if {
	"backend \"local\" is not allowed; use the S3 backend with DynamoDB locking" in deny with input as {"terraform": {"backend": {"local": {}}}}
}
