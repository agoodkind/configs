# This file moves Suburban overlay script and patch resources to v0.0.1 addresses.

moved {
  from = module.overlay["suburban"].remote_file.files["pve-overlay"]
  to   = module.overlay["suburban"].remote_file.script
}

moved {
  from = module.overlay["suburban"].remote_file.files["patches/pve-access-control.patch"]
  to   = module.overlay["suburban"].remote_file.patches["patches/pve-access-control.patch"]
}

moved {
  from = module.overlay["suburban"].remote_file.files["patches/pve-container.patch"]
  to   = module.overlay["suburban"].remote_file.patches["patches/pve-container.patch"]
}

moved {
  from = module.overlay["suburban"].remote_file.files["patches/pve-http-server.patch"]
  to   = module.overlay["suburban"].remote_file.patches["patches/pve-http-server.patch"]
}

moved {
  from = module.overlay["suburban"].remote_file.files["patches/pve-manager-acme.patch"]
  to   = module.overlay["suburban"].remote_file.patches["patches/pve-manager-acme.patch"]
}

moved {
  from = module.overlay["suburban"].remote_file.files["patches/pve-manager.patch"]
  to   = module.overlay["suburban"].remote_file.patches["patches/pve-manager.patch"]
}

moved {
  from = module.overlay["suburban"].remote_file.files["patches/qemu-server.patch"]
  to   = module.overlay["suburban"].remote_file.patches["patches/qemu-server.patch"]
}
