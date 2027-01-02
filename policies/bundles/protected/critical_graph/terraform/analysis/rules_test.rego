# This file verifies generic critical-resource contract rules with provider-agnostic plan fixtures.
package terraform.analysis_test

import rego.v1

import data.terraform.analysis

base_plan := {
	"format_version": "1.2",
	"errored": false,
	"configuration": {"root_module": {
		"outputs": {"maintenance_critical_resources": {
			"expression": {"constant_value": {
				"maintenance_class": "host_or_vm",
				"instance_prefixes": [],
			}},
			"depends_on": [
				"example_node.primary",
				"example_link.primary",
			],
		}},
		"resources": [
			{
				"address": "example_node.primary",
				"depends_on": ["module.setup"],
			},
			{
				"address": "example_link.primary",
				"depends_on": ["example_setting.prereq"],
			},
			{"address": "example_setting.prereq"},
		],
		"module_calls": {
			"setup": {
				"depends_on": ["module.prep"],
				"module": {"resources": [{"address": "example_helper.step_a"}]},
			},
			"prep": {"module": {"resources": [{"address": "example_helper.step_b"}]}},
			"metrics": {"module": {"resources": [{"address": "example_helper.report"}]}},
		},
	}},
	"output_changes": {"maintenance_critical_resources": {"actions": ["no-op"]}},
	"resource_changes": [],
}

