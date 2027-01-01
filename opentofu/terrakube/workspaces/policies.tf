# This file defines Terrakube OPA policy sets, safe-update parameters, and workspace attachments for homelab governance.

locals {
  opa_version                        = "1.23.3"
  policy_common_enforcement_level    = "advisory"
  policy_common_shadow_level         = "hard_mandatory"
  policy_protected_enforcement_level = "advisory"
  policy_protected_shadow_level      = "soft_mandatory"

  policy_common_guardrails_key    = "common_guardrails"
  policy_common_guardrails_name   = "common-guardrails"
  policy_common_guardrails_folder = "policies/bundles/common/guardrails"
  policy_common_guardrails_desc   = "Hard-mandatory plan validity and state-bucket guardrails across all workspaces"

  policy_critical_graph_key    = "critical_graph"
  policy_critical_graph_name   = "protected-critical-graph"
  policy_critical_graph_folder = "policies/bundles/protected/critical_graph"
  policy_critical_graph_desc   = "Soft-mandatory dependency-graph checks on foundational infrastructure workspaces"

  policy_additive_credentials_key    = "additive_credentials"
  policy_additive_credentials_name   = "protected-additive-credentials"
  policy_additive_credentials_folder = "policies/bundles/protected/additive_credentials"
  policy_additive_credentials_desc   = "Soft-mandatory additive-only checks on OpenBao and Terrakube control workspaces"

  policy_parameter_inputs = {
    "common_guardrails/protected_deletes" = {
      bundle_key  = "common_guardrails"
      key         = "protected_deletes"
      description = "Resources blocked from deletion or replacement without an explicit policy exemption"
      encode_json = true
      value = [
        {
          type      = "cloudflare_r2_bucket"
          attribute = "name"
          values    = ["tofu-state"]
          reason    = "Bucket tofu-state stores OpenTofu state and OpenBao Raft snapshots."
        },
      ]
    }
    "critical_graph/safe_updates" = {
      bundle_key  = "critical_graph"
      key         = "safe_updates"
      description = "Resource types and attributes permitted for in-place updates on critical resources"
      encode_json = true
      value = {
        proxmox_virtual_environment_vm = ["tags"]
        pveguest_download              = ["*"]
      }
    }
    "critical_graph/maintenance_guidance" = {
      bundle_key  = "critical_graph"
      key         = "maintenance_guidance"
      description = "Operator maintenance checklists and runbook links keyed by maintenance_class"
      encode_json = true
      value = {
        service_restart     = "Before Approve on post-merge apply: patch ConfigMap terrakube/terrakube-maintenance with owner and allowed=<job-id> and wait for unrelated Jobs to exit. After Approve: verify pods, OpenBao unseal status, or K3s nodes return Ready, then clear the ConfigMap. Runbook: https://github.com/agoodkind/configs/blob/main/docs/maintenance.md#service-and-cluster-restarts"
        host_or_vm          = "Before Approve on post-merge apply: patch ConfigMap terrakube/terrakube-maintenance with owner and allowed=<job-id>, wait for unrelated Jobs to exit, and verify Proxmox console access. After Approve: verify host or VM connectivity and K3s node Ready status, then clear the ConfigMap. Runbook: https://github.com/agoodkind/configs/blob/main/docs/maintenance.md#proxmox-host-and-infrastructure-vm-changes"
        control_credentials = "Before Approve on post-merge apply: verify the permission diff cannot lock out OpenBao or Terrakube and wait for active Jobs when rotating live tokens. After Approve: run a plan-only preview on a dependent workspace to confirm access. Runbook: https://github.com/agoodkind/configs/blob/main/docs/maintenance.md#control-plane-credentials-and-rbac"
      }
    }
    "additive_credentials/safe_updates" = {
      bundle_key  = "additive_credentials"
      key         = "safe_updates"
      description = "Resource types and attributes permitted for in-place updates on control-plane workspaces"
      encode_json = true
      value = {
        terrakube_workspace_vcs         = ["description"]
        terrakube_policy_set            = ["description"]
        terrakube_organization_template = ["description"]
      }
    }
    "additive_credentials/guidance" = {
      bundle_key  = "additive_credentials"
      key         = "guidance"
      description = "Operator checklist and runbook link for existing control-plane credential or workspace changes"
      encode_json = false
      value       = "Pure additions pass automatically. Before Approve: confirm the diff cannot lock out OpenBao or Terrakube and wait for active Jobs when rotating live credentials. After Approve: run a plan-only preview on a dependent workspace. Runbook: https://github.com/agoodkind/configs/blob/main/docs/maintenance.md#control-plane-credentials-and-rbac"
    }
  }
}

resource "terrakube_policy_set" "common_guardrails" {
  organization_id          = terrakube_organization.goodkind_io.id
  name                     = local.policy_common_guardrails_name
  description              = local.policy_common_guardrails_desc
  enforcement_level        = local.policy_common_enforcement_level
  shadow_enforcement_level = local.policy_common_shadow_level
  global                   = true
  vcs_id                   = terrakube_vcs.github.id
  repository               = local.repository_url
  branch                   = local.repository_branch
  folder                   = local.policy_common_guardrails_folder
  opa_version              = local.opa_version

  depends_on = [terrakube_team.admin, terrakube_team.infra_admins]
}

resource "terrakube_policy_set" "protected_critical_graph" {
  organization_id          = terrakube_organization.goodkind_io.id
  name                     = local.policy_critical_graph_name
  description              = local.policy_critical_graph_desc
  enforcement_level        = local.policy_protected_enforcement_level
  shadow_enforcement_level = local.policy_protected_shadow_level
  override_team            = module.sso_contracts.admin_group
  global                   = false
  vcs_id                   = terrakube_vcs.github.id
  repository               = local.repository_url
  branch                   = local.repository_branch
  folder                   = local.policy_critical_graph_folder
  opa_version              = local.opa_version

  depends_on = [terrakube_team.admin, terrakube_team.infra_admins]
}

resource "terrakube_policy_set" "protected_additive_credentials" {
  organization_id          = terrakube_organization.goodkind_io.id
  name                     = local.policy_additive_credentials_name
  description              = local.policy_additive_credentials_desc
  enforcement_level        = local.policy_protected_enforcement_level
  shadow_enforcement_level = local.policy_protected_shadow_level
  override_team            = module.sso_contracts.admin_group
  global                   = false
  vcs_id                   = terrakube_vcs.github.id
  repository               = local.repository_url
  branch                   = local.repository_branch
  folder                   = local.policy_additive_credentials_folder
  opa_version              = local.opa_version

  depends_on = [terrakube_team.admin, terrakube_team.infra_admins]
}

resource "terrakube_policy_set_parameter" "parameter" {
  for_each = local.policy_set_parameters

  policy_set_id = each.value.policy_set_id
  key           = each.value.key
  value         = each.value.value
  description   = each.value.description
}

resource "terrakube_policy_attachment" "workspace" {
  for_each = local.workspace_policy_attachments

  policy_set_id = each.value.policy_set_id
  workspace_id  = each.value.workspace_id
}
