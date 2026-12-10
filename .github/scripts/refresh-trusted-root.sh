#!/usr/bin/env bash
# This script refreshes a host artifacts trusted root file that GitHub Actions runs to open signed update pull requests.
set -euo pipefail

TARGET_PATH="opentofu/modules/overlay/host-artifacts-trusted-root.jsonl"
BRANCH_NAME="refresh-trusted-root"
COMMIT_MESSAGE="Refresh host artifacts trusted root"
PR_TITLE="Refresh host artifacts trusted root"
PR_BODY="Refresh \`${TARGET_PATH}\` from \`gh attestation trusted-root\`."

main() {
  local repository="${GITHUB_REPOSITORY:?GITHUB_REPOSITORY is required}"
  local default_branch="${DEFAULT_BRANCH:?DEFAULT_BRANCH is required}"
  local tmp_dir
  local tmp_root
  local tmp_existing
  local tmp_encoded
  local tmp_payload
  local main_sha
  local file_sha
  local existing_pr

  tmp_dir="$(mktemp -d)"
  trap 'rm -rf "${tmp_dir}"' EXIT

  tmp_root="${tmp_dir}/trusted-root.jsonl"
  tmp_existing="${tmp_dir}/existing-root.jsonl"
  tmp_encoded="${tmp_dir}/trusted-root.b64"
  tmp_payload="${tmp_dir}/contents-payload.json"

  gh attestation trusted-root > "${tmp_root}"
  if [[ ! -s "${tmp_root}" ]]; then
    echo "gh attestation trusted-root returned empty output" >&2
    exit 1
  fi
  jq -e 'type == "object"' "${tmp_root}" > /dev/null

  if cmp -s "${TARGET_PATH}" "${tmp_root}"; then
    echo "Trusted root is already current on ${default_branch}."
    exit 0
  fi

  main_sha="$(gh api "repos/${repository}/git/ref/heads/${default_branch}" --jq '.object.sha')"

  if gh api "repos/${repository}/git/ref/heads/${BRANCH_NAME}" > /dev/null 2>&1; then
    if gh api "repos/${repository}/contents/${TARGET_PATH}?ref=${BRANCH_NAME}" --jq '.content' 2>/dev/null \
      | tr -d '\n' \
      | base64 --decode > "${tmp_existing}"; then
      if cmp -s "${tmp_existing}" "${tmp_root}"; then
        existing_pr="$(gh pr list --repo "${repository}" --head "${BRANCH_NAME}" --state open --json number --jq '.[0].number // empty')"
        if [[ -n "${existing_pr}" ]]; then
          echo "Open pull request #${existing_pr} already contains this trusted root update."
          exit 0
        fi
      fi
    fi

    gh api \
      --method PATCH \
      "repos/${repository}/git/refs/heads/${BRANCH_NAME}" \
      -f sha="${main_sha}" \
      -F force=true > /dev/null
  else
    gh api \
      --method POST \
      "repos/${repository}/git/refs" \
      -f ref="refs/heads/${BRANCH_NAME}" \
      -f sha="${main_sha}" > /dev/null
  fi

  file_sha="$(gh api "repos/${repository}/contents/${TARGET_PATH}?ref=${BRANCH_NAME}" --jq '.sha')"
  base64 < "${tmp_root}" | tr -d '\n' > "${tmp_encoded}"

  jq -n \
    --arg message "${COMMIT_MESSAGE}" \
    --rawfile content "${tmp_encoded}" \
    --arg sha "${file_sha}" \
    --arg branch "${BRANCH_NAME}" \
    '{message: $message, content: $content, sha: $sha, branch: $branch}' > "${tmp_payload}"

  gh api \
    --method PUT \
    "repos/${repository}/contents/${TARGET_PATH}" \
    --input "${tmp_payload}" > /dev/null

  existing_pr="$(gh pr list --repo "${repository}" --head "${BRANCH_NAME}" --state open --json number --jq '.[0].number // empty')"
  if [[ -z "${existing_pr}" ]]; then
    gh pr create \
      --repo "${repository}" \
      --base "${default_branch}" \
      --head "${BRANCH_NAME}" \
      --title "${PR_TITLE}" \
      --body "${PR_BODY}"
  else
    echo "Updated open pull request #${existing_pr}."
  fi
}

main "$@"
