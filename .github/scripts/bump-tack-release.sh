#!/usr/bin/env bash
# This script updates a Tack production release manifest that GitHub Actions runs to publish signed release bumps on main.

set -euo pipefail

MANIFEST_PATH="opentofu/tack/prod/release.json"
TARGET_BRANCH="main"
COMMIT_REGEX='^[0-9a-f]{40}$'
DIGEST_REGEX='^sha256:[0-9a-f]{64}$'

require_env() {
  local name="$1"
  if [[ -z "${!name:-}" ]]; then
    printf 'Missing required environment variable %s\n' "$name" >&2
    exit 1
  fi
}

validate_inputs() {
  require_env "GITHUB_REPOSITORY"
  require_env "GH_TOKEN"
  require_env "COMMIT"
  require_env "SERVER_DIGEST"
  require_env "CONSUMER_DIGEST"

  if [[ ! "$COMMIT" =~ $COMMIT_REGEX ]]; then
    printf 'COMMIT must be a 40-character lowercase hex SHA\n' >&2
    exit 1
  fi

  if [[ ! "$SERVER_DIGEST" =~ $DIGEST_REGEX ]]; then
    printf 'SERVER_DIGEST must match sha256:<64 lowercase hex characters>\n' >&2
    exit 1
  fi

  if [[ ! "$CONSUMER_DIGEST" =~ $DIGEST_REGEX ]]; then
    printf 'CONSUMER_DIGEST must match sha256:<64 lowercase hex characters>\n' >&2
    exit 1
  fi
}

bump_tack_release() {
  local current_response
  local current_sha
  local current_b64
  local target_json
  local target_b64
  local short_commit

  validate_inputs

  current_response="$(gh api "repos/${GITHUB_REPOSITORY}/contents/${MANIFEST_PATH}?ref=${TARGET_BRANCH}")"
  current_sha="$(jq -r '.sha' <<< "$current_response")"
  current_b64="$(jq -r '.content | gsub("\n"; "")' <<< "$current_response")"

  if [[ -z "$current_sha" || "$current_sha" == "null" ]]; then
    printf 'Failed to read current blob SHA for %s on %s\n' "$MANIFEST_PATH" "$TARGET_BRANCH" >&2
    exit 1
  fi

  target_json="$(jq -n \
    --arg commit "$COMMIT" \
    --arg server_digest "$SERVER_DIGEST" \
    --arg consumer_digest "$CONSUMER_DIGEST" \
    '{commit: $commit, server_digest: $server_digest, consumer_digest: $consumer_digest}')"
  target_b64="$(printf '%s\n' "$target_json" | jq -Rrs '@base64')"

  if [[ "$current_b64" == "$target_b64" ]]; then
    printf 'Tack production release manifest already matches %s\n' "$COMMIT"
    return 0
  fi

  short_commit="${COMMIT:0:7}"

  gh api \
    --method PUT \
    "repos/${GITHUB_REPOSITORY}/contents/${MANIFEST_PATH}" \
    -f "message=Update Tack production release to ${short_commit}" \
    -f "content=${target_b64}" \
    -f "sha=${current_sha}" \
    -f "branch=${TARGET_BRANCH}" \
    --jq '.commit.sha'
}

bump_tack_release
