# Declare Tack service placement and OpenTofu lock targets.

module "tack" { source = "../../services/tack" }
module "tack_data1" { source = "../../services/tack_data1" }
module "tack_data2" { source = "../../services/tack_data2" }
module "tack_data3" { source = "../../services/tack_data3" }
module "tack_search1" { source = "../../services/tack_search1" }
module "seaweedfs" { source = "../../services/seaweedfs" }
locals {
  container_services = {
    tack         = module.tack.value
    tack_data1   = module.tack_data1.value
    tack_data2   = module.tack_data2.value
    tack_data3   = module.tack_data3.value
    tack_search1 = module.tack_search1.value
  }
  service_mapping = merge(local.container_services, {
    (local.initial_k3s_server.service_key) = local.initial_k3s_server
    vp6670_hypervisor                      = module.vp6670_host.identity
  })
}
output "placement" { value = module.vp6670_host }
output "service_mapping" { value = local.service_mapping }
locals {
  static_guest_locks = {
    "linux_file_line.compose_files"           = "tack"
    "linux_file_line.compose_image_tag"       = "tack"
    "linux_file_line.compose_search"          = "tack"
    "linux_file_line.search_firewall_include" = "tack_search1"
  }
  locked_guests = { for key in toset(values(local.static_guest_locks)) : key => local.service_mapping[key] }
  # Use hypervisor locks during guest network changes.
  network_lock_hosts = merge([for key in local.guest_keys : {
    for resource in concat([
      "pveguest_apt_packages.network",
      "pveguest_network_interface.eth0",
    ], module.vp6670_host.guest_networks[key].kind == "lxc" ? ["pveguest_container_options.hostnic[0]"] : []) :
    "module.guest_network[${jsonencode(key)}].${resource}" => local.service_mapping[key].node
  }]...)
  # Lock the host while OpenTofu retires VM 124’s previous network resources.
  legacy_k3s_network_locks = {
    "module.guest_network[\"tack_k3s\"].pveguest_apt_packages.network"   = local.initial_k3s_server.node
    "module.guest_network[\"tack_k3s\"].pveguest_network_interface.eth0" = local.initial_k3s_server.node
  }
  installation_modules = {
    for key, host in local.k3s_hosts : key => "module.k3s_${host.installation}"
  }
  host_locks = {
    for key, address in local.installation_modules : "${address}.module.k3s_host[${jsonencode(key)}]" => key
  }
  server_lock_hosts = merge([for key, server in local.k3s_servers : {
    "${local.installation_modules[server.node]}.module.tack_server[${jsonencode(key)}]" = server.node
    "module.tack_application[${jsonencode(key)}]"                                       = server.node
  }]...)
  membership_locks = {
    for key, server in local.k3s_servers :
    "pveguest_file.server_membership[${jsonencode(key)}]" => local.k3s_servers[server.peer].node
    if server.peer != null
  }
  lock_targets = {
    module_hosts = merge(
      {
        "module.vault"                 = module.vp6670_host.node.key
        "module.tack_container"        = module.vp6670_host.node.key
        "module.tack_application"      = module.vp6670_host.node.key
        "module.tack_k3s_vm"           = module.vp6670_host.node.key
        "module.tack_k3s_base"         = module.vp6670_host.node.key
        "module.tack_k3s"              = module.vp6670_host.node.key
        "proxmox_hardware_mapping_pci" = module.vp6670_host.node.key
      },
      {
        "module.k3s_worker_vm"                            = module.vp6670_host.node.key
        "module.k3s_worker_base"                          = module.vp6670_host.node.key
        "module.k3s_agent"                                = module.vp6670_host.node.key
        "proxmox_virtual_environment_file.worker_network" = module.vp6670_host.node.key
      },
      local.membership_locks,
      local.host_locks,
      local.server_lock_hosts,
      local.network_lock_hosts,
      local.legacy_k3s_network_locks,
      { for address, key in local.static_guest_locks : address => local.locked_guests[key].hostname },
    )
  }
}
locals { guest_keys = toset(["tack", "tack_data1", "tack_data2", "tack_data3", "tack_search1"]) }
output "guest_keys" { value = local.guest_keys }
module "vp6670_host" { source = "../../hosts/${var.placement_host}" }
output "lock_targets" { value = merge(local.lock_targets, {
  node_hosts = { for node in toset([for guest in values(local.provisioned_guests) : guest.node]) : node => node }
  guest_hosts = {
    for guest in local.locked_guests : "${guest.node}/${guest.vmid}" => guest.hostname
  }
  lock_endpoints = merge(
    { for key, host in local.k3s_hosts : key => host.lock_endpoint },
    { for guest in local.locked_guests : guest.hostname => { user = "root", address = guest.ipv6 } },
  )
}) }

locals {
  provisioned_guests = merge(
    local.container_services,
    local.k3s_servers,
  )
}

output "managed_guests" {
  value = { for key, guest in local.provisioned_guests : key => {
    node     = guest.node
    vmid     = guest.vmid
    hostname = guest.hostname
  } }
}
output "static_guest_locks" { value = local.static_guest_locks }
output "guest_locks" { value = keys(local.locked_guests) }
