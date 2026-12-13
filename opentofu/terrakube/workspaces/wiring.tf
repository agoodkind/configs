# This file defines organization constants and enrolled workspace definitions that terrakube/workspaces passes to Terrakube resources.

locals {
  organization_name       = "goodkind"
  repository_url          = "https://github.com/agoodkind/configs.git"
  repository_branch       = "main"
  tofu_version            = "1.13.11"
  github_deploy_team_name = "github-configs-deploy"
  github_oidc_issuer_url  = "https://token.actions.githubusercontent.com"
  github_oidc_audience    = "terrakube-deploy"

  github_deploy_oidc_claims = {
    repository       = "agoodkind/configs"
    ref              = "refs/heads/main"
    job_workflow_ref = "agoodkind/configs/.github/workflows/terrakube-queue.yml@refs/heads/main"
  }

  workspaces = {
    kubernetes-tack-prod-collingwood = {
      folder        = "/opentofu/kubernetes/tack-prod/collingwood"
      op_token_item = "op-token-kubernetes-tack-prod-collingwood"
      token_version = 1
      description   = "Collingwood production Tack K3s cluster and namespace deployer credentials"
    }
    poweredge-permissions = {
      folder        = "/opentofu/poweredge/permissions"
      op_token_item = "op-token-poweredge-permissions"
      token_version = 1
      description   = "Proxmox ACME certificate role ACL for poweredge"
    }
    seaweedfs-prod = {
      folder        = "/opentofu/seaweedfs/prod"
      op_token_item = "op-token-seaweedfs-prod"
      token_version = 2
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
    shared-cloudflare-zero-trust = {
      folder        = "/opentofu/shared/cloudflare-zero-trust"
      op_token_item = "op-token-shared-cloudflare-zero-trust"
      token_version = 1
      description   = "Cloudflare Tunnels, routes, and Zero Trust Access applications"
    }
    shared-send-email-apt = {
      folder        = "/opentofu/shared/send-email-apt"
      op_token_item = "op-token-shared-send-email-apt"
      token_version = 1
      description   = "Cloudflare Pages project and DNS records for send-email APT repository"
    }
    tack-prod = {
      folder        = "/opentofu/tack/prod"
      op_token_item = "op-token-tack-prod"
      token_version = 1
      description   = "Tack production K3s cluster and workloads on vp6670"
    }
    terrakube-service = {
      folder        = "/opentofu/terrakube/service"
      op_token_item = "op-token-terrakube-prod"
      token_version = 1
      description   = "Terrakube K3s service, PostgreSQL, Dex, OpenLDAP, and nginx proxy on vp6670"
    }
    vp6670 = {
      folder        = "/opentofu/vp6670"
      op_token_item = "op-token-vp6670"
      token_version = 1
      description   = "Proxmox host, SR-IOV networking, base setup, and guests on vp6670"
    }
  }

  workspace_ids = {
    for name, workspace in terrakube_workspace_vcs.workspace :
    name => workspace.id
  }
}
