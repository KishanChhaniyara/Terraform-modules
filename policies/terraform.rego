# Organization compliance rules, evaluated with: conftest test --parser hcl2
package main

import rego.v1

secret_like_variable(name) if regex.match(`(?i)(api_key|token|secret|password)$`, name)

secret_like_output(name) if regex.match(`(?i)(key|keys|token|secret|password)$`, name)

# --- Variables ---------------------------------------------------------------

deny contains msg if {
	some name
	v := input.variable[name][_]
	not v.description
	msg := sprintf("variable %q must have a description", [name])
}

deny contains msg if {
	some name
	v := input.variable[name][_]
	not v.type
	msg := sprintf("variable %q must declare a type", [name])
}

deny contains msg if {
	some name
	v := input.variable[name][_]
	secret_like_variable(name)
	object.get(v, "sensitive", false) != true
	msg := sprintf("variable %q looks like a secret and must be marked sensitive = true", [name])
}

# --- Outputs -----------------------------------------------------------------

deny contains msg if {
	some name
	o := input.output[name][_]
	not o.description
	msg := sprintf("output %q must have a description", [name])
}

deny contains msg if {
	some name
	o := input.output[name][_]
	secret_like_output(name)
	object.get(o, "sensitive", false) != true
	msg := sprintf("output %q exposes a key/secret and must be marked sensitive = true", [name])
}

# --- Terraform / provider pinning --------------------------------------------

deny contains msg if {
	some t in input.terraform
	not t.backend
	not t.required_version
	msg := "terraform block must set required_version"
}

# hcl2json may render labeled nested blocks as an object or an array of objects
backend_names contains name if {
	some t in input.terraform
	is_object(t.backend)
	some name, _ in t.backend
}

backend_names contains name if {
	some t in input.terraform
	is_array(t.backend)
	some b in t.backend
	some name, _ in b
}

deny contains msg if {
	some name in backend_names
	name != "s3"
	msg := sprintf("backend %q is not allowed; use the S3 backend with DynamoDB locking", [name])
}

deny contains msg if {
	some t in input.terraform
	some rp in t.required_providers
	some name, p in rp
	not p.version
	msg := sprintf("provider %q must have a version constraint", [name])
}

deny contains msg if {
	some t in input.terraform
	some rp in t.required_providers
	some name, p in rp
	not p.source
	msg := sprintf("provider %q must declare a source", [name])
}
