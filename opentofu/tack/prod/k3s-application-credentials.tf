# Declare credentials that production Tack pods use to connect to data services.

variable "tack_prod_app_password" {
  description = "Password for the Tack production application database role."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "tack_prod_audit_operator_password" {
  description = "Password for the Tack production audit operator database role."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "tack_prod_k3s_fdb_bootstrap" {
  description = "Initial production FoundationDB descriptor from the encrypted vault."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "tack_prod_search_password" {
  description = "Production search runtime password from the encrypted vault."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "tack_prod_search_cursor_key" {
  description = "Production search cursor key from the encrypted vault."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "tack_prod_search_ca" {
  description = "Production search CA certificate from the encrypted vault."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "tack_prod_ghcr_pull_token" {
  description = "Production GHCR pull token from the encrypted vault."
  type        = string
  sensitive   = true
  ephemeral   = true
}
