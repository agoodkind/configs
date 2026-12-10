# This file defines organization constants and enrolled workspace definitions that terrakube/workspaces passes to Terrakube resources.

locals {
  organization_name = "goodkind"
  repository_url    = "https://github.com/agoodkind/configs.git"
  repository_branch = "main"
  tofu_version      = "1.13.11"

  workspaces = {
    poweredge-permissions = {
      folder        = "/opentofu/poweredge/permissions"
      op_token_item = "op-token-poweredge-permissions"
      token_version = 1
      description   = "Proxmox ACME certificate role ACL for poweredge"
    }
    seaweedfs-prod = {
      folder        = "/opentofu/seaweedfs/prod"
      op_token_item = "op-token-seaweedfs-prod"
      token_version = 1
      description   = "SeaweedFS S3 storage service on vp6670"
    }
    shared-cloudflare-dns = {
      folder        = "/opentofu/shared/cloudflare-dns"
      op_token_item = "op-token-shared-cloudflare-dns"
      token_version = 1
      description   = "Cloudflare DNS zones, records, and certificate packs"
    }
    shared-cloudflare-waf = {
      folder        = "/opentofu/shared/cloudflare-waf"
      op_token_item = "op-token-shared-cloudflare-waf"
      token_version = 1
      description   = "Cloudflare WAF rulesets for goodkind.io"
    }
    shared-send-email-apt = {
      folder        = "/opentofu/shared/send-email-apt"
      op_token_item = "op-token-shared-send-email-apt"
      token_version = 1
      description   = "Cloudflare Pages project and DNS records for send-email APT repository"
    }
  }

  workspace_ids = {
    for name, workspace in terrakube_workspace_vcs.workspace :
    name => workspace.id
  }
}
