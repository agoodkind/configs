# This file defines Proxmox user ACLs and scoped tokens that proxmox/access/xr11 manages on hypervisor xr11.

locals {
  user_acls = {
    root_pve_admin = {
      path      = "/"
      role_id   = "PVEAdmin"
      propagate = true
    }
    root_guest_exec = {
      path      = "/"
      role_id   = "ScopedGuestExec"
      propagate = true
    }
    root_container_features = {
      path      = "/"
      role_id   = "ScopedContainerFeatures"
      propagate = true
    }
    root_vsock = {
      path      = "/"
      role_id   = "ScopedVsock"
      propagate = true
    }
    root_acme_cert = {
      path      = "/"
      role_id   = "ScopedAcmeCertificate"
      propagate = true
    }
    acme_account = {
      path      = "/acme/accounts/default"
      role_id   = "ScopedAcmeAccount"
      propagate = true
    }
    acme_plugin = {
      path      = "/acme/plugins/cf"
      role_id   = "ScopedAcmePlugin"
      propagate = true
    }
    node_dns = {
      path      = "/nodes/xr11"
      role_id   = "ScopedDNS"
      propagate = false
    }
    node_acme_cert = {
      path      = "/nodes/xr11"
      role_id   = "ScopedAcmeCertificate"
      propagate = true
    }
    node_host_artifacts = {
      path      = "/nodes/xr11"
      role_id   = "ScopedHostArtifacts"
      propagate = true
    }
    eth_ens1f1 = {
      path      = "/nodes/xr11/network/ens1f1"
      role_id   = "ScopedEthernet"
      propagate = false
    }
  }

  tokens = {
    host = {
      comment       = "Host administration token for xr11"
      item_title    = "opentofu-host-token"
      token_version = 1
      acls = {
        root_pve_admin = {
          path      = "/"
          role_id   = "PVEAdmin"
          propagate = true
        }
        root_guest_exec = {
          path      = "/"
          role_id   = "ScopedGuestExec"
          propagate = true
        }
        root_container_features = {
          path      = "/"
          role_id   = "ScopedContainerFeatures"
          propagate = true
        }
        root_vsock = {
          path      = "/"
          role_id   = "ScopedVsock"
          propagate = true
        }
        node_dns = {
          path      = "/nodes/xr11"
          role_id   = "ScopedDNS"
          propagate = false
        }
        node_host_artifacts = {
          path      = "/nodes/xr11"
          role_id   = "ScopedHostArtifacts"
          propagate = true
        }
        eth_ens1f1 = {
          path      = "/nodes/xr11/network/ens1f1"
          role_id   = "ScopedEthernet"
          propagate = false
        }
      }
    }
    acme = {
      comment       = "ACME certificate management token for xr11"
      item_title    = "opentofu-acme-token"
      token_version = 1
      acls = {
        node_acme_cert = {
          path      = "/nodes/xr11"
          role_id   = "ScopedAcmeCertificate"
          propagate = true
        }
        acme_account = {
          path      = "/acme/accounts/default"
          role_id   = "ScopedAcmeAccount"
          propagate = true
        }
        acme_plugin = {
          path      = "/acme/plugins/cf"
          role_id   = "ScopedAcmePlugin"
          propagate = true
        }
      }
    }
  }
}
