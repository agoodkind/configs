locals {
  k3s_server_networks = {
    for key in ["tack_k3s"] : key => module.vault_network.guest_networks[key]
  }
}

resource "proxmox_virtual_environment_file" "k3s_server_network" {
  for_each     = local.k3s_server_networks
  node_name    = module.vault_network.node.name
  datastore_id = module.vault_network.guest.snippet_datastore
  content_type = "snippets"

  source_raw {
    file_name = "tack-k3s-${each.value.vmid}-network.yaml"
    data = yamlencode({
      version  = 2
      renderer = "networkd"
      ethernets = {
        for name, mac in {
          vf0 = each.value.mac
          vf1 = each.value.secondary_mac
          } : name => {
          match    = { macaddress = mac }
          set-name = name
          optional = true
        }
      }
      bonds = {
        eth0 = {
          interfaces  = ["vf0", "vf1"]
          addresses   = each.value.addresses
          dhcp4       = true
          accept-ra   = true
          nameservers = { addresses = module.vault_network.guest.dns_servers }
          parameters = {
            mode                    = "active-backup"
            primary                 = each.value.primary_member
            mii-monitor-interval    = "100ms"
            fail-over-mac-policy    = "active"
            primary-reselect-policy = "failure"
          }
        }
      }
    })
  }
}
