terraform {
  required_providers {
    pveguest = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.10" }
  }
}

variable "guest" {
  type = object({
    vmid      = number
    kind      = string
    backend   = string
    mac       = string
    ifname    = optional(string)
    addresses = set(string)
  })

  validation {
    condition     = var.guest.kind != "lxc" || try(trimspace(var.guest.ifname) != "", false)
    error_message = "Set guest.ifname to a nonblank host interface name when guest.kind is lxc."
  }
}

variable "dns_servers" { type = list(string) }

variable "ipv6_proxy_neighbors" {
  type    = set(string)
  default = null
}

locals {
  packages = {
    netplan  = ["netplan.io"]
    networkd = []
    ifupdown = ["ifupdown", "procps", "isc-dhcp-client", "resolvconf"]
  }
  hostnic_options = { hostnic0 = "link=${var.guest.ifname},name=eth0" }
}

resource "pveguest_apt_packages" "network" {
  node           = "vault"
  vmid           = var.guest.vmid
  kind           = var.guest.kind
  packages       = concat(["perl", "iproute2", "systemd"], local.packages[var.guest.backend])
  start_services = false
}

resource "pveguest_network_interface" "eth0" {
  node                 = "vault"
  vmid                 = var.guest.vmid
  kind                 = var.guest.kind
  backend              = var.guest.backend
  name                 = "eth0"
  mac                  = var.guest.mac
  phase                = "staged"
  dhcp4                = true
  slaac                = true
  addresses            = var.guest.addresses
  dns_servers          = var.dns_servers
  ipv6_proxy_neighbors = var.ipv6_proxy_neighbors
  depends_on           = [pveguest_apt_packages.network]
}

resource "pveguest_container_options" "hostnic" {
  count   = var.guest.kind == "lxc" ? 1 : 0
  node    = "vault"
  vmid    = var.guest.vmid
  options = local.hostnic_options
}

resource "pveguest_container_power" "network" {
  count   = var.guest.kind == "lxc" ? 1 : 0
  node    = "vault"
  vmid    = var.guest.vmid
  running = true
  restart_on = {
    attachment = jsonencode(local.hostnic_options)
    interface = jsonencode({
      mac       = var.guest.mac
      addresses = sort(var.guest.addresses)
    })
  }
  depends_on = [pveguest_network_interface.eth0, pveguest_container_options.hostnic]
}
