# Organization compliance rules, evaluated with: conftest test --parser hcl2
package main

import rego.v1

# conftest's hcl2 parser (tmccombs/hcl2json) emits a block as an object, and
# only as an array when the same block appears more than once. Normalize both.
as_array(x) := x if is_array(x)

as_array(x) := [x] if not is_array(x)

variables contains {"name": name, "block": v} if {
	some name, raw in input.variable
	some v in as_array(raw)
}

outputs contains {"name": name, "block": o} if {
	some name, raw in input.output
	some o in as_array(raw)
}

terraform_blocks contains t if {
	some t in as_array(input.terraform)
}

required_providers contains {"name": name, "block": p} if {
	some t in terraform_blocks
	some rp in as_array(t.required_providers)
	some name, p in rp
}

backend_names contains name if {
	some t in terraform_blocks
	some b in as_array(t.backend)
	some name, _ in b
}

secret_like_variable(name) if regex.match(`(?i)(api_key|token|secret|password)$`, name)

secret_like_output(name) if regex.match(`(?i)(key|keys|token|secret|password)$`, name)

# --- Variables ---------------------------------------------------------------

deny contains msg if {
	some e in variables
	name := e.name
	v := e.block
	not v.description
	msg := sprintf("variable %q must have a description", [name])
}

deny contains msg if {
	some e in variables
	name := e.name
	v := e.block
	not v.type
	msg := sprintf("variable %q must declare a type", [name])
}

deny contains msg if {
	some e in variables
	name := e.name
	v := e.block
	secret_like_variable(name)
	object.get(v, "sensitive", false) != true
	msg := sprintf("variable %q looks like a secret and must be marked sensitive = true", [name])
}

# --- Outputs -----------------------------------------------------------------

deny contains msg if {
	some e in outputs
	name := e.name
	o := e.block
	not o.description
	msg := sprintf("output %q must have a description", [name])
}

deny contains msg if {
	some e in outputs
	name := e.name
	o := e.block
	secret_like_output(name)
	object.get(o, "sensitive", false) != true
	msg := sprintf("output %q exposes a key/secret and must be marked sensitive = true", [name])
}

# --- Terraform / provider pinning --------------------------------------------

deny contains msg if {
	some t in terraform_blocks
	not t.backend
	not t.required_version
	msg := "terraform block must set required_version"
}

deny contains msg if {
	some e in required_providers
	name := e.name
	p := e.block
	not p.version
	msg := sprintf("provider %q must have a version constraint", [name])
}

deny contains msg if {
	some e in required_providers
	name := e.name
	p := e.block
	not p.source
	msg := sprintf("provider %q must declare a source", [name])
}

deny contains msg if {
	some name in backend_names
	name != "s3"
	msg := sprintf("backend %q is not allowed; use the S3 backend with DynamoDB locking", [name])
}
