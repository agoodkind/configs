module "contracts" {
  source = "../../modules/contracts"
}

locals {
  inventory       = yamldecode(file("${path.module}/../../inventory.yaml"))
  management_fqdn = join(".", [local.inventory.host.endpoint, local.inventory.host.name, local.inventory.host.network, local.inventory.site, local.inventory.domain])
  guest_domain    = join(".", [local.inventory.host.guest_network, local.inventory.site, local.inventory.domain])
  api_token       = "${module.contracts.proxmox_token_principal}=${var.vault_proxmox_token_secret}"
  containers      = local.inventory.containers["tack/prod"]
  vms             = local.inventory.vms["tack/prod"]
  services        = { for guest in values(merge(values(local.inventory.containers)...)) : guest.service => split("/", guest.ipv6_cidr)[0] }
  kafka_addresses = [for host in [4, 5] : cidrhost(one([for guest in values(local.containers) : guest.docker_ipv6_subnet if guest.service == "kafka"]), host)]
  init_server     = one([for name, guest in local.vms : name if guest.k3s == "init"])
}

resource "proxmox_virtual_environment_container" "guest" {
  for_each = local.containers

  node_name     = local.inventory.host.name
  vm_id         = each.value.vmid
  tags          = each.value.tags
  started       = true
  start_on_boot = true
  unprivileged  = true

  initialization {
    hostname = each.key
    dns {
      domain = local.guest_domain
    }
  }

  features {
    nesting = true
  }

  cpu {
    cores = each.value.cores
  }

  memory {
    dedicated = each.value.memory_mib
  }

  disk {
    datastore_id  = local.inventory.host.guest_datastore
    size          = each.value.disk_gib
    mount_options = each.value.mount_options
  }

  operating_system {
    template_file_id = "storage:vztmpl/debian-13-standard_13.1-2_amd64.tar.zst"
    type             = "debian"
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [operating_system[0].template_file_id]
  }
}

resource "pveguest_container_options" "guest" {
  for_each = proxmox_virtual_environment_container.guest

  node    = local.inventory.host.name
  vmid    = each.value.vm_id
  options = { hostnic0 = "link=${local.inventory.host.container_link_prefix}${each.value.vm_id},name=eth0" }
}

resource "pveguest_network_interface" "guest" {
  for_each = pveguest_container_options.guest

  node                 = local.inventory.host.name
  vmid                 = each.value.vmid
  kind                 = "lxc"
  backend              = "ifupdown"
  name                 = "eth0"
  mac                  = local.containers[each.key].mac
  phase                = "active"
  dhcp4                = true
  slaac                = true
  addresses            = [local.containers[each.key].ipv6_cidr]
  dns_servers          = local.inventory.host.dns_servers
  ipv6_proxy_neighbors = local.containers[each.key].service == "kafka" ? local.kafka_addresses : null
}

resource "proxmox_download_file" "cloud_image" {
  node_name          = local.inventory.host.name
  datastore_id       = local.inventory.host.guest_files_datastore
  content_type       = "import"
  file_name          = "debian-13-generic-amd64-20261130-2678.qcow2"
  url                = "https://cloud.debian.org/images/cloud/trixie/20261130-2678/debian-13-generic-amd64-20261130-2678.qcow2"
  checksum           = "34df5beb4e112480ee30c205083cc0890ca2b9f27471b15dcf183799c3c5a547ce0b5fa75fcf1447a353ba077a9da1fee2820ef147027a977c57ffc3f8fe7af0"
  checksum_algorithm = "sha512"
}

data "pveguest_host_sriov" "guest_port" {
  node   = local.inventory.host.name
  ifname = local.inventory.host.guest_port
}

data "proxmox_hardware_pci" "host" {
  node_name           = local.inventory.host.name
  pci_class_blacklist = []
}

resource "proxmox_hardware_mapping_pci" "vm" {
  for_each = local.vms

  name = each.key
  map = [for device in data.proxmox_hardware_pci.host.devices : {
    node         = local.inventory.host.name
    path         = device.id
    id           = "${trimprefix(device.vendor, "0x")}:${trimprefix(device.device, "0x")}"
    subsystem_id = "${trimprefix(device.subsystem_vendor, "0x")}:${trimprefix(device.subsystem_device, "0x")}"
    iommu_group  = device.iommu_group
  } if device.id == data.pveguest_host_sriov.guest_port.actual_vfs[tostring(each.value.vf)].pci]
}

module "vm" {
  source   = "../../modules/platform/cloud-vm"
  for_each = local.vms

  guest = {
    node              = local.inventory.host.name
    node_name         = local.inventory.host.name
    vmid              = each.value.vmid
    hostname          = "${each.key}.${local.guest_domain}"
    service_key       = each.key
    mac_address       = each.value.mac
    ipv6_cidr         = each.value.ipv6_cidr
    dns_servers       = local.inventory.host.dns_servers
    datastore_id      = local.inventory.host.guest_datastore
    image_datastore   = local.inventory.host.guest_files_datastore
    snippet_datastore = local.inventory.host.guest_files_datastore
  }
  cloud_image           = null
  shared_cloud_image_id = proxmox_download_file.cloud_image.id
  vm_capacity           = { cores = each.value.cores, memory_mib = each.value.memory_mib, disk_gib = each.value.disk_gib }
  tags                  = each.value.tags
  pci_mapping           = proxmox_hardware_mapping_pci.vm[each.key].name
  initialization = {
    public_keys     = []
    packages        = ["qemu-guest-agent", "curl", "iptables", "conntrack", "netplan.io"]
    filename_prefix = "tack-k3s"
  }
}

