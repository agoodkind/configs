# This file verifies generic additive-only policy rules with provider-agnostic plan fixtures.
package terraform.analysis_test

import rego.v1

import data.terraform.analysis

test_pure_additive_create_passes if {
	plan := {
		"format_version": "1.2",
		"resource_changes": [{
			"address": `example_policy.workspace["app-1"]`,
			"mode": "managed",
			"type": "example_policy",
			"change": {
				"actions": ["create"],
				"before": null,
				"after": {"name": "app-1"},
			},
		}],
	}

	violations := analysis.soft_mandatory with input as plan
	count(violations) == 0
}

test_safe_updates_parameter_allows_listed_field if {
	plan := {
		"format_version": "1.2",
		"resource_changes": [{
			"address": `example_workspace.item["app-1"]`,
			"mode": "managed",
			"type": "example_workspace",
			"change": {
				"actions": ["update"],
				"before": {"name": "app-1", "description": "Old"},
				"after": {"name": "app-1", "description": "New"},
				"after_unknown": {},
			},
		}],
	}
	terrakube_data := {"inputs": {"safe_updates": {"example_workspace": ["description"]}}}

	violations := analysis.soft_mandatory with input as plan
		with data.terrakube as terrakube_data
	count(violations) == 0
}

test_existing_resource_update_and_delete_pause if {
	plan := {
		"format_version": "1.2",
		"resource_changes": [
			{
				"address": `example_policy.workspace["app-1"]`,
				"mode": "managed",
				"type": "example_policy",
				"change": {
					"actions": ["update"],
					"before": {"rules": "old"},
					"after": {"rules": "new"},
					"after_unknown": {},
				},
			},
			{
				"address": `example_workspace.item["app-2"]`,
				"mode": "managed",
				"type": "example_workspace",
				"change": {
					"actions": ["delete"],
					"before": {"name": "app-2"},
					"after": null,
				},
			},
		],
	}
	terrakube_data := {"inputs": {"guidance": "Runbook: https://example.com/maintenance#creds"}}

	violations := analysis.soft_mandatory with input as plan
		with data.terrakube as terrakube_data
	count(violations) == 2
	every v in violations {
		v.rule_id == "additive_credentials_existing_change"
		contains(v.message, "https://example.com/maintenance#creds")
	}
}
