terraform {
  required_version = ">= 1.11"
  required_providers {
    pveguest = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.10" }
  }
}

locals {
  node_ip_key               = "node-ip"
  cidr_separator            = ","
  null_value                = null
  server_key                = "server"
  node_name_key             = "node-name"
  token_file_key            = "token-file"
  agent_token_path          = "/etc/rancher/k3s/agent-token"
  ca_token_prefix_format    = "K10%s::server:"
  empty_token_prefix        = ""
  node_taint_key            = "node-taint"
  node_label_key            = "node-label"
  control_plane_taints      = ["node-role.kubernetes.io/control-plane=true:NoSchedule"]
  kube_apiserver_arg_key    = "kube-apiserver-arg"
  oidc_issuer_arg_format    = "oidc-issuer-url=%s"
  oidc_client_id_arg_format = "oidc-client-id=%s"
  oidc_username_arg_format  = "oidc-username-claim=%s"
  oidc_groups_arg_format    = "oidc-groups-claim=%s"
  disable_key               = "disable"
  k3s_disabled_by_servicelb = {
    true  = ["traefik"]
    false = ["traefik", "servicelb"]
  }
  zero_count = 0
}

module "runtime" {
  source                       = "../k3s-runtime"
  for_each                     = local.servers
  guest                        = each.value.guest
  k3s_artifact                 = var.k3s_artifact
  registry_credentials         = var.registry_credentials
  registry_credentials_version = var.registry_credentials_version
}

resource "pveguest_file" "configuration" {
  for_each = local.servers
  node     = each.value.node
  vmid     = each.value.vmid
  kind     = "qemu"
  path     = "/etc/rancher/k3s/config.yaml"
  mode     = "0600"
  content  = each.value.config_yaml
}

resource "pveguest_file" "server_token" {
  for_each           = local.servers
  node               = each.value.node
  vmid               = each.value.vmid
  kind               = "qemu"
  path               = "/etc/rancher/k3s/server-token"
  mode               = "0600"
  content_wo         = "${each.value.token_prefix}${trimspace(var.server_token)}\n"
  content_wo_version = var.server_token_version
}

resource "pveguest_file" "snapshot_credentials" {
  for_each = local.snapshot_servers
  node     = each.value.node
  vmid     = each.value.vmid
  kind     = "qemu"
  path     = "/etc/rancher/k3s/config.yaml.d/90-s3-credentials.yaml"
  mode     = "0600"
  content_wo = yamlencode({
    "etcd-s3-access-key" = var.snapshot_credentials.access_key
    "etcd-s3-secret-key" = var.snapshot_credentials.secret_key
  })
  content_wo_version = var.snapshot_credentials_version
}

resource "pveguest_file" "service" {
  for_each = local.servers
  node     = each.value.node
  vmid     = each.value.vmid
  kind     = "qemu"
  path     = "/etc/systemd/system/k3s.service"
  content  = file("${path.module}/files/k3s.service")
}

resource "pveguest_systemd_unit" "server" {
  for_each = local.servers
  node     = each.value.node
  vmid     = each.value.vmid
  kind     = "qemu"
  name     = "k3s.service"
  enabled  = true
  active   = true

  restart_on = {
    binary               = module.runtime[each.key].binary_write_id
    configuration        = pveguest_file.configuration[each.key].write_id
    server_token         = pveguest_file.server_token[each.key].write_id
    snapshot_credentials = try(pveguest_file.snapshot_credentials[each.key].write_id, "disabled")
    registry             = module.runtime[each.key].registry_write_id
    service              = pveguest_file.service[each.key].write_id
  }
}

resource "pveguest_systemd_unit" "agent_disable_server" {
  for_each      = local.agents
  node          = each.value.node
  vmid          = each.value.vmid
  kind          = "qemu"
  name          = "k3s.service"
  enabled       = false
  active        = false
  allow_missing = true
}

resource "pveguest_file" "agent_configuration" {
  for_each = local.agents
  node     = each.value.node
  vmid     = each.value.vmid
  kind     = "qemu"
  path     = "/etc/rancher/k3s/config.yaml"
  mode     = "0600"
  content  = each.value.config_yaml

  depends_on = [pveguest_systemd_unit.agent_disable_server]
}

resource "pveguest_file" "agent_token" {
  for_each           = local.agents
  node               = each.value.node
  vmid               = each.value.vmid
  kind               = "qemu"
  path               = "/etc/rancher/k3s/agent-token"
  mode               = "0600"
  content_wo         = "${each.value.token_prefix}${trimspace(var.server_token)}\n"
  content_wo_version = var.server_token_version

  depends_on = [pveguest_systemd_unit.agent_disable_server]
}

resource "pveguest_file" "agent_service" {
  for_each = local.agents
  node     = each.value.node
  vmid     = each.value.vmid
  kind     = "qemu"
  path     = "/etc/systemd/system/k3s-agent.service"
  content  = file("${path.module}/files/k3s-agent.service")

  depends_on = [pveguest_systemd_unit.agent_disable_server]
}

resource "pveguest_systemd_unit" "agent" {
  for_each = local.agents
  node     = each.value.node
  vmid     = each.value.vmid
  kind     = "qemu"
  name     = "k3s-agent.service"
  enabled  = true
  active   = true

  restart_on = {
    binary        = module.agent_runtime[each.key].binary_write_id
    configuration = pveguest_file.agent_configuration[each.key].write_id
    agent_token   = pveguest_file.agent_token[each.key].write_id
    registry      = module.agent_runtime[each.key].registry_write_id
    service       = pveguest_file.agent_service[each.key].write_id
  }

  depends_on = [
    pveguest_systemd_unit.server,
    pveguest_systemd_unit.agent_disable_server,
  ]
}
