package main

import rego.v1

test_open_ssh_denied if {
result := deny with input as {"resource_changes": [{
"address": "aws_security_group.x",
"type": "aws_security_group",
"change": {
"actions": ["create"],
"after": {
"tags_all": {"Project": "p", "Environment": "e", "ManagedBy": "t"},
"ingress": [{"from_port": 22, "to_port": 22, "cidr_blocks": ["0.0.0.0/0"]}],
},
},
}]}
count(result) == 1
}

test_delete_protected_denied if {
result := deny with input as {"resource_changes": [{
"address": "aws_s3_bucket.x",
"type": "aws_s3_bucket",
"change": {"actions": ["delete"], "after": null},
}]}
count(result) == 1
}
