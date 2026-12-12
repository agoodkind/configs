# This file derives overlay patch paths, template paths, and base role definitions that overlay resources use to install patches and configure Proxmox permissions.

locals {
  source = "https://raw.githubusercontent.com/agoodkind/proxmox-overlays/${var.commit}"
  script = "/usr/local/sbin/pve-overlay"

  template_directory = "/usr/local/share/pve-overlay/templates"
  template_sources = toset([
    "templates/apt-hook.conf",
    "templates/upgrade-conflict.eml",
  ])

  script_source = "pve-overlay"

  patch_sources = {
    "patches/pve-access-control.patch" = [
      "patches/pve-access-control-10-acme.patch",
      "patches/pve-access-control-20-container-features.patch",
      "patches/pve-access-control-30-vsock.patch",
      "patches/pve-access-control-40-guest-api.patch",
      "patches/pve-access-control-50-bpfdelegate.patch",
      "patches/pve-access-control-60-hostnic.patch",
      "patches/pve-access-control-70-kernel-modules.patch",
      "patches/pve-access-control-80-host-artifacts.patch",
      "patches/pve-access-control-90-sriov.patch",
    ]
    "patches/pve-container.patch" = [
      "patches/pve-container-10-features.patch",
      "patches/pve-container-20-guest-api.patch",
      "patches/pve-container-30-bpfdelegate.patch",
      "patches/pve-container-40-hostnic.patch",
    ]
    "patches/pve-http-server.patch"  = ["patches/pve-http-server.patch"]
    "patches/pve-manager-acme.patch" = ["patches/pve-manager-10-acme.patch"]
    "patches/pve-manager.patch" = [
      "patches/pve-manager-20-kernel-modules.patch",
      "patches/pve-manager-30-host-artifacts.patch",
      "patches/pve-manager-31-host-secrets.patch",
      "patches/pve-manager-32-host-units.patch",
      "patches/pve-manager-33-installed-source.patch",
      "patches/pve-manager-40-sriov.patch",
    ]
    "patches/qemu-server.patch" = [
      "patches/qemu-server-10-vsock.patch",
      "patches/qemu-server-20-guest-api.patch",
      "patches/qemu-server-30-sriov.patch",
    ]
  }

  roles = {
    ScopedGuestExec = {
      path = "/"
      privileges = [
        "VM.Guest.Exec",
        "VM.Guest.FileRead",
        "VM.Guest.FileWrite",
      ]
    }
    ScopedContainerFeatures = {
      path = "/"
      privileges = [
        "VM.Config.Nesting",
        "VM.Config.Keyctl",
      ]
    }
    ScopedVsock = {
      path = "/"
      privileges = [
        "VM.Config.Vsock",
      ]
    }
    ScopedAcmeAccount = {
      path = "/acme/accounts/${var.acme_account}"
      privileges = [
        "Sys.ACME.Account.Audit",
        "Sys.ACME.Account.Create",
        "Sys.ACME.Account.Modify",
        "Sys.ACME.Account.Remove",
      ]
    }
    ScopedAcmePlugin = {
      path = "/acme/plugins/${var.acme_plugin}"
      privileges = [
        "Sys.ACME.Plugin.Audit",
        "Sys.ACME.Plugin.Create",
        "Sys.ACME.Plugin.Modify",
        "Sys.ACME.Plugin.Remove",
        "Sys.ACME.Plugin.Secret.Modify",
      ]
    }
    ScopedAcmeCertificate = {
      path = "/"
      privileges = [
        "Sys.ACME.Certificate.Order",
        "Sys.ACME.Certificate.Renew",
        "Sys.ACME.Certificate.Revoke",
        "Sys.ACME.Config.Audit",
        "Sys.ACME.Config.Account.Modify",
        "Sys.ACME.Config.Domain.Modify",
        "Sys.ACME.Config.Domain.Remove",
      ]
    }
  }
}
