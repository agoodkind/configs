# Declare protected inputs for Terrakube provisioning and service credentials.

variable "vault_proxmox_token_secret" {
  type      = string
  sensitive = true
}

variable "vault_terrakube_state_passphrase" {
  type      = string
  sensitive = true
}

variable "vault_terrakube_credentials" {
  description = "Terrakube credentials from a service-scoped 1Password item."
  type = object({
    k3s_token               = string
    registry                = object({ username = string, token = string })
    login_email             = string
    login_password_hash     = string
    ldap_bind_password      = string
    postgres_admin_password = string
    postgres_password       = string
    valkey_password         = string
    pat_secret              = string
    internal_secret         = string
    s3_access_key           = string
    s3_secret_key           = string
    dashboard_cert_pem      = string
    dashboard_key_pem       = string
  })
  sensitive = true
  ephemeral = true

  validation {
    condition = (
      can(regex("^[^[:space:]@]+@[^[:space:]@]+$", var.vault_terrakube_credentials.login_email)) &&
      startswith(var.vault_terrakube_credentials.login_password_hash, "{SSHA}") &&
      var.vault_terrakube_credentials.postgres_admin_password != var.vault_terrakube_credentials.postgres_password &&
      alltrue([for password in [
        var.vault_terrakube_credentials.ldap_bind_password,
        var.vault_terrakube_credentials.postgres_admin_password,
        var.vault_terrakube_credentials.postgres_password,
        var.vault_terrakube_credentials.valkey_password,
        var.vault_terrakube_credentials.pat_secret,
        var.vault_terrakube_credentials.internal_secret,
      ] : length(password) >= 32]) &&
      length(var.vault_terrakube_credentials.s3_access_key) > 0 &&
      length(var.vault_terrakube_credentials.s3_secret_key) > 0 &&
      startswith(var.vault_terrakube_credentials.dashboard_cert_pem, "-----BEGIN CERTIFICATE-----") &&
      can(regex("^-----BEGIN (RSA |EC )?PRIVATE KEY-----", var.vault_terrakube_credentials.dashboard_key_pem))
    )
    error_message = "Supply Terrakube login, independent database passwords, artifact storage credentials, and a dashboard certificate and key."
  }
}
