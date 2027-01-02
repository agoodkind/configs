# Terrakube supplies temporary OpenBao login inputs for reading a dedicated guest token.
variable "vault_role_id" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "vault_secret_id" {
  type      = string
  sensitive = true
  ephemeral = true
}

ephemeral "vault_kv_secret_v2" "guest_token" {
  mount = module.secrets_contracts.kv_mount
  name  = "proxmox_collingwood_vp6670_1/workload_guests/api-token"
}
