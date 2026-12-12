# This file derives container ACL bindings that overlay hostnic resources use to assign hostnic and retained roles per VMID.

locals {
  hostnic_role_name = "ScopedHostNic"

  vm_role_ids = distinct(concat(var.retained_roles, [local.hostnic_role_name]))

  vm_acls = {
    for pair in setproduct(distinct(var.vmids), local.vm_role_ids) :
    "${pair[0]}/${pair[1]}" => {
      path    = "/vms/${pair[0]}"
      role_id = pair[1]
    }
  }
}
