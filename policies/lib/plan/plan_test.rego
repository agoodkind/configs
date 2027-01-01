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

test_graph_walks_modules_and_depends_on if {
	sample_plan := {"configuration": {"root_module": {
		"outputs": {"maintenance_critical_resources": {
			"expression": {"constant_value": {"maintenance_class": "host_or_vm"}},
			"depends_on": ["module.compute"],
		}},
		"resources": [
			{"address": "example_file.network"},
			{"address": "example_file.unrelated"},
		],
		"module_calls": {"compute": {
			"depends_on": ["example_file.network"],
			"module": {"resources": [{"address": "example_vm.node"}]},
		}},
	}}}

	roots := plan.output_root_nodes("maintenance_critical_resources") with input as sample_plan
	reachable := plan.reachable_from(roots) with input as sample_plan

	"module.compute" in reachable
	"module.compute.example_vm.node" in reachable
	"example_file.network" in reachable
	not "example_file.unrelated" in reachable
}
