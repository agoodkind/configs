#!/usr/bin/env bash
# This script validates Terrakube workspace depends_on lists that agoodkind/configs runs in CI to catch missing cross-workspace dependencies before merge.

set -euo pipefail

ENROLLMENTS_FILE=".github/terrakube/enrollments.json"
FAILURES=0

record_failure() {
  local message="$1"

  printf 'ERROR: %s\n' "$message" >&2
  FAILURES=$((FAILURES + 1))
}

has_dependency() {
  local workspace_name="$1"
  local expected_dep="$2"

  if jq -e --arg ws "$workspace_name" --arg dep "$expected_dep" \
    '.apps[].deployments[] | select(.name == $ws) | (.depends_on // []) | index($dep) != null' \
    "$ENROLLMENTS_FILE" > /dev/null; then
    return 0
  fi

  return 1
}

require_dependency() {
  local workspace_name="$1"
  local expected_dep="$2"
  local source_label="$3"

  if ! has_dependency "$workspace_name" "$expected_dep"; then
    record_failure "workspace $workspace_name must list $expected_dep in depends_on (required by $source_label)"
  fi
}

is_foundational_host_workspace() {
  local workspace_name="$1"
  local root_dir="$2"

  if [[ "$root_dir" == opentofu/proxmox/access/* ]]; then
    return 0
  fi

  case "$workspace_name" in
    p8z68|r640|vp6670|vp6670-infra|xr11)
      return 0
      ;;
  esac

  return 1
}

resolve_k8s_cluster_workspace() {
  local cluster_name="$1"
  local candidate_name
  local candidate_root
  local matches=()

  while IFS=$'\t' read -r candidate_name candidate_root; do
    if [[ "$candidate_root" != opentofu/kubernetes/* ]]; then
      continue
    fi

    if grep -Eq "cluster_name[[:space:]]*=[[:space:]]*\"${cluster_name}\"" "$candidate_root"/*.tf 2>/dev/null; then
      matches+=("$candidate_name")
    elif [[ "$candidate_root" == "opentofu/kubernetes/${cluster_name}/"* ]]; then
      matches+=("$candidate_name")
    fi
  done < <(jq -r '.apps[].deployments[] | [.name, .root] | @tsv' "$ENROLLMENTS_FILE")

  if [[ "${#matches[@]}" -eq 1 ]]; then
    printf '%s\n' "${matches[0]}"
    return 0
  fi

  return 1
}

check_manifests() {
  local workspace_name="$1"
  local root_dir="$2"
  local cluster_name
  local cluster_workspace
  local seaweed_file
  local seaweed_workspace

  if [[ -f "${root_dir}/secrets-access.yaml" ]]; then
    if ! is_foundational_host_workspace "$workspace_name" "$root_dir"; then
      require_dependency "$workspace_name" "secrets-config" "${root_dir}/secrets-access.yaml"
    fi
  fi

  if [[ -f "${root_dir}/cloudflare-token.json" ]]; then
    require_dependency "$workspace_name" "shared-cloudflare-tokens" "${root_dir}/cloudflare-token.json"
  fi

  if [[ -f "${root_dir}/cloudflare-sso.yaml" ]]; then
    if [[ "$workspace_name" != "secrets-config" && "$workspace_name" != "kubernetes-infra-collingwood" ]]; then
      require_dependency "$workspace_name" "shared-cloudflare-zero-trust" "${root_dir}/cloudflare-sso.yaml"
    fi
  fi

  if [[ -f "${root_dir}/k8s-tenant.json" ]]; then
    cluster_name="$(jq -r '.cluster // empty' "${root_dir}/k8s-tenant.json")"
    if [[ -z "$cluster_name" ]]; then
      record_failure "${root_dir}/k8s-tenant.json is missing a cluster field"
    elif cluster_workspace="$(resolve_k8s_cluster_workspace "$cluster_name")"; then
      require_dependency "$workspace_name" "$cluster_workspace" "${root_dir}/k8s-tenant.json"
    else
      record_failure "could not resolve unique Kubernetes workspace for cluster ${cluster_name} in ${root_dir}/k8s-tenant.json"
    fi
  fi

  for seaweed_file in "${root_dir}"/seaweedfs-*.yaml; do
    if [[ ! -f "$seaweed_file" ]]; then
      continue
    fi

    seaweed_workspace="$(basename "$seaweed_file" .yaml)"
    require_dependency "$workspace_name" "$seaweed_workspace" "$seaweed_file"
  done
}

check_host_imports() {
  local workspace_name="$1"
  local root_dir="$2"
  local wiring_file="${root_dir}/wiring.tf"
  local host_path

  if [[ "$root_dir" != opentofu/kubernetes/* && "$root_dir" != opentofu/seaweedfs/* ]]; then
    return 0
  fi

  if [[ ! -f "$wiring_file" ]]; then
    return 0
  fi

  while IFS= read -r host_path; do
    case "$host_path" in
      hosts/collingwood/vp6670/infra-guests)
        require_dependency "$workspace_name" "vp6670-infra" "${wiring_file} (${host_path})"
        require_dependency "$workspace_name" "proxmox-access-vp6670" "${wiring_file} (${host_path})"
        ;;
      hosts/collingwood/vp6670/guests)
        require_dependency "$workspace_name" "vp6670" "${wiring_file} (${host_path})"
        require_dependency "$workspace_name" "proxmox-access-vp6670" "${wiring_file} (${host_path})"
        ;;
      hosts/collingwood/r640/guests)
        require_dependency "$workspace_name" "r640" "${wiring_file} (${host_path})"
        require_dependency "$workspace_name" "proxmox-access-r640" "${wiring_file} (${host_path})"
        ;;
      hosts/suburban/p8z68)
        require_dependency "$workspace_name" "p8z68" "${wiring_file} (${host_path})"
        require_dependency "$workspace_name" "proxmox-access-p8z68" "${wiring_file} (${host_path})"
        ;;
      *)
        record_failure "unmapped host import ${host_path} in ${wiring_file}; map it in check-terrakube-depends.sh"
        ;;
    esac
  done < <(grep -Eo 'hosts/[a-z0-9-]+/[a-z0-9-]+(/[a-z0-9-]+)?' "$wiring_file" | sort -u)
}

main() {
  local workspace_name
  local root_dir
  local has_field

  while IFS=$'\t' read -r workspace_name root_dir has_field; do
    if [[ "$has_field" != "true" ]]; then
      record_failure "workspace $workspace_name in $ENROLLMENTS_FILE must declare a depends_on array"
    fi

    check_manifests "$workspace_name" "$root_dir"
    check_host_imports "$workspace_name" "$root_dir"
  done < <(jq -r '.apps[].deployments[] | [.name, .root, ((has("depends_on")) and (.depends_on | type == "array"))] | @tsv' "$ENROLLMENTS_FILE")

  if [[ "$FAILURES" -gt 0 ]]; then
    exit 1
  fi
}

main
