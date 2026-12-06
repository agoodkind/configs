resource "proxmox_virtual_environment_file" "vf_network" {
  count        = var.pci_mapping == null ? 0 : 1
  node_name    = var.guest.node_name
  datastore_id = var.guest.snippet_datastore
  content_type = "snippets"

  source_raw {
    file_name = "${var.initialization.filename_prefix}-${var.guest.vmid}-network.yaml"
    data = templatefile("${path.module}/files/vf-network.yaml.tftpl", {
      mac         = var.guest.mac_address
      addresses   = [var.guest.ipv6_cidr]
      dns_servers = var.guest.dns_servers
    })
  }
}
