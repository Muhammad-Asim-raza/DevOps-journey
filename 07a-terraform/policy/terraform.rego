package main

import rego.v1

# helper: all resource changes that create or update
changed contains rc if {
some rc in input.resource_changes
some action in rc.change.actions
action in {"create", "update"}
}

# RULE 1: required tags must exist on taggable resources
required_tags := {"Project", "Environment", "ManagedBy"}

deny contains msg if {
some rc in changed
rc.change.after.tags_all
missing := required_tags - {key | some key, _ in rc.change.after.tags_all}
count(missing) > 0
msg := sprintf("%s is missing required tags: %v", [rc.address, missing])
}

# RULE 2: no security group ingress open to the world on admin ports
admin_ports := {22, 3389}

deny contains msg if {
some rc in changed
rc.type == "aws_security_group"
some rule in rc.change.after.ingress
"0.0.0.0/0" in rule.cidr_blocks
some port in admin_ports
rule.from_port <= port
rule.to_port >= port
msg := sprintf("%s opens port %d to 0.0.0.0/0", [rc.address, port])
}

# RULE 3: protected resource types must never be deleted
protected_types := {"aws_db_instance", "aws_kms_key", "aws_s3_bucket"}

deny contains msg if {
some rc in input.resource_changes
rc.type in protected_types
"delete" in rc.change.actions
msg := sprintf("%s would be DELETED; protected types need a manual change process", [rc.address])
}

# WARNING (does not fail): large number of changes at once
warn contains msg if {
count(changed) > 20
msg := sprintf("Plan changes %d resources; consider splitting the PR", [count(changed)])
}
