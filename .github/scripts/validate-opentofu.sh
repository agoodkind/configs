#!/usr/bin/env bash
# This script defines an OpenTofu workspace validator that GitHub Actions and operators run to check workspaces using a local provider mirror.

set -euo pipefail

PVEGUEST_SOURCE="registry.tf.infra.goodkind.io/goodkind/pveguest"
OPADMIN_SOURCE="registry.opentofu.org/agoodkind/opadmin"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
OPENTOFU_DIR="${REPO_ROOT}/opentofu"
TEMP_DIR=""

cleanup() {
  if [ -n "${TEMP_DIR}" ] && [ -d "${TEMP_DIR}" ]; then
    rm -rf "${TEMP_DIR}"
  fi
  if [ -d "${OPENTOFU_DIR}" ]; then
    find "${OPENTOFU_DIR}" \( -name '.terraform' -o -name '.terraform.lock.hcl' \) -prune -exec rm -rf {} +
  fi
}

trap cleanup EXIT

detect_os() {
  local kernel_name
  kernel_name="$(uname -s)"
  if [ "${kernel_name}" = "Linux" ]; then
    printf 'linux\n'
    return 0
  fi
  if [ "${kernel_name}" = "Darwin" ]; then
    printf 'darwin\n'
    return 0
  fi
  printf 'Unsupported operating system: %s\n' "${kernel_name}" >&2
  return 1
}

detect_arch() {
  local machine_name
  machine_name="$(uname -m)"
  if [ "${machine_name}" = "x86_64" ] || [ "${machine_name}" = "amd64" ]; then
    printf 'amd64\n'
    return 0
  fi
  if [ "${machine_name}" = "arm64" ] || [ "${machine_name}" = "aarch64" ]; then
    printf 'arm64\n'
    return 0
  fi
  printf 'Unsupported architecture: %s\n' "${machine_name}" >&2
  return 1
}

verify_checksum() {
  local download_dir="$1"
  local archive_name="$2"
  local checksums_name="$3"
  local checksum_line

  checksum_line="$(awk -v target="${archive_name}" '$2 == target || $2 == "*" target { print; found = 1 } END { if (!found) exit 1 }' "${download_dir}/${checksums_name}")"
  if command -v sha256sum >/dev/null 2>&1; then
    (
      cd "${download_dir}"
      printf '%s\n' "${checksum_line}" | sha256sum -c -
    )
  else
    (
      cd "${download_dir}"
      printf '%s\n' "${checksum_line}" | shasum -a 256 -c -
    )
  fi
}

install_mirrored_provider() {
  local repo="$1"
  local source_address="$2"
  local asset_prefix="$3"
  local os="$4"
  local arch="$5"
  local temp_dir="$6"
  local mirror_dir="$7"
  local download_dir="${temp_dir}/download/${asset_prefix}"
  local mirror_package_dir="${mirror_dir}/${source_address}"
  local tag_name
  local version
  local archive_name
  local checksums_name

  mkdir -p "${download_dir}" "${mirror_package_dir}"

  tag_name="$(gh release view --repo "${repo}" --json tagName --jq .tagName)"
  version="${tag_name#v}"
  archive_name="${asset_prefix}_${version}_${os}_${arch}.zip"
  checksums_name="${asset_prefix}_${version}_SHA256SUMS"

  gh release download "${tag_name}" \
    --repo "${repo}" \
    --pattern "${archive_name}" \
    --pattern "${checksums_name}" \
    --dir "${download_dir}"

  verify_checksum "${download_dir}" "${archive_name}" "${checksums_name}"
  mv "${download_dir}/${archive_name}" "${mirror_package_dir}/${archive_name}"
}

setup_provider_mirror() {
  local os="$1"
  local arch="$2"
  local temp_dir="$3"
  local mirror_dir="${temp_dir}/mirror"
  local plugin_cache_dir="${temp_dir}/plugin-cache"
  local tofurc_path="${temp_dir}/tofurc.hcl"

  mkdir -p "${plugin_cache_dir}"

  install_mirrored_provider \
    "agoodkind/terraform-provider-pveguest" \
    "${PVEGUEST_SOURCE}" \
    "terraform-provider-pveguest" \
    "${os}" \
    "${arch}" \
    "${temp_dir}" \
    "${mirror_dir}"

  install_mirrored_provider \
    "agoodkind/onepassword-admin" \
    "${OPADMIN_SOURCE}" \
    "terraform-provider-opadmin" \
    "${os}" \
    "${arch}" \
    "${temp_dir}" \
    "${mirror_dir}"

  cat >"${tofurc_path}" <<EOF
plugin_cache_dir = "${plugin_cache_dir}"

provider_installation {
  filesystem_mirror {
    path    = "${mirror_dir}"
    include = ["${PVEGUEST_SOURCE}", "${OPADMIN_SOURCE}"]
  }
  direct {
    exclude = ["${PVEGUEST_SOURCE}", "${OPADMIN_SOURCE}"]
  }
}
EOF

  export TF_CLI_CONFIG_FILE="${tofurc_path}"
}

discover_workspaces() {
  local tf_files
  local tf_file
  local workspace_dirs=""

  tf_files="$(find "${OPENTOFU_DIR}" \
    \( -path "${OPENTOFU_DIR}/modules" -o -path "${OPENTOFU_DIR}/hosts" -o -path "${OPENTOFU_DIR}/sites" \) -prune \
    -o -type f -name '*.tf' -exec grep -l 'provider "' {} +)"

  if [ -z "${tf_files}" ]; then
    printf 'No OpenTofu workspaces found under %s\n' "${OPENTOFU_DIR}" >&2
    return 1
  fi

  while IFS= read -r tf_file; do
    if [ -n "${tf_file}" ]; then
      workspace_dirs="${workspace_dirs}$(dirname "${tf_file}")"$'\n'
    fi
  done <<<"${tf_files}"

  printf '%s' "${workspace_dirs}" | sort -u
}

validate_workspace() {
  local workspace="$1"
  local relative_workspace="${workspace#"${REPO_ROOT}/"}"

  printf 'Validating %s\n' "${relative_workspace}"
  tofu -chdir="${workspace}" init -backend=false -input=false -no-color
  tofu -chdir="${workspace}" validate -no-color
  rm -rf "${workspace}/.terraform" "${workspace}/.terraform.lock.hcl"
}

main() {
  local os
  local arch
  local workspaces
  local workspace
  local count=0

  os="$(detect_os)"
  arch="$(detect_arch)"
  TEMP_DIR="$(mktemp -d)"

  setup_provider_mirror "${os}" "${arch}" "${TEMP_DIR}"
  workspaces="$(discover_workspaces)"

  while IFS= read -r workspace; do
    if [ -n "${workspace}" ]; then
      validate_workspace "${workspace}"
      count=$((count + 1))
    fi
  done <<<"${workspaces}"

  printf 'Validated %d OpenTofu workspaces\n' "${count}"
}

main "$@"
