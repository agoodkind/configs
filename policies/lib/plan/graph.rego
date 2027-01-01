# This file defines OpenTofu configuration graph helpers that policy bundles use to trace upstream dependencies.
package lib.plan

import rego.v1

# Expression prefixes that do not refer to managed resources or child modules.
non_resource_prefixes := {
	"count.",
	"data.",
	"each.",
	"ephemeral.",
	"local.",
	"path.",
	"self.",
	"terraform.",
	"var.",
}

# -----------------------------------------------------------------------------
# Address normalization
# -----------------------------------------------------------------------------

# Strip for_each and count index brackets so runtime addresses match configuration nodes.
normalize_address(addr) := regex.replace(addr, `\[[^\]]+\]`, "")

# Prepend a module prefix when evaluating resources inside a nested child module.
prefix_address("", addr) := addr

prefix_address(prefix, addr) := $"{prefix}.{addr}" if {
	prefix != ""
}

is_non_resource_ref(ref) if {
	some prefix in non_resource_prefixes
	startswith(ref, prefix)
}

# Convert a raw OpenTofu expression reference into its two-segment resource or module node.
reference_node(prefix, raw_ref) := node if {
	cleaned := normalize_address(raw_ref)
	not is_non_resource_ref(cleaned)
	parts := split(cleaned, ".")
	count(parts) >= 2
	node := prefix_address(prefix, $"{parts[0]}.{parts[1]}")
}

# Collect every reference string nested under any "references" array inside an expression tree.
expression_references(expr_obj) := {ref |
	walk(expr_obj, [path, val])
	count(path) > 0
	path[count(path) - 1] == "references"
	is_array(val)
	some ref in val
	is_string(ref)
}

# -----------------------------------------------------------------------------
# Recursive module discovery
# -----------------------------------------------------------------------------

# Collect the root module and every nested module_calls.<name>.module object with its address prefix.
default module_entries := []

module_entries := array.concat(
	[{"prefix": "", "module": input.configuration.root_module}],
	nested_module_entries,
) if {
	is_object(input.configuration.root_module)
}

nested_module_entries := [{"prefix": prefix, "module": val} |
	walk(input.configuration.root_module, [path, val])
	is_object(val)
	is_module_call_path(path)
	prefix := module_prefix_from_path(path)
]

# Match walk paths of the exact repeating shape ["module_calls", "<name>", "module", ...].
is_module_call_path(path) if {
	n := count(path)
	n >= 3
	n % 3 == 0
	every i in numbers.range(0, (n / 3) - 1) {
		path[i * 3] == "module_calls"
		is_string(path[(i * 3) + 1])
		path[(i * 3) + 2] == "module"
	}
}

module_prefix_from_path(path) := concat(".", segments) if {
	segments := [$"module.{path[(i * 3) + 1]}" |
		some i in numbers.range(0, (count(path) / 3) - 1)
	]
}

# -----------------------------------------------------------------------------
# Dependency graph construction and traversal
# -----------------------------------------------------------------------------

# Edge: managed resource -> explicit depends_on target.
graph_edges contains [from_node, to_node] if {
	some entry in module_entries
	some res in object.get(entry.module, "resources", [])
	from_node := prefix_address(entry.prefix, normalize_address(res.address))
	some raw_ref in object.get(res, "depends_on", [])
	to_node := reference_node(entry.prefix, raw_ref)
	to_node != from_node
}

# Edge: managed resource -> implicit expression reference.
graph_edges contains [from_node, to_node] if {
	some entry in module_entries
	some res in object.get(entry.module, "resources", [])
	from_node := prefix_address(entry.prefix, normalize_address(res.address))
	some raw_ref in expression_references(object.get(res, "expressions", {}))
	to_node := reference_node(entry.prefix, raw_ref)
	to_node != from_node
}

# Edge: module call -> explicit depends_on target.
graph_edges contains [from_node, to_node] if {
	some entry in module_entries
	some name, call in object.get(entry.module, "module_calls", {})
	from_node := prefix_address(entry.prefix, $"module.{name}")
	some raw_ref in object.get(call, "depends_on", [])
	to_node := reference_node(entry.prefix, raw_ref)
	to_node != from_node
}

# Edge: module call -> implicit input expression reference.
graph_edges contains [from_node, to_node] if {
	some entry in module_entries
	some name, call in object.get(entry.module, "module_calls", {})
	from_node := prefix_address(entry.prefix, $"module.{name}")
	some raw_ref in expression_references(object.get(call, "expressions", {}))
	to_node := reference_node(entry.prefix, raw_ref)
	to_node != from_node
}

# Edge: module call -> every resource declared directly inside that child module.
graph_edges contains [from_node, to_node] if {
	some entry in module_entries
	some name, call in object.get(entry.module, "module_calls", {})
	is_object(call.module)
	from_node := prefix_address(entry.prefix, $"module.{name}")
	some res in object.get(call.module, "resources", [])
	to_node := prefix_address(from_node, normalize_address(res.address))
}

# Edge: module call -> every grandchild module call declared inside that child module.
graph_edges contains [from_node, to_node] if {
	some entry in module_entries
	some name, call in object.get(entry.module, "module_calls", {})
	is_object(call.module)
	from_node := prefix_address(entry.prefix, $"module.{name}")
	some child_name, _ in object.get(call.module, "module_calls", {})
	to_node := prefix_address(from_node, $"module.{child_name}")
}

# Include both source and target vertices so leaf nodes remain present in graph.reachable.
graph_nodes contains node if {
	some [node, _] in graph_edges
}

graph_nodes contains node if {
	some [_, node] in graph_edges
}

# Adjacency map consumed by OPA built-in graph.reachable.
config_graph[node] := targets if {
	some node in graph_nodes
	targets := {target |
		some [src, target] in graph_edges
		src == node
	}
}

# Extract every resource or module node referenced by a root output's depends_on or expression.
output_root_nodes(output_name) := nodes if {
	out := input.configuration.root_module.outputs[output_name]
	dep_nodes := {node |
		some raw_ref in object.get(out, "depends_on", [])
		node := reference_node("", raw_ref)
	}
	expr_nodes := {node |
		some raw_ref in expression_references(object.get(out, "expression", {}))
		node := reference_node("", raw_ref)
	}
	nodes := dep_nodes | expr_nodes
} else := set()

# Return every root plus every upstream dependency reachable from those roots.
reachable_from(roots) := roots | graph.reachable(config_graph, roots)
