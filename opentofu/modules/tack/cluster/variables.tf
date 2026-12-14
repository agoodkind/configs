# This file defines 1Password vault and item title inputs that Tack cluster workspaces supply to module.tack_cluster for storing deployer credentials.

variable "deployer_token_vault_id" {
  description = "1Password vault ID where tack-deployer token items are stored."
  type        = string
}

variable "deployer_token_title" {
  description = "1Password item title for a cluster's tack-deployer token."
  type        = string
}
