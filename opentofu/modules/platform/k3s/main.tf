terraform {
  required_version = ">= 1.11"
  required_providers {
    pveguest = { source = "dashboard.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.3" }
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
