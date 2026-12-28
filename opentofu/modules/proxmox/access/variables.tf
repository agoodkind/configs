# This file defines input variables that per-host proxmox/access workspaces pass to create opentofu@pve, pools, ACLs, scoped tokens, and OIDC realms.

variable "secrets_kv_mount" {
  description = "OpenBao KV v2 mount path where minted Proxmox tokens are stored."
  type        = string
}

variable "secret_prefix" {
  description = "OpenBao secret path prefix where minted Proxmox tokens are stored."
  type        = string
}

variable "user_id" {
  description = "Proxmox automation user ID."
  type        = string
  default     = "opentofu@pve"
}

variable "user_comment" {
  description = "Comment applied to Proxmox automation user."
  type        = string
  default     = "OpenTofu automation user"
}

variable "pools" {
  description = "Proxmox resource pools to create on this host."
  type = map(object({
    comment = string
  }))
  default = {}
}

variable "pool_memberships" {
  description = "Guest VM and container pool assignments on this host."
  type = map(object({
    pool_id = string
    vm_id   = number
  }))
  default = {}
}

variable "user_acls" {
  description = "ACLs granted directly to Proxmox automation user so privilege-separated tokens can inherit matching privileges."
  type = map(object({
    path      = string
    role_id   = string
    propagate = bool
  }))
  default = {}
}

variable "tokens" {
  description = "Privilege-separated Proxmox API tokens minted for this host and stored in OpenBao."
  type = map(object({
    comment       = string
    item_title    = string
    token_version = number
    acls = map(object({
      path      = string
      role_id   = string
      propagate = bool
    }))
  }))
  default = {}
}

variable "oidc_admin_email" {
  description = "Google Workspace email address granted Administrator access on Cloudflare Access OIDC realm. Null disables OIDC realm provisioning."
  type        = string
  default     = null
}