module "base" {
  source   = "../../modules/base"
  for_each = module.vm

  node = local.inventory.host.name
  vmid = each.value.vmid
  kind = "qemu"
  name = each.key

  networkd_wait_online_enabled = null

  public_keys                              = []
  authorized_key_lines                     = []
  restricted_key_lines                     = []
  timezone                                 = "America/Los_Angeles"
  login_dir                                = module.contracts.shared_vars.login_dir
  revision                                 = module.contracts.shared_vars.guest_prep_revision
  revision_file                            = module.contracts.shared_vars.guest_prep_revision_file
  scripts_updater_activation_run           = true
  scripts_updater_randomized_delay_seconds = 300
}

resource "pveguest_systemd_unit" "networkd_wait_online" {
  for_each = module.vm

  node    = local.inventory.host.name
  vmid    = each.value.vmid
  kind    = "qemu"
  name    = "systemd-networkd-wait-online.service"
  enabled = false
  active  = false
  masked  = true
}

resource "pveguest_network_interface" "vm" {
  for_each = module.vm

  node        = local.inventory.host.name
  vmid        = each.value.vmid
  kind        = "qemu"
  backend     = "netplan"
  name        = "eth0"
  mac         = local.vms[each.key].mac
  phase       = "active"
  dhcp4       = true
  slaac       = true
  addresses   = [local.vms[each.key].ipv6_cidr]
  dns_servers = local.inventory.host.dns_servers

  depends_on = [module.base]
}

module "k3s" {
  source   = "../../modules/platform/k3s"
  for_each = module.vm

  guest = each.value.guest
  join = each.key == local.init_server ? null : {
    server  = "https://[${split("/", local.vms[local.init_server].ipv6_cidr)[0]}]:6443"
    ca_hash = ""
  }
  k3s_artifact = {
    version = "v1.37.3+k3s1"
    url     = "https://github.com/k3s-io/k3s/releases/download/v1.37.3%2Bk3s1/k3s"
    sha256  = "08ff1663d3e1aa392785c3d8928a33b296ccb6753037e00b490ce35a9810ec3c"
  }
  cluster_network = {
    pod_cidr     = "fd42:7461:636b:300::/56"
    service_cidr = "fd42:7461:636b:400::/112"
    dns_address  = "fd42:7461:636b:400::a"
  }
  snapshots_enabled = true
  snapshot = {
    endpoint = "[${local.services.s3}]:8333"
    bucket   = "tack-backups"
    folder   = "k3s/prod"
    region   = "us-east-1"
    insecure = true
  }
  snapshot_credentials = {
    access_key = trimspace(var.vault_seaweedfs_s3_access_key)
    secret_key = trimspace(var.vault_seaweedfs_s3_secret_key)
  }
  snapshot_credentials_version = 1
  server_token                 = trimspace(var.vault_tack_k3s_server_token)
  server_token_version         = 1
  registry_credentials = {
    username = "agoodkind"
    token    = var.vault_tack_ghcr_pull_token
  }
  registry_credentials_version = 1

  depends_on = [module.base, pveguest_network_interface.vm, pveguest_systemd_unit.networkd_wait_online]
}

module "tack_application" {
  source = "../../modules/tack/application"

  guest                = module.vm[local.init_server].guest
  identity             = local.inventory.applications.tack
  application_replicas = 2
  application_strategy = "RollingUpdate"
  application = {
    image = "ghcr.io/agoodkind/tack-server@sha256:96e29f5779dcf796a3ba48ef416686f636cc3b58d1de1a1897ae64a115cfe806"
    environment = {
      ENV                             = "production"
      PORT                            = tostring(local.inventory.applications.tack.port)
      FDB_TRANSACTION_TIMEOUT         = "5s"
      TACK_DATAGEN_ALLOW_TARGET       = ""
      OPENSEARCH_ENDPOINT             = "https://[${local.services.search}]:9200"
      OPENSEARCH_USERNAME             = "tack_runtime"
      OPENSEARCH_PUBLIC_ENABLED       = "true"
      OPENSEARCH_MODEL_REPAIR_ENABLED = "false"
      OPENSEARCH_SHARDS               = "1"
      OPENSEARCH_ROUTING_SHARDS       = "8"
      OPENSEARCH_REPLICAS             = "0"
      OPENSEARCH_SESSION_IDLE_TIMEOUT = "2m"
      LOG_LEVEL                       = "debug"
      LOG_MAX_BACKUPS                 = "0"
      LOG_MAX_AGE_DAYS                = "0"
      LOG_MAX_SIZE_MB                 = "100"
      AUDIT_VALID_SIGNERS             = "ed25519:f04a5d764fecb815"
      AUDIT_KAFKA_BROKERS             = "[${local.kafka_addresses[0]}]:29092"
    }
    ledger_hosts  = { for service in ["yb1", "yb2", "yb3"] : service => local.services[service] }
    ledger_ca_pem = file("${path.module}/files/prod-ledger-ca.crt")
  }
  application_secrets = {
    database_url       = var.vault_tack_k3s_database_url
    audit_operator_dsn = var.vault_tack_k3s_audit_operator_dsn
    search_password    = var.vault_tack_search_password
    search_cursor_key  = var.vault_tack_search_cursor_key
    search_ca          = var.vault_tack_search_ca
    fdb_bootstrap      = var.vault_tack_k3s_fdb_bootstrap
  }
  application_secret_versions = {
    database_url       = 1
    audit_operator_dsn = 1
    search_password    = 1
    search_cursor_key  = 1
    search_ca          = 1
    fdb_bootstrap      = 1
  }

  depends_on = [module.k3s]
}
