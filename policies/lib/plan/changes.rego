# This file defines OpenTofu resource-change helpers that policy bundles use to classify planned actions.
package lib.plan

import rego.v1

# -----------------------------------------------------------------------------
# Managed resource change selection
# -----------------------------------------------------------------------------

# Collect every managed resource with a plan action that modifies infrastructure.
# Data source lookups and no-op entries do not appear in this set.
active_changes contains rc if {
	some rc in input.resource_changes
	rc.mode == "managed"
	rc.change.actions != ["no-op"]
	rc.change.actions != ["read"]
}

# Match a pure resource creation that does not modify or delete existing state.
is_create_only(rc) if {
	rc.change.actions == ["create"]
}

# Match an in-place resource update without replacement or deletion.
is_update_only(rc) if {
	rc.change.actions == ["update"]
}

# Format OpenTofu action arrays into a single readable verb for violation messages.
action_label(rc) := "replace" if {
	"create" in rc.change.actions
	"delete" in rc.change.actions
} else := "create" if {
	rc.change.actions == ["create"]
} else := "update" if {
	rc.change.actions == ["update"]
} else := "delete" if {
	rc.change.actions == ["delete"]
} else := concat(",", rc.change.actions)

# -----------------------------------------------------------------------------
# Attribute diff inspection
# -----------------------------------------------------------------------------

# Read previous state safely and return an empty object on create.
before_map(rc) := val if {
	is_object(rc.change.before)
	val := rc.change.before
} else := {}

# Read proposed state safely and return an empty object on delete.
after_map(rc) := val if {
	is_object(rc.change.after)
	val := rc.change.after
} else := {}

# Read unknown-after-apply markers safely.
unknown_map(rc) := val if {
	is_object(rc.change.after_unknown)
	val := rc.change.after_unknown
} else := {}

# Compute every top-level attribute that changes or becomes unknown during an update.
changed_attributes(rc) := changed if {
	before := before_map(rc)
	after := after_map(rc)
	unknown := unknown_map(rc)

	all_keys := (object.keys(before) | object.keys(after)) | object.keys(unknown)
	changed := {k |
		some k in all_keys
		attribute_changed(before, after, unknown, k)
	}
}

# Treat any non-false unknown marker as a changed attribute so computed diffs fail closed.
attribute_changed(_, _, unknown, key) if {
	val := unknown[key]
	val != false
	val != null
}

# Detect an attribute removed between before and after state.
attribute_changed(before, after, _, key) if {
	key in object.keys(before)
	not key in object.keys(after)
}

# Detect an attribute added between before and after state.
attribute_changed(before, after, _, key) if {
	key in object.keys(after)
	not key in object.keys(before)
}

# Detect an attribute with a concrete value that differs between before and after state.
attribute_changed(before, after, _, key) if {
	before[key] != after[key]
}

# -----------------------------------------------------------------------------
# Safe in-place update matching
# -----------------------------------------------------------------------------

# Allow an in-place update when every changed attribute appears in safe_updates[rc.type].
# A wildcard entry ("*") allows any in-place update for that resource type.
safe_in_place_update(rc, safe_updates) if {
	is_update_only(rc)
	allowed := safe_updates[rc.type]
	count(allowed) > 0
	allowed_wildcard_or_subset(rc, allowed)
}

allowed_wildcard_or_subset(_, allowed) if {
	"*" in allowed
}

allowed_wildcard_or_subset(rc, allowed) if {
	changed := changed_attributes(rc)
	count(changed) > 0
	every attr in changed {
		attr in allowed
	}
}
