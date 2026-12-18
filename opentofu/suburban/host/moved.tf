# This file keeps OpenTofu state for Suburban overlay resources during Proxmox node renaming.

moved {
  from = module.overlay["suburban"]
  to   = module.overlay["p8z68"]
}
