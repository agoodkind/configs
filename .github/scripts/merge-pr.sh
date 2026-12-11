#!/usr/bin/env bash
# This script defines a pull request merge helper that GitHub Actions workflows run to merge or auto-merge approved pull requests.

set -euo pipefail

merge_pr() {
  local pr_status
  local merge_state
  local has_auto_merge

  pr_status="$(gh pr view "$PR_NUMBER" --repo "$GITHUB_REPOSITORY" --json mergeStateStatus,autoMergeRequest --jq '[.mergeStateStatus, (.autoMergeRequest != null)] | @tsv')"
  IFS=$'\t' read -r merge_state has_auto_merge <<< "$pr_status"

  if [[ "$merge_state" == "CLEAN" || "$merge_state" == "UNSTABLE" || "$merge_state" == "HAS_HOOKS" ]]; then
    gh pr merge "$PR_NUMBER" --squash --repo "$GITHUB_REPOSITORY"
  elif [[ "$has_auto_merge" != "true" ]]; then
    gh pr merge "$PR_NUMBER" --auto --squash --repo "$GITHUB_REPOSITORY"
  fi
}

merge_pr
