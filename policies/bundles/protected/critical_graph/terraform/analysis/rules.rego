# This file defines provider-agnostic critical-resource contract rules for protected workspaces.
package terraform.analysis

import rego.v1

import data.lib.plan

# Root output name that every protected workspace declares in outputs.tf.
output_name := "maintenance_critical_resources"

# Allowed maintenance_class values that select operator runbook guidance.
valid_classes := {
	"service_restart",
	"host_or_vm",
	"control_credentials",
}

# -----------------------------------------------------------------------------
# Policy inputs injected by workspace governance
# -----------------------------------------------------------------------------

# Map of resource type -> list of attributes allowed for in-place updates without pausing.
default configured_safe_updates := {}

configured_safe_updates := inputs_map if {
	inputs_map := data.terrakube.inputs.safe_updates
	is_object(inputs_map)
}

# Map of maintenance_class -> operator checklist and runbook URL supplied by workspace governance.
default configured_guidance := {}

configured_guidance := guidance_map if {
	guidance_map := data.terrakube.inputs.maintenance_guidance
	is_object(guidance_map)
}

guidance_for(class_name) := text if {
	text := configured_guidance[class_name]
	is_string(text)
	text != ""
} else := $"Complete maintenance for class {class_name} before selecting Approve."

# -----------------------------------------------------------------------------
# Critical scope extraction from output "maintenance_critical_resources"
# -----------------------------------------------------------------------------

has_declaration if {
	is_object(input.configuration.root_module.outputs[output_name])
}

# Read static declaration metadata from configuration first, then planned outputs.
default declaration_value := {}

declaration_value := val if {
	val := input.configuration.root_module.outputs[output_name].expression.constant_value
	is_object(val)
} else := val if {
	val := input.planned_values.outputs[output_name].value
	is_object(val)
}

maintenance_class := object.get(declaration_value, "maintenance_class", "")

# Optional instance prefixes for workspaces that share one for_each block across critical and ordinary items.
default instance_prefixes := []

instance_prefixes := raw if {
	raw := object.get(declaration_value, "instance_prefixes", [])
	is_array(raw)
}

# Direct resources and child modules declared in the root output.
critical_roots := plan.output_root_nodes(output_name)

# Exact set of declared critical resources across root and child-module contracts.
critical_resources := plan.contract_resources(output_name)

# Declared child modules that lack their own output "maintenance_critical_resources" contract.
missing_module_contracts := plan.missing_module_contracts(output_name)

# Identify one deterministic child module contract that exported a changed resource.
exporting_module_for(norm_addr) := mod_addr if {
	mods := sort([m |
		some m in plan.contract_modules(output_name)
		norm_addr in plan.module_output_targets(m, output_name)
	])
	count(mods) > 0
	mod_addr := mods[0]
}

# Identify one deterministic instance prefix matching a changed address.
matching_prefix_for(addr) := prefix if {
	prefixes := sort([p |
		some p in instance_prefixes
		is_string(p)
		p != ""
		startswith(addr, p)
	])
	count(prefixes) > 0
	prefix := prefixes[0]
}

# Explain why a planned resource change belongs to this workspace's critical scope.
critical_match_reason(rc, roots, resources) := $"directly declared as critical root {norm_addr}" if {
	norm_addr := plan.normalize_address(rc.address)
	norm_addr in roots
	norm_addr in resources
} else := $"exported by critical module {mod_addr}" if {
	norm_addr := plan.normalize_address(rc.address)
	norm_addr in resources
	mod_addr := exporting_module_for(norm_addr)
} else := $"matches critical instance prefix {prefix}" if {
	prefix := matching_prefix_for(rc.address)
}

# -----------------------------------------------------------------------------
# Soft-mandatory evaluation rules
# -----------------------------------------------------------------------------

# Fail closed when a protected workspace omits output "maintenance_critical_resources".
# METADATA
# entrypoint: true
soft_mandatory contains violation if {
	not has_declaration
	violation := {
		"rule_id": "critical_graph_missing_declaration",
		"resource": $"output.{output_name}",
		"message": concat("", [
			$"Workspace is missing output {output_name}. ",
			"Declare maintenance_class and depends_on or instance_prefixes in outputs.tf before applying.",
		]),
	}
}

# Fail closed when maintenance_class is missing or unrecognized.
soft_mandatory contains violation if {
	has_declaration
	not maintenance_class in valid_classes
	violation := {
		"rule_id": "critical_graph_invalid_class",
		"resource": $"output.{output_name}",
		"message": concat("", [
			$"Output {output_name} has invalid maintenance_class '{maintenance_class}'. ",
			"Set maintenance_class to service_restart, host_or_vm, or control_credentials.",
		]),
	}
}

# Fail closed when a protected workspace declares zero critical roots and zero instance prefixes.
soft_mandatory contains violation if {
	has_declaration
	count(critical_roots) == 0
	count(instance_prefixes) == 0
	violation := {
		"rule_id": "critical_graph_empty_scope",
		"resource": $"output.{output_name}",
		"message": concat("", [
			$"Output {output_name} declares zero critical roots and zero instance_prefixes. ",
			"Add depends_on targets or instance_prefixes so protected resources cannot bypass review.",
		]),
	}
}

# Fail closed when a declared child module omits output "maintenance_critical_resources" or exports zero targets.
soft_mandatory contains violation if {
	has_declaration
	some mod_addr in missing_module_contracts
	violation := {
		"rule_id": "critical_graph_missing_module_contract",
		"resource": mod_addr,
		"message": concat("", [
			$"Critical module {mod_addr} does not declare output {output_name} with critical targets. ",
			$"Add output {output_name} in {mod_addr} or remove {mod_addr} from root output {output_name}.",
		]),
	}
}

# Pause for review whenever a plan updates or deletes output "maintenance_critical_resources".
soft_mandatory contains violation if {
	has_declaration
	actions := input.output_changes[output_name].actions
	actions != ["no-op"]
	actions != ["create"]
	violation := {
		"rule_id": "critical_graph_declaration_changed",
		"resource": $"output.{output_name}",
		"message": concat("", [
			$"Output {output_name} has planned actions {concat(",", actions)}. ",
			"Confirm that critical scope was not weakened before clicking Approve.",
		]),
	}
}

# Pause for review when any critical resource changes outside configured safe_updates.
soft_mandatory contains violation if {
	has_declaration
	maintenance_class in valid_classes
	guidance := guidance_for(maintenance_class)
	some rc in plan.active_changes
	not plan.safe_in_place_update(rc, configured_safe_updates)
	reason := critical_match_reason(rc, critical_roots, critical_resources)
	violation := {
		"rule_id": "critical_graph_resource_change",
		"resource": rc.address,
		"message": concat("", [
			$"Planned {plan.action_label(rc)} on {rc.address} ({reason}). ",
			$"Maintenance class: {maintenance_class}. ",
			guidance,
		]),
	}
}
