# This file defines provider-agnostic hard-mandatory plan guardrails for every workspace.
package terraform.analysis

import rego.v1

import data.lib.plan

# -----------------------------------------------------------------------------
# Policy inputs injected by workspace governance
# -----------------------------------------------------------------------------

# Each entry in protected_deletes blocks deleting or replacing a matching resource:
# {"type": "<resource_type>", "attribute": "<attr>", "values": ["<val>"], "reason": "<explanation>"}
default configured_protected_deletes := []

configured_protected_deletes := rules if {
	rules := data.terrakube.inputs.protected_deletes
	is_array(rules)
}

# -----------------------------------------------------------------------------
# Plan structure integrity checks
# -----------------------------------------------------------------------------

# Reject plans missing a supported OpenTofu 1.x JSON schema version.
# METADATA
# entrypoint: true
deny contains violation if {
	fmt := object.get(input, "format_version", "")
	not startswith(fmt, "1.")
	violation := {
		"rule_id": "common_invalid_plan_format",
		"resource": "terraform_plan",
		"message": "OpenTofu plan JSON is missing a supported 1.x format_version. Re-run the plan before applying.",
	}
}

# Reject plans where OpenTofu already reported a planning error.
deny contains violation if {
	input.errored == true
	violation := {
		"rule_id": "common_errored_plan",
		"resource": "terraform_plan",
		"message": "OpenTofu reported an errored plan. Fix the plan errors before applying.",
	}
}

# Reject plans missing configuration.root_module so downstream graph rules cannot fail open.
deny contains violation if {
	cfg := object.get(input, "configuration", {})
	not is_object(object.get(cfg, "root_module", null))
	violation := {
		"rule_id": "common_missing_configuration",
		"resource": "terraform_plan",
		"message": "OpenTofu plan JSON is missing configuration.root_module. Regenerate the plan before applying.",
	}
}

# -----------------------------------------------------------------------------
# Parameterized deletion guardrails
# -----------------------------------------------------------------------------

# Block deleting or replacing any resource matching a configured protected_deletes rule.
deny contains violation if {
	some rule in configured_protected_deletes
	some rc in plan.active_changes
	rc.type == rule.type
	"delete" in rc.change.actions
	attr_val := object.get(plan.before_map(rc), rule.attribute, "")
	attr_val in rule.values
	reason := object.get(rule, "reason", "This resource is protected against deletion.")
	violation := {
		"rule_id": "common_protected_delete",
		"resource": rc.address,
		"message": concat("", [
			$"Planned {plan.action_label(rc)} on protected resource {rc.address} ",
			$"({rule.attribute}={attr_val}) is blocked. ",
			$"{reason} ",
			"Add a reviewed terrakube_policy_exemption if this deletion is intentional.",
		]),
	}
}
