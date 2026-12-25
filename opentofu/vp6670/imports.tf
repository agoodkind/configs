# This file lets OpenTofu adopt both root grants before vp6670 retires SysModify.

import {
  to = proxmox_acl.sys_modify_user
  id = "${local.root_path}?${module.contracts.shared_vars.proxmox_api_user}?${local.sys_modify_role}"
}

import {
  to = proxmox_acl.sys_modify_token
  id = "${local.root_path}?${module.contracts.proxmox_token_principal}?${local.sys_modify_role}"
}
