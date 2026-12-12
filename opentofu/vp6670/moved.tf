# This file defines temporary state address moves that vp6670 uses to preserve existing overlay script and patch file resources.

moved {
  from = module.overlay.remote_file.files["pve-overlay"]
  to   = module.overlay.remote_file.script
}

moved {
  from = module.overlay.remote_file.files["patches/pve-access-control.patch"]
  to   = module.overlay.remote_file.patches["patches/pve-access-control.patch"]
}

moved {
  from = module.overlay.remote_file.files["patches/pve-container.patch"]
  to   = module.overlay.remote_file.patches["patches/pve-container.patch"]
}

moved {
  from = module.overlay.remote_file.files["patches/pve-http-server.patch"]
  to   = module.overlay.remote_file.patches["patches/pve-http-server.patch"]
}

moved {
  from = module.overlay.remote_file.files["patches/pve-manager-acme.patch"]
  to   = module.overlay.remote_file.patches["patches/pve-manager-acme.patch"]
}

moved {
  from = module.overlay.remote_file.files["patches/pve-manager.patch"]
  to   = module.overlay.remote_file.patches["patches/pve-manager.patch"]
}

moved {
  from = module.overlay.remote_file.files["patches/qemu-server.patch"]
  to   = module.overlay.remote_file.patches["patches/qemu-server.patch"]
}
