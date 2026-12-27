# This file defines host inventory and lookup default locals that vp6670 passes to providers and resources.

locals {
  inventory      = module.inventory
  host           = module.host_inventory
  lookup_default = ""
}
