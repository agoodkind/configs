module "contracts" {
  source = "../../modules/contracts"
}

locals {
  inventory       = yamldecode(file("${path.module}/../../inventory.yaml"))
  network_domain  = join(".", [local.inventory.host.network, local.inventory.site, local.inventory.domain])
  management_fqdn = join(".", [local.inventory.host.endpoint, local.inventory.host.name, local.network_domain])
  api_token       = "${module.contracts.proxmox_token_principal}=${var.vault_proxmox_token_secret}"
  containers      = merge(values(local.inventory.containers)...)
  vms             = merge(values(local.inventory.vms)...)
  acme            = { account = "default", plugin = "cf" }
}

module "overlay" {
  source = "../../modules/overlay"

  ssh_host        = local.management_fqdn
  node_name       = local.inventory.host.name
  commit          = "01e9389b06f3e0c65df99e51de58c235426fe5e0"
  guest_api       = true
  automation_user = module.contracts.shared_vars.proxmox_api_user
  sriov           = true
  acme_account    = local.acme.account
  acme_plugin     = local.acme.plugin

  container_options = {
    retained_roles = ["PVEAdmin", "AnsibleCT", "ansible-minimal", "SysModify", "PVEVMAdmin", "ScopedAcmeCertificate"]
    hostnic = {
      vmids = [for guest in values(local.containers) : guest.vmid]
      links = [for guest in values(local.containers) : "${local.inventory.host.container_link_prefix}${guest.vmid}"]
    }
    bpfdelegate = { vmids = [], cmds = [], maps = [], progs = [], attachs = [] }
  }
}

resource "proxmox_acme_account" "host" {
  name      = local.acme.account
  contact   = module.contracts.cloudflare_owner_email
  directory = "https://acme-v02.api.letsencrypt.org/directory"
  tos       = "https://letsencrypt.org/documents/LE-SA-v1.5-February-24-2025.pdf"

  depends_on = [module.overlay]
}

resource "proxmox_acme_dns_plugin" "host" {
  plugin = local.acme.plugin
  api    = "cf"

  data_wo = {
    CF_Account_ID = module.contracts.cloudflare_account_id
    CF_Zone_ID    = module.contracts.cloudflare_zone_ids[local.inventory.domain]
    CF_Token      = var.vault_proxmox_acme_cloudflare_token
  }
  data_wo_version = 2

  depends_on = [module.overlay]
}

resource "proxmox_acme_certificate" "host" {
  node_name = local.inventory.host.name
  account   = proxmox_acme_account.host.name

  domains = [{
    domain = local.management_fqdn
    plugin = proxmox_acme_dns_plugin.host.plugin
  }]

  depends_on = [module.overlay]
}

resource "proxmox_virtual_environment_dns" "host" {
  node_name = local.inventory.host.name
  domain    = local.network_domain
  servers   = local.inventory.host.dns_servers
}

resource "proxmox_storage_directory" "host" {
  for_each = { for id, storage in local.inventory.host.storages : id => storage if storage.type == "dir" }

  id      = each.key
  path    = each.value.path
  nodes   = each.value.host_only ? [local.inventory.host.name] : []
  content = each.value.content
  shared  = false
  disable = false

  lifecycle {
    prevent_destroy = true
  }
}

resource "proxmox_storage_lvmthin" "host" {
  for_each = { for id, storage in local.inventory.host.storages : id => storage if storage.type == "lvmthin" }

  id           = each.key
  volume_group = each.value.volume_group
  thin_pool    = each.value.thin_pool
  nodes        = each.value.host_only ? [local.inventory.host.name] : []
  content      = each.value.content
  disable      = false

  lifecycle {
    prevent_destroy = true
  }
}

resource "linux_sysctl" "host" {
  for_each = {
    "net.ipv4.ip_forward"                                           = "0"
    "net.ipv6.conf.all.forwarding"                                  = "0"
    "net.ipv6.conf.${local.inventory.host.guest_port}.disable_ipv6" = "1"
  }

  name  = each.key
  value = each.value
  file  = "/etc/sysctl.d/99-${replace(each.key, ".", "-")}.conf"
}

resource "linux_file_line" "hosts" {
  for_each = {
    "[0-9.]+"    = local.inventory.host.management_ipv4_cidr
    "[0-9a-f:]+" = local.inventory.host.management_ipv6_cidr
  }

  path              = "/etc/hosts"
  line              = "${split("/", each.value)[0]} ${local.management_fqdn} ${local.inventory.host.name}"
  match             = "^${each.key}[[:space:]].*[[:space:]]${local.inventory.host.name}$"
  remove_on_destroy = false
}

resource "linux_hostname" "host" {
  name       = local.inventory.host.name
  depends_on = [linux_file_line.hosts]
}

resource "pveguest_host_network_interface" "management" {
  node      = local.inventory.host.name
  name      = local.inventory.host.management_interface
  autostart = true
  cidr      = local.inventory.host.management_ipv4_cidr
  cidr6     = local.inventory.host.management_ipv6_cidr
  gateway   = local.inventory.networks[local.inventory.host.network].ipv4_gateway
}

resource "pveguest_host_network_interface" "guest_port" {
  node       = local.inventory.host.name
  name       = local.inventory.host.guest_port
  autostart  = true
  depends_on = [linux_sysctl.host]
}

resource "proxmox_network_applier" "host" {
  node_name  = local.inventory.host.name
  on_destroy = false
  triggers = {
    management = pveguest_host_network_interface.management.change_id
    guest_port = pveguest_host_network_interface.guest_port.change_id
  }
}

resource "pveguest_host_sriov" "guest_port" {
  node   = local.inventory.host.name
  ifname = local.inventory.host.guest_port
  numvfs = local.inventory.host.guest_port_vfs
  vfs = merge(
    { for guest in values(local.containers) : tostring(guest.vf) => { mac = guest.mac, driver = "iavf", ifname = "${local.inventory.host.container_link_prefix}${guest.vmid}" } },
    { for guest in values(local.vms) : tostring(guest.vf) => { mac = guest.mac, driver = "vfio-pci", ifname = null } },
  )

  depends_on = [proxmox_network_applier.host, module.overlay]
}

module "unattended_upgrades" {
  source = "../../modules/unattended-upgrades"

  mail_to = "root"
}

module "mail" {
  source = "../../modules/mail"

  release_tag     = "202611290342-21-f4b65fc"
  sha256          = "645adc73d605d797e257647d0a5641836a45ecc17c8a141f2bfc5c6ea3bffdcc"
  local_recipient = "alex@goodkind.io"
}

module "smtp2go" {
  source = "../../modules/smtp2go"

  api_key = var.vault_smtp2go_api_key
}
