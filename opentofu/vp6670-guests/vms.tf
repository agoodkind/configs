# This file configures capacity and guest networking for existing workload VMs.
locals {
  user_data_format    = "local:snippets/%s-%d-cloud-init.yaml"
  network_data_format = "local:snippets/%s"
  # Set per-VM capacity changes here. Each empty entry uses inventory sizing.
  capacity = {
    tack-k3s-1    = {}
    tack-k3s-2    = {}
    tack-k3s-3    = {}
    storage-k3s-3 = {}
  }
  missing_guest = null
  cores_key     = "cores"
  memory_key    = "memory_mib"
  disk_key      = "disk_gib"
  vm_data_disks = [
    {
      vmid         = 124
      interface    = "scsi1"
      datastore_id = "local-lvm"
      size_gib     = 100
      serial       = "vm124-storage"
      backup       = true
      replicate    = false
    },
    {
      vmid         = 127
      interface    = "scsi1"
      datastore_id = "local-lvm"
      size_gib     = 100
      serial       = "vm127-storage"
      backup       = true
      replicate    = false
    },
    {
      vmid         = 128
      interface    = "scsi1"
      datastore_id = "local-lvm"
      size_gib     = 100
      serial       = "vm128-storage"
      backup       = true
      replicate    = false
    },
  ]
}

resource "proxmox_virtual_environment_vm" "server" {
  for_each = local.guests

  node_name     = local.host.name
  vm_id         = each.value.vmid
  name          = each.value.hostname
  tags          = [each.value.kind]
  started       = true
  on_boot       = true
  boot_order    = ["scsi0"]
  scsi_hardware = "virtio-scsi-single"

  cpu {
    cores = each.value.capacity.cores
    type  = "host"
  }
  memory { dedicated = each.value.capacity.memory_mib }
  disk {
    datastore_id = "local-lvm"
    import_from  = "local:import/debian-13-generic-amd64-20261103-2651.qcow2"
    interface    = "scsi0"
    size         = each.value.capacity.disk_gib
    discard      = "on"
    iothread     = true
  }
  dynamic "disk" {
    for_each = each.value.data_disks
    content {
      interface    = disk.key
      datastore_id = disk.value.datastore_id
      size         = disk.value.size_gib
      serial       = disk.value.serial
      backup       = disk.value.backup
      replicate    = disk.value.replicate
      discard      = "on"
      iothread     = true
    }
  }
  hostpci {
    device  = "hostpci0"
    mapping = each.key
  }
  agent {
    enabled = true
    timeout = "20m"
    wait_for_ip {
      ipv4 = each.value.wait_for_ipv4
      ipv6 = true
    }
  }
  initialization {
    datastore_id         = "local-lvm"
    user_data_file_id    = each.value.user_data
    network_data_file_id = each.value.network_data
  }
  operating_system { type = "l26" }
  serial_device {}

  lifecycle {
    ignore_changes = [initialization]
  }
}

locals {
  optional_interfaces = {
    tack-k3s-1 = true
    tack-k3s-2 = true
    tack-k3s-3 = true
  }
  default_optional = null
}

resource "pveguest_network_interface" "vm_eth0" {
  for_each    = local.guests
  node        = local.host.name
  vmid        = each.value.vmid
  kind        = each.value.kind
  backend     = "netplan"
  optional    = lookup(local.optional_interfaces, each.key, local.default_optional)
  name        = "eth0"
  mac         = each.value.mac
  phase       = "active"
  dhcp4       = false
  slaac       = false
  addresses   = [each.value.cidr]
  gateway6    = each.value.ipv6_gateway
  dns_servers = each.value.dns_servers
  depends_on  = [proxmox_virtual_environment_vm.server]
}

resource "pveguest_systemd_unit" "networkd_wait_online" {
  for_each   = local.guests
  node       = local.host.name
  vmid       = each.value.vmid
  kind       = each.value.kind
  name       = "systemd-networkd-wait-online.service"
  enabled    = false
  active     = false
  masked     = !contains(keys(local.optional_interfaces), each.key)
  depends_on = [pveguest_network_interface.vm_eth0]
}
