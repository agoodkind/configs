# This file declares Proxmox user, pool, token, ACL, and 1Password item resources that proxmox/access module manages for one hypervisor.

locals {
  token_acl_key_format = "%s/%s"
  item_category        = "password"
  lookup_default       = null
}

resource "proxmox_virtual_environment_user" "automation" {
  user_id = var.user_id
  comment = var.user_comment
  enabled = true
}

resource "proxmox_virtual_environment_pool" "pool" {
  for_each = var.pools

  pool_id = each.key
  comment = each.value.comment
}

resource "proxmox_pool_membership" "vm" {
  for_each = var.pool_memberships

  pool_id = each.value.pool_id
  vm_id   = each.value.vm_id

  depends_on = [proxmox_virtual_environment_pool.pool]
}

resource "proxmox_user_token" "token" {
  for_each = var.tokens

  user_id               = proxmox_virtual_environment_user.automation.user_id
  token_name            = each.key
  comment               = each.value.comment
  privileges_separation = true
}

resource "proxmox_acl" "user" {
  for_each = var.user_acls

  user_id   = proxmox_virtual_environment_user.automation.user_id
  path      = each.value.path
  role_id   = each.value.role_id
  propagate = each.value.propagate

  depends_on = [proxmox_virtual_environment_pool.pool]
}

resource "proxmox_acl" "token" {
  for_each = local.token_acls

  token_id  = lookup(local.token_ids, each.value.token_key, local.lookup_default)
  path      = each.value.path
  role_id   = each.value.role_id
  propagate = each.value.propagate

  depends_on = [proxmox_virtual_environment_pool.pool]
}

resource "onepassword_item" "token" {
  for_each = var.tokens

  vault               = var.vault_id
  title               = each.value.item_title
  category            = local.item_category
  password_wo         = lookup(local.token_values, each.key, local.lookup_default)
  password_wo_version = each.value.token_version
}
