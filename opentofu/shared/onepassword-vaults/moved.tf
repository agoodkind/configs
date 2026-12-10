# This file moves active 1Password vault resources to underscored map keys so shared/onepassword-vaults renames each vault in place.

moved {
  from = module.vaults.opadmin_vault.service["cloudflare-shared"]
  to   = module.vaults.opadmin_vault.service["cloudflare_shared"]
}

moved {
  from = module.vaults.opadmin_vault.service["clyde-shared"]
  to   = module.vaults.opadmin_vault.service["clyde_shared"]
}

moved {
  from = module.vaults.opadmin_vault.service["kubernetes-tack-prod"]
  to   = module.vaults.opadmin_vault.service["kubernetes_tack_prod"]
}

moved {
  from = module.vaults.opadmin_vault.service["kubernetes-tack-qa"]
  to   = module.vaults.opadmin_vault.service["kubernetes_tack_qa"]
}

moved {
  from = module.vaults.opadmin_vault.service["nextdns-shared"]
  to   = module.vaults.opadmin_vault.service["nextdns_shared"]
}

moved {
  from = module.vaults.opadmin_vault.service["opentofu-shared"]
  to   = module.vaults.opadmin_vault.service["opentofu_shared"]
}

moved {
  from = module.vaults.opadmin_vault.service["proxmox-p8z68-v-lx"]
  to   = module.vaults.opadmin_vault.service["proxmox_p8z68_v_lx"]
}

moved {
  from = module.vaults.opadmin_vault.service["proxmox-vp6670"]
  to   = module.vaults.opadmin_vault.service["proxmox_vp6670"]
}

moved {
  from = module.vaults.opadmin_vault.service["proxmox-xr11"]
  to   = module.vaults.opadmin_vault.service["proxmox_xr11"]
}

moved {
  from = module.vaults.opadmin_vault.service["r2-shared"]
  to   = module.vaults.opadmin_vault.service["r2_shared"]
}

moved {
  from = module.vaults.opadmin_vault.service["seaweedfs-prod"]
  to   = module.vaults.opadmin_vault.service["seaweedfs_prod"]
}

moved {
  from = module.vaults.opadmin_vault.service["smtp2go-shared"]
  to   = module.vaults.opadmin_vault.service["smtp2go_shared"]
}

moved {
  from = module.vaults.opadmin_vault.service["tack-prod"]
  to   = module.vaults.opadmin_vault.service["tack_prod"]
}

moved {
  from = module.vaults.opadmin_vault.service["tack-qa"]
  to   = module.vaults.opadmin_vault.service["tack_qa"]
}
