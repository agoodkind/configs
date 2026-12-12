module "suburban" {
  source = "../../modules/suburban/host"

  providers = { proxmox = proxmox.suburban }

  service_mapping = {
    vmbr1_suburban     = local.vmbr1_suburban
    vmbrtrunk_suburban = { ipv4 = "10.240.4.5" }
  }
}
