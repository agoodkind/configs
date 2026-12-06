variable "vault_tack_k3s_server_token" {
  description = "Production k3s server token for snapshot recovery from the encrypted vault."
  type        = string
  sensitive   = true
  ephemeral   = true
}
