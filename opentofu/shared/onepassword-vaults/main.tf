# This file declares 1Password vaults that OpenTofu manages through opadmin for all Configs workspaces.

module "vaults" {
  source = "../../modules/shared/onepassword-vaults"

  vaults = jsondecode(file("${path.module}/vaults.json"))
}

moved {
  from = module.vaults.opadmin_vault.service["cloudflare/shared"]
  to   = module.vaults.opadmin_vault.service["cloudflare-shared"]
}

moved {
  from = module.vaults.opadmin_vault.service["suburban/shared/clyde"]
  to   = module.vaults.opadmin_vault.service["clyde-shared"]
}

moved {
  from = module.vaults.opadmin_vault.service["nextdns/shared"]
  to   = module.vaults.opadmin_vault.service["nextdns-shared"]
}

moved {
  from = module.vaults.opadmin_vault.service["opentofu/shared"]
  to   = module.vaults.opadmin_vault.service["opentofu-shared"]
}

moved {
  from = module.vaults.opadmin_vault.service["suburban/shared/proxmox"]
  to   = module.vaults.opadmin_vault.service["proxmox-p8z68-v-lx"]
}

moved {
  from = module.vaults.opadmin_vault.service["vault/shared/proxmox"]
  to   = module.vaults.opadmin_vault.service["proxmox-vp6670"]
}

moved {
  from = module.vaults.opadmin_vault.service["poweredge/shared/proxmox"]
  to   = module.vaults.opadmin_vault.service["proxmox-xr11"]
}

moved {
  from = module.vaults.opadmin_vault.service["r2/shared"]
  to   = module.vaults.opadmin_vault.service["r2-shared"]
}

moved {
  from = module.vaults.opadmin_vault.service["vault/prod/seaweedfs"]
  to   = module.vaults.opadmin_vault.service["seaweedfs-prod"]
}

moved {
  from = module.vaults.opadmin_vault.service["smtp2go/shared"]
  to   = module.vaults.opadmin_vault.service["smtp2go-shared"]
}

moved {
  from = module.vaults.opadmin_vault.service["vault/prod/tack"]
  to   = module.vaults.opadmin_vault.service["tack-prod"]
}

moved {
  from = module.vaults.opadmin_vault.service["suburban/qa/tack"]
  to   = module.vaults.opadmin_vault.service["tack-qa"]
}

module "configuration" {
  source = "../../modules/shared/onepassword-vaults/configuration"
}

output "vault_ids" {
  value = module.vaults.vault_ids
}
