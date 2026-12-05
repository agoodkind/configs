# Write first boot network settings for a single PCI network interface.

resource "proxmox_virtual_environment_file" "vf_network" {
  count        = var.guest.bridge == null ? 1 : 0
  node_name    = var.guest.node_name
  datastore_id = var.guest.snippet_datastore
  content_type = "snippets"

  source_raw {
    file_name = "${var.initialization.filename_prefix}-${var.guest.vmid}-vf.yaml"
    data = templatefile("${path.module}/files/vf-network.yaml.tftpl", {
      mac         = var.guest.mac_address
      addresses   = var.guest.ipv6_cidr == null ? [] : [var.guest.ipv6_cidr]
      dns_servers = [for address in var.guest.dns_servers : address if strcontains(address, ":")]
      link_routes = var.ipv6_link_routes
    })
  }
}
