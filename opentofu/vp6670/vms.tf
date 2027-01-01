# Proxmox reads host-managed image and boot files for workload VMs.
locals {
  vm_snippet_dir = "/var/lib/vz/snippets"
  vm_packages    = ["qemu-guest-agent", "curl", "iptables", "conntrack", "perl"]
}

resource "proxmox_download_file" "debian" {
  node_name          = local.host.name
  datastore_id       = "local"
  content_type       = "import"
  file_name          = "debian-13-generic-amd64-20261103-2651.qcow2"
  url                = "https://cloud.debian.org/images/cloud/trixie/20261103-2651/debian-13-generic-amd64-20261103-2651.qcow2"
  checksum           = "1207e6e3efaff8ee77ab7a32c156a3eea6a9e53f94cfc48efbd1f49ba554ca36ac62ab27395aa813a1775a8c0a393b1a1ce5377d9e5670f6113e3110c57fee4b"
  checksum_algorithm = "sha512"
}

resource "linux_file" "vm_network" {
  for_each       = local.inventory.qemu
  path           = "${local.vm_snippet_dir}/${each.value.network_snippet}"
  mode           = "0644"
  create_parents = true
  content        = each.value.netplan_yaml
}

resource "linux_file" "cloud_init" {
  for_each       = local.inventory.qemu
  path           = "${local.vm_snippet_dir}/${each.key}-${each.value.vmid}-cloud-init.yaml"
  mode           = "0644"
  create_parents = true
  content = templatefile("${path.module}/files/cloud-init.yaml.tftpl", {
    name     = each.key
    hostname = each.value.hostname
    packages = local.vm_packages
  })
}
