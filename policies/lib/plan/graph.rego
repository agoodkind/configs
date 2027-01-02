# This file defines contract helpers that policy bundles use to resolve declared critical resources.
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

# Return true when a normalized node address identifies a child module call rather than a resource.
is_module_node(node) if {
	parts := split(node, ".")
	count(parts) >= 2
	parts[count(parts) - 2] == "module"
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

# Map each discovered module prefix ("" for root) to its configuration object.
module_by_prefix[entry.prefix] := entry.module if {
	some entry in module_entries
}

# -----------------------------------------------------------------------------
# Explicit critical contract resolution
# -----------------------------------------------------------------------------

# Extract every resource or child-module target declared by output_name inside module_prefix.
module_output_targets(module_prefix, output_name) := nodes if {
	mod := module_by_prefix[module_prefix]
	out := mod.outputs[output_name]
	dep_nodes := {node |
		some raw_ref in object.get(out, "depends_on", [])
		node := reference_node(module_prefix, raw_ref)
	}
	expr_nodes := {node |
		some raw_ref in expression_references(object.get(out, "expression", {}))
		node := reference_node(module_prefix, raw_ref)
	}
	nodes := dep_nodes | expr_nodes
} else := set()

# Extract every direct resource or child-module target declared by the root output.
output_root_nodes(output_name) := module_output_targets("", output_name)

# Build a contract-only adjacency map linking each module prefix to targets declared in its output_name.
contract_graph(output_name) := graph_map if {
	edges := {[entry.prefix, target] |
		some entry in module_entries
		some target in module_output_targets(entry.prefix, output_name)
	}
	vertices := {src | some [src, _] in edges} | {dst | some [_, dst] in edges}
	graph_map := {node: targets |
		some node in vertices
		targets := {dst |
			some [src, dst] in edges
			src == node
		}
	}
}

# Collect every resource and child module declared by the root output and recursively by declared child modules.
contract_nodes(output_name) := graph.reachable(contract_graph(output_name), {""}) - {""}

# Collect only the leaf resource addresses declared directly or exported by declared child modules.
contract_resources(output_name) := {node |
	some node in contract_nodes(output_name)
	not is_module_node(node)
}

# Collect every child module address declared directly or nested inside another declared child module.
contract_modules(output_name) := {node |
	some node in contract_nodes(output_name)
	is_module_node(node)
}

# Collect declared child modules that omit output_name or export zero targets.
missing_module_contracts(output_name) := {mod_addr |
	some mod_addr in contract_modules(output_name)
	count(module_output_targets(mod_addr, output_name)) == 0
}
