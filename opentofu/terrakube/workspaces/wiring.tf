# This file defines organization constants and enrolled workspace definitions that terrakube/workspaces passes to Terrakube resources.

locals {
  organization_name = "goodkind"
  repository_url    = "https://github.com/agoodkind/configs.git"
  repository_branch = "main"
  tofu_version      = "1.13.11"

  workspaces = {
    shared-cloudflare-waf = {
      folder        = "/opentofu/shared/cloudflare-waf"
      op_token_item = "op-token-shared-cloudflare-waf"
      token_version = 1
      description   = "Cloudflare WAF rulesets for goodkind.io"
    }
  }

  workspace_ids = {
    for name, workspace in terrakube_workspace_vcs.workspace :
    name => workspace.id
  }
}
