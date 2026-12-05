# Preserve host resource addresses during VP6670 rename.

moved {
  from = module.overlay["vault"]
  to   = module.overlay
}

moved {
  from = proxmox_acme_account.vault
  to   = proxmox_acme_account.host
}

moved {
  from = proxmox_acme_certificate.vault
  to   = proxmox_acme_certificate.host
}

moved {
  from = proxmox_acme_dns_plugin.vault
  to   = proxmox_acme_dns_plugin.host
}

moved {
  from = proxmox_virtual_environment_dns.vault
  to   = proxmox_virtual_environment_dns.host
}

moved {
  from = pveguest_host_kernel_modules.vault
  to   = pveguest_host_kernel_modules.host
}

moved {
  from = linux_hostname.vault
  to   = linux_hostname.host
}
