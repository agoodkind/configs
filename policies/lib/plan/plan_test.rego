# This file verifies generic OpenTofu plan change and dependency-graph helpers with provider-agnostic fixtures.
package lib.plan_test

import rego.v1

import data.lib.plan

test_normalize_address_strips_instance_keys if {
	plan.normalize_address(`module.compute["node-1"].example_vm.node`) == "module.compute.example_vm.node"
	plan.normalize_address("example_port.nic[0]") == "example_port.nic"
}

test_safe_in_place_update_checks_listed_and_unknown_attributes if {
	safe_map := {"example_vm": ["tags"]}
	tags_only := {
		"type": "example_vm",
		"mode": "managed",
		"change": {
			"actions": ["update"],
			"before": {"memory": 4096, "tags": ["a"]},
			"after": {"memory": 4096, "tags": ["a", "b"]},
			"after_unknown": {},
		},
	}

	plan.safe_in_place_update(tags_only, safe_map)

	unknown_field := {
		"type": "example_vm",
		"mode": "managed",
		"change": {
			"actions": ["update"],
			"before": {"tags": ["a"]},
			"after": {"tags": ["a", "b"]},
			"after_unknown": {"disk": true},
		},
	}

	not plan.safe_in_place_update(unknown_field, safe_map)
}

test_contract_resolution_excludes_depends_on_and_non_critical_module_helpers if {
	sample_plan := {"configuration": {"root_module": {
		"outputs": {"maintenance_critical_resources": {
			"expression": {"constant_value": {"maintenance_class": "host_or_vm"}},
			"depends_on": ["module.service", "example_resource.primary"],
		}},
		"resources": [
			{"address": "example_resource.primary", "depends_on": ["example_helper.prereq"]},
			{"address": "example_helper.prereq"},
			{"address": "example_helper.unrelated"},
		],
		"module_calls": {"service": {
			"depends_on": ["example_helper.prereq"],
			"module": {
				"outputs": {"maintenance_critical_resources": {
					"expression": {"constant_value": true},
					"depends_on": ["example_vm.instance"],
				}},
				"resources": [
					{"address": "example_vm.instance"},
					{"address": "example_helper.asset"},
				],
			},
		}},
	}}}

	resources := plan.contract_resources("maintenance_critical_resources") with input as sample_plan

	"example_resource.primary" in resources
	"module.service.example_vm.instance" in resources
	not "module.service.example_helper.asset" in resources
	not "example_helper.prereq" in resources
	not "example_helper.unrelated" in resources
	missing := plan.missing_module_contracts("maintenance_critical_resources") with input as sample_plan
	count(missing) == 0
}

test_missing_child_module_contract_is_reported if {
	sample_plan := {"configuration": {"root_module": {
		"outputs": {"maintenance_critical_resources": {
			"expression": {"constant_value": {"maintenance_class": "host_or_vm"}},
			"depends_on": ["module.service"],
		}},
		"module_calls": {"service": {
			"module": {"resources": [{"address": "example_vm.instance"}]},
		}},
	}}}

	missing := plan.missing_module_contracts("maintenance_critical_resources") with input as sample_plan
	missing == {"module.service"}
}
