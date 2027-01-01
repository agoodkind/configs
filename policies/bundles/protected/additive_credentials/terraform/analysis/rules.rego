# This file defines provider-agnostic additive-only policy rules for control workspaces.
package terraform.analysis

import rego.v1

import data.lib.plan

# -----------------------------------------------------------------------------
# Policy inputs injected by workspace governance
# -----------------------------------------------------------------------------

# Map of resource type -> list of attributes allowed for in-place updates without pausing.
default configured_safe_updates := {}

configured_safe_updates := inputs_map if {
	inputs_map := data.terrakube.inputs.safe_updates
	is_object(inputs_map)
}

# Operator checklist and runbook URL supplied by workspace governance.
default configured_guidance := "Review modifications or deletions on existing resources before approving."

configured_guidance := text if {
	text := data.terrakube.inputs.guidance
	is_string(text)
	text != ""
}

# -----------------------------------------------------------------------------
# Soft-mandatory evaluation rule
# -----------------------------------------------------------------------------

# Allow pure resource creations and configured safe_updates; pause edits, replacements, or deletions.
# METADATA
# entrypoint: true
soft_mandatory contains violation if {
	some rc in plan.active_changes
	not plan.is_create_only(rc)
	not plan.safe_in_place_update(rc, configured_safe_updates)
	violation := {
		"rule_id": "additive_credentials_existing_change",
		"resource": rc.address,
		"message": concat("", [
			$"Planned {plan.action_label(rc)} on existing resource {rc.address}. ",
			configured_guidance,
		]),
	}
}
