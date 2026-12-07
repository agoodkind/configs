terraform {
  required_version = ">= 1.11"
  required_providers {
    pveguest = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.3" }
  }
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

resource "pveguest_file" "node_ip_script" {
  for_each = local.dual_stack_servers
  node     = each.value.node
  vmid     = each.value.vmid
  kind     = "qemu"
  path     = "/usr/local/lib/k3s-node-ip.sh"
  mode     = "0755"
  content = templatefile("${path.module}/files/k3s-node-ip.sh.tftpl", {
    ipv6_address = each.value.address
  })
}

resource "pveguest_file" "node_ip_dropin" {
  for_each = local.dual_stack_servers
  node     = each.value.node
  vmid     = each.value.vmid
  kind     = "qemu"
  path     = "/etc/systemd/system/k3s.service.d/50-node-ip.conf"
  content  = file("${path.module}/files/k3s-node-ip.conf")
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
  for_each   = local.servers
  node       = each.value.node
  vmid       = each.value.vmid
  kind       = "qemu"
  name       = "k3s.service"
  enabled    = true
  active     = true
  restart_on = local.server_restart_on[each.key]
}
