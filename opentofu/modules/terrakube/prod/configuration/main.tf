# Terrakube and Cloudflare share one definition of its VM, dashboard and webhook
# addresses.

module "vp6670_host" { source = "../../../configuration/hosts/vp6670" }
module "vp6670_hypervisor" { source = "../../../configuration/services/vp6670_hypervisor" }

locals {
  network       = module.vp6670_host.guest_networks.terrakube
  host_defaults = module.vp6670_host.guest
  guest = {
    node_name         = local.host_defaults.node_name
    dns_servers       = local.host_defaults.dns_servers
    datastore_id      = local.host_defaults.datastore_id
    image_datastore   = local.host_defaults.image_datastore
    snippet_datastore = local.host_defaults.snippet_datastore
    node              = module.vp6670_host.node.key
    vmid              = local.network.vmid
    hostname          = "terrakube.vp6670.goodkind.io"
    service_key       = "terrakube"
    mac_address       = local.network.mac
    ipv6_cidr         = local.network.addresses[0]
  }
  identity = {
    node     = local.guest.node
    vmid     = local.guest.vmid
    hostname = local.guest.hostname
  }
  dashboard_hostname = "dashboard.tf.infra.goodkind.io"
  dashboard = {
    hostname = local.dashboard_hostname
    url      = "https://${local.dashboard_hostname}"
    ipv6     = split("/", local.network.addresses[1])[0]
    route    = local.network.addresses[1]
  }
}

output "guest" { value = local.guest }
output "network" { value = local.network }
output "physical_interface" { value = module.vp6670_host.guest_pf }
output "tunnel_name" { value = "terrakube-prod" }
output "executor_connection_config_map" { value = "terrakube-executor-connection" }
output "dashboard" { value = local.dashboard }
output "webhook" {
  value = {
    hostname = "hooks.tf.infra.goodkind.io"
    path     = "^/webhook/v2/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$"
    origin   = "http://[::1]:8081"
  }
}
output "namespace" { value = "terrakube" }
output "k3s_network" {
  value = {
    pod_cidr     = "fd42:7466:1::/56"
    service_cidr = "fd42:7466:2::/112"
    dns_address  = "fd42:7466:2::a"
  }
}
output "managed_guests" { value = { terrakube = local.identity } }
output "service_mapping" { value = { terrakube = local.identity, vp6670_hypervisor = module.vp6670_hypervisor.value } }
output "guest_locks" { value = ["terrakube"] }
output "lock_targets" {
  value = {
    node_hosts = { (local.guest.node) = local.guest.node }
    module_hosts = { for target in [
      "module.vm",
      "module.network",
      "module.base",
      "module.k3s",
      "pveguest_file",
      "pveguest_download",
      "pveguest_systemd_unit",
      "postgresql_role",
      "postgresql_database",
      "proxmox_hardware_mapping_pci",
    ] : target => local.guest.node }
    guest_hosts = { "${local.guest.node}/${local.guest.vmid}" = local.guest.hostname }
    lock_endpoints = {
      (local.guest.node)     = module.vp6670_host.lock_endpoint
      (local.guest.hostname) = { user = "root", address = split("/", local.guest.ipv6_cidr)[0] }
    }
  }
}
