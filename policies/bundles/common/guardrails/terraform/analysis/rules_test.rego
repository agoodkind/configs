# This file verifies generic global guardrail rules with provider-agnostic plan fixtures.
package terraform.analysis_test

import rego.v1

import data.terraform.analysis

valid_plan := {
	"format_version": "1.2",
	"errored": false,
	"configuration": {"root_module": {"resources": []}},
	"resource_changes": [],
}

test_valid_plan_passes if {
	violations := analysis.deny with input as valid_plan
	count(violations) == 0
}

test_missing_format_version_denies if {
	bad_plan := object.remove(valid_plan, ["format_version"])
	violations := analysis.deny with input as bad_plan
	some v in violations
	v.rule_id == "common_invalid_plan_format"
}

test_errored_plan_denies if {
	bad_plan := object.union(valid_plan, {"errored": true})
	violations := analysis.deny with input as bad_plan
	some v in violations
	v.rule_id == "common_errored_plan"
}

test_missing_root_module_denies if {
	bad_plan := object.remove(valid_plan, ["configuration"])
	violations := analysis.deny with input as bad_plan
	some v in violations
	v.rule_id == "common_missing_configuration"
}

test_deleting_configured_protected_resource_denies if {
	destructive_plan := object.union(valid_plan, {"resource_changes": [{
		"address": "example_bucket.state",
		"mode": "managed",
		"type": "example_bucket",
		"change": {
			"actions": ["delete"],
			"before": {"name": "primary-state"},
			"after": null,
		},
	}]})
	terrakube_data := {"inputs": {"protected_deletes": [{
		"type": "example_bucket",
		"attribute": "name",
		"values": ["primary-state"],
		"reason": "Stores state files.",
	}]}}

	violations := analysis.deny with input as destructive_plan
		with data.terrakube as terrakube_data
	count(violations) == 1
	some v in violations
	v.rule_id == "common_protected_delete"
	v.resource == "example_bucket.state"
}

test_deleting_unprotected_resource_passes if {
	ordinary_plan := object.union(valid_plan, {"resource_changes": [{
		"address": "example_bucket.cache",
		"mode": "managed",
		"type": "example_bucket",
		"change": {
			"actions": ["delete"],
			"before": {"name": "build-cache"},
			"after": null,
		},
	}]})
	terrakube_data := {"inputs": {"protected_deletes": [{
		"type": "example_bucket",
		"attribute": "name",
		"values": ["primary-state"],
		"reason": "Stores state files.",
	}]}}

	violations := analysis.deny with input as ordinary_plan
		with data.terrakube as terrakube_data
	count(violations) == 0
}
