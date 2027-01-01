# This file verifies generic critical dependency-graph rules with provider-agnostic plan fixtures.
package terraform.analysis_test

import rego.v1

import data.terraform.analysis

host_base_plan := {
	"format_version": "1.2",
	"errored": false,
	"configuration": {"root_module": {
		"outputs": {"maintenance_critical_resources": {
			"expression": {"constant_value": {
				"maintenance_class": "host_or_vm",
				"instance_prefixes": [],
			}},
			"depends_on": [
				"example_interface.management",
				"example_port.trunk",
			],
		}},
		"resources": [
			{
				"address": "example_interface.management",
				"depends_on": ["module.network_access"],
			},
			{
				"address": "example_port.trunk",
				"depends_on": ["example_sysctl.kernel"],
			},
			{"address": "example_sysctl.kernel"},
		],
		"module_calls": {
			"network_access": {"module": {"resources": [{"address": "example_file.acl"}]}},
			"telemetry": {"module": {"resources": [{"address": "example_file.metrics"}]}},
		},
	}},
	"output_changes": {"maintenance_critical_resources": {"actions": ["no-op"]}},
	"resource_changes": [],
}

test_non_critical_telemetry_change_passes if {
	plan := object.union(host_base_plan, {"resource_changes": [{
		"address": "module.telemetry.example_file.metrics",
		"mode": "managed",
		"type": "example_file",
		"change": {
			"actions": ["update"],
			"before": {"content": "old"},
			"after": {"content": "new"},
			"after_unknown": {},
		},
	}]})

	violations := analysis.soft_mandatory with input as plan
	count(violations) == 0
}

test_transitive_critical_dependency_pauses_with_guidance if {
	plan := object.union(host_base_plan, {"resource_changes": [{
		"address": `example_sysctl.kernel["forwarding"]`,
		"mode": "managed",
		"type": "example_sysctl",
		"change": {
			"actions": ["update"],
			"before": {"value": "1"},
			"after": {"value": "0"},
			"after_unknown": {},
		},
	}]})
	terrakube_data := {"inputs": {"maintenance_guidance": {
		"host_or_vm": "Drain jobs and verify console access. Runbook: https://example.com/maintenance#host",
	}}}

	violations := analysis.soft_mandatory with input as plan
		with data.terrakube as terrakube_data
	count(violations) == 1
	some v in violations
	v.rule_id == "critical_graph_resource_change"
	v.resource == `example_sysctl.kernel["forwarding"]`
	contains(v.message, "example_port.trunk")
	contains(v.message, "https://example.com/maintenance#host")
}

test_safe_updates_parameter_allows_listed_attributes_only if {
	vm_plan_base := {
		"format_version": "1.2",
		"configuration": {"root_module": {
			"outputs": {"maintenance_critical_resources": {
				"expression": {"constant_value": {"maintenance_class": "host_or_vm"}},
				"depends_on": ["module.compute"],
			}},
			"module_calls": {"compute": {
				"module": {"resources": [{"address": "example_vm.node"}]},
			}},
		}},
		"output_changes": {"maintenance_critical_resources": {"actions": ["no-op"]}},
	}
	terrakube_data := {"inputs": {"safe_updates": {"example_vm": ["tags"]}}}

	tags_plan := object.union(vm_plan_base, {"resource_changes": [{
		"address": `module.compute["node-1"].example_vm.node`,
		"mode": "managed",
		"type": "example_vm",
		"change": {
			"actions": ["update"],
			"before": {"memory": 8192, "tags": ["vm"]},
			"after": {"memory": 8192, "tags": ["vm", "control"]},
			"after_unknown": {},
		},
	}]})

	tag_violations := analysis.soft_mandatory with input as tags_plan
		with data.terrakube as terrakube_data
	count(tag_violations) == 0

	memory_plan := object.union(vm_plan_base, {"resource_changes": [{
		"address": `module.compute["node-1"].example_vm.node`,
		"mode": "managed",
		"type": "example_vm",
		"change": {
			"actions": ["update"],
			"before": {"memory": 8192, "tags": ["vm"]},
			"after": {"memory": 12288, "tags": ["vm"]},
			"after_unknown": {},
		},
	}]})

	mem_violations := analysis.soft_mandatory with input as memory_plan
		with data.terrakube as terrakube_data
	count(mem_violations) == 1
	some v in mem_violations
	v.rule_id == "critical_graph_resource_change"
}

test_instance_prefixes_scope_shared_for_each_resources if {
	access_plan_base := {
		"format_version": "1.2",
		"configuration": {"root_module": {
			"outputs": {"maintenance_critical_resources": {
				"expression": {"constant_value": {
					"maintenance_class": "control_credentials",
					"instance_prefixes": [
						`module.access.example_acl.grant["admin/`,
					],
				}},
				"depends_on": [],
			}},
		}},
		"output_changes": {"maintenance_critical_resources": {"actions": ["no-op"]}},
	}

	workload_plan := object.union(access_plan_base, {"resource_changes": [{
		"address": `module.access.example_acl.grant["tenant/app-1"]`,
		"mode": "managed",
		"type": "example_acl",
		"change": {
			"actions": ["create"],
			"before": null,
			"after": {"path": "/apps/1"},
		},
	}]})

	workload_violations := analysis.soft_mandatory with input as workload_plan
	count(workload_violations) == 0

	admin_plan := object.union(access_plan_base, {"resource_changes": [{
		"address": `module.access.example_acl.grant["admin/root"]`,
		"mode": "managed",
		"type": "example_acl",
		"change": {
			"actions": ["delete"],
			"before": {"path": "/"},
			"after": null,
		},
	}]})

	admin_violations := analysis.soft_mandatory with input as admin_plan
	count(admin_violations) == 1
	some v in admin_violations
	v.rule_id == "critical_graph_resource_change"
}

test_missing_declaration_fails_closed if {
	plan := {
		"format_version": "1.2",
		"configuration": {"root_module": {"outputs": {}, "resources": []}},
		"resource_changes": [],
	}

	violations := analysis.soft_mandatory with input as plan
	count(violations) == 1
	some v in violations
	v.rule_id == "critical_graph_missing_declaration"
}

test_tampered_declaration_pauses if {
	plan := object.union(host_base_plan, {
		"output_changes": {"maintenance_critical_resources": {"actions": ["update"]}},
	})

	violations := analysis.soft_mandatory with input as plan
	count(violations) == 1
	some v in violations
	v.rule_id == "critical_graph_declaration_changed"
}