test_non_critical_module_change_passes if {
	plan := object.union(base_plan, {"resource_changes": [{
		"address": "module.metrics.example_helper.report",
		"mode": "managed",
		"type": "example_helper",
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

test_upstream_depends_on_prerequisite_passes_when_critical_root_is_unchanged if {
	plan := object.union(base_plan, {"resource_changes": [{
		"address": "module.prep.example_helper.step_b",
		"mode": "managed",
		"type": "example_helper",
		"change": {
			"actions": ["update"],
			"before": {"revision": "v1"},
			"after": {"revision": "v2"},
			"after_unknown": {},
		},
	}]})

	violations := analysis.soft_mandatory with input as plan
	count(violations) == 0
}

test_direct_critical_root_change_pauses_with_guidance if {
	plan := object.union(base_plan, {"resource_changes": [{
		"address": `example_link.primary["item-1"]`,
		"mode": "managed",
		"type": "example_link",
		"change": {
			"actions": ["update"],
			"before": {"size": 100},
			"after": {"size": 200},
			"after_unknown": {},
		},
	}]})
	terrakube_data := {"inputs": {"maintenance_guidance": {
		"host_or_vm": "Complete host maintenance checklist. Runbook: https://example.com/maintenance#host",
	}}}

	violations := analysis.soft_mandatory with input as plan
		with data.terrakube as terrakube_data
	count(violations) == 1
	some v in violations
	v.rule_id == "critical_graph_resource_change"
	v.resource == `example_link.primary["item-1"]`
	contains(v.message, "example_link.primary")
	contains(v.message, "https://example.com/maintenance#host")
}

module_contract_base := {
	"format_version": "1.2",
	"configuration": {"root_module": {
		"outputs": {"maintenance_critical_resources": {
			"expression": {"constant_value": {"maintenance_class": "host_or_vm"}},
			"depends_on": ["module.service"],
		}},
		"module_calls": {"service": {"module": {
			"outputs": {"maintenance_critical_resources": {
				"expression": {"constant_value": true},
				"depends_on": ["example_vm.instance"],
			}},
			"resources": [
				{"address": "example_vm.instance"},
				{"address": "example_helper.asset"},
			],
		}}},
	}},
	"output_changes": {"maintenance_critical_resources": {"actions": ["no-op"]}},
}

test_child_module_helper_passes_without_pausing if {
	terrakube_data := {"inputs": {"safe_updates": {"example_vm": ["tags"]}}}
	helper_plan := object.union(module_contract_base, {"resource_changes": [{
		"address": `module.service["unit-1"].example_helper.asset`,
		"mode": "managed",
		"type": "example_helper",
		"change": {
			"actions": ["update"],
			"before": {"checksum": "old"},
			"after": {"checksum": "new"},
			"after_unknown": {},
		},
	}]})

	helper_violations := analysis.soft_mandatory with input as helper_plan
		with data.terrakube as terrakube_data
	count(helper_violations) == 0
}

test_child_module_exported_resource_respects_safe_updates if {
	terrakube_data := {"inputs": {"safe_updates": {"example_vm": ["tags"]}}}
	tags_plan := object.union(module_contract_base, {"resource_changes": [{
		"address": `module.service["unit-1"].example_vm.instance`,
		"mode": "managed",
		"type": "example_vm",
		"change": {
			"actions": ["update"],
			"before": {"capacity": 4, "tags": ["alpha"]},
			"after": {"capacity": 4, "tags": ["alpha", "beta"]},
			"after_unknown": {},
		},
	}]})

	tag_violations := analysis.soft_mandatory with input as tags_plan
		with data.terrakube as terrakube_data
	count(tag_violations) == 0
}

test_child_module_exported_resource_pauses_outside_safe_updates if {
	terrakube_data := {"inputs": {"safe_updates": {"example_vm": ["tags"]}}}
	capacity_plan := object.union(module_contract_base, {"resource_changes": [{
		"address": `module.service["unit-1"].example_vm.instance`,
		"mode": "managed",
		"type": "example_vm",
		"change": {
			"actions": ["update"],
			"before": {"capacity": 4, "tags": ["alpha"]},
			"after": {"capacity": 8, "tags": ["alpha"]},
			"after_unknown": {},
		},
	}]})

	violations := analysis.soft_mandatory with input as capacity_plan
		with data.terrakube as terrakube_data
	count(violations) == 1
	some v in violations
	v.rule_id == "critical_graph_resource_change"
	contains(v.message, "exported by critical module module.service")
}

test_nested_grandchild_module_contract_resolves_recursively if {
	plan := {
		"format_version": "1.2",
		"configuration": {"root_module": {
			"outputs": {"maintenance_critical_resources": {
				"expression": {"constant_value": {"maintenance_class": "service_restart"}},
				"depends_on": ["module.parent"],
			}},
			"module_calls": {"parent": {
				"module": {
					"outputs": {"maintenance_critical_resources": {
						"expression": {"constant_value": true},
						"depends_on": ["module.child"],
					}},
					"module_calls": {"child": {
						"module": {
							"outputs": {"maintenance_critical_resources": {
								"expression": {"constant_value": true},
								"depends_on": ["example_worker.runner"],
							}},
							"resources": [{"address": "example_worker.runner"}],
						},
					}},
				},
			}},
		}},
		"output_changes": {"maintenance_critical_resources": {"actions": ["no-op"]}},
		"resource_changes": [{
			"address": `module.parent.module.child["item-1"].example_worker.runner`,
			"mode": "managed",
			"type": "example_worker",
			"change": {
				"actions": ["update"],
				"before": {"version": "v1"},
				"after": {"version": "v2"},
				"after_unknown": {},
			},
		}],
	}

	violations := analysis.soft_mandatory with input as plan
	count(violations) == 1
	some v in violations
	v.rule_id == "critical_graph_resource_change"
	contains(v.message, "exported by critical module module.parent.module.child")
}

test_declared_child_module_without_contract_fails_closed if {
	plan := {
		"format_version": "1.2",
		"configuration": {"root_module": {
			"outputs": {"maintenance_critical_resources": {
				"expression": {"constant_value": {"maintenance_class": "host_or_vm"}},
				"depends_on": ["module.service"],
			}},
			"module_calls": {"service": {
				"module": {"resources": [{"address": "example_vm.instance"}]},
			}},
		}},
		"output_changes": {"maintenance_critical_resources": {"actions": ["no-op"]}},
		"resource_changes": [],
	}

	violations := analysis.soft_mandatory with input as plan
	count(violations) == 1
	some v in violations
	v.rule_id == "critical_graph_missing_module_contract"
	v.resource == "module.service"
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
	plan := object.union(base_plan, {
		"output_changes": {"maintenance_critical_resources": {"actions": ["update"]}},
	})

	violations := analysis.soft_mandatory with input as plan
	count(violations) == 1
	some v in violations
	v.rule_id == "critical_graph_declaration_changed"
}
