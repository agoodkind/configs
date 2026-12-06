variable "vault_tack_k3s_fdb_bootstrap" {
  description = "Initial production FoundationDB descriptor from the encrypted vault."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "vault_tack_search_ca" {
  description = "Production search CA certificate from the encrypted vault."
  type        = string
  sensitive   = true
  ephemeral   = true
}
