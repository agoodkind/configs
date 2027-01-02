# This file defines Proxmox pools, user ACLs, and scoped tokens that proxmox/access/r640 manages on hypervisor r640.

locals {
  pools = {
    kubernetes = {
      comment = "Kubernetes cluster virtual machines"
    }
    storage = {
      comment = "Object and block storage guests"
    }
    control-plane = {
      comment = "Infrastructure control-plane guests"
    }
    monitoring = {
      comment = "Observability and monitoring guests"
    }
  }

  user_acls = {
    root_pve_admin = {
      path      = "/"
      role_id   = "PVEAdmin"
      propagate = true
    }
    root_vm_admin = {
      path      = "/"
      role_id   = "PVEVMAdmin"
      propagate = true
    }
    root_sriov = {
      path      = "/"
      role_id   = "ScopedSRIOV"
      propagate = true
    }
    pci_mapping = {
      path      = "/mapping/pci"
      role_id   = "ScopedPCIMapping"
      propagate = true
    }
    node_sriov = {
      path      = "/nodes/r640"
      role_id   = "ScopedSRIOV"
      propagate = false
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
    node_acme_cert = {
      path      = "/nodes/r640"
      role_id   = "ScopedAcmeCertificate"
      propagate = true
    }
  }

  tokens = {
    host = {
      comment       = "Host administration token for r640"
      item_title    = "opentofu-host-token"
      token_version = 1
      acls = {
        root_pve_admin = {
          path      = "/"
          role_id   = "PVEAdmin"
          propagate = true
        }
      }
    }
    acme = {
      comment       = "ACME certificate management token for r640"
      item_title    = "opentofu-acme-token"
      token_version = 1
      acls = {
        node_acme_cert = {
          path      = "/nodes/r640"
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
    sriov = {
      comment       = "SR-IOV and PCI mapping token for r640"
      item_title    = "opentofu-sriov-token"
      token_version = 1
      acls = {
        root_auditor = {
          path      = "/"
          role_id   = "PVEAuditor"
          propagate = true
        }
        node_sriov = {
          path      = "/nodes/r640"
          role_id   = "ScopedSRIOV"
          propagate = false
        }
        pci_mapping = {
          path      = "/mapping/pci"
          role_id   = "ScopedPCIMapping"
          propagate = true
        }
      }
    }
    pool-kubernetes = {
      comment       = "Pool token for kubernetes guests on r640"
      item_title    = "opentofu-pool-kubernetes-token"
      token_version = 1
      acls = {
        pool_vm_admin = {
          path      = "/pool/kubernetes"
          role_id   = "PVEVMAdmin"
          propagate = true
        }
        pool_guest_exec = {
          path      = "/pool/kubernetes"
          role_id   = "ScopedGuestExec"
          propagate = true
        }
      }
    }
    pool-storage = {
      comment       = "Pool token for storage guests on r640"
      item_title    = "opentofu-pool-storage-token"
      token_version = 1
      acls = {
        pool_vm_admin = {
          path      = "/pool/storage"
          role_id   = "PVEVMAdmin"
          propagate = true
        }
        pool_guest_exec = {
          path      = "/pool/storage"
          role_id   = "ScopedGuestExec"
          propagate = true
        }
        pool_container_features = {
          path      = "/pool/storage"
          role_id   = "ScopedContainerFeatures"
          propagate = true
        }
      }
    }
    pool-control-plane = {
      comment       = "Pool token for control-plane guests on r640"
      item_title    = "opentofu-pool-control-plane-token"
      token_version = 1
      acls = {
        pool_vm_admin = {
          path      = "/pool/control-plane"
          role_id   = "PVEVMAdmin"
          propagate = true
        }
        pool_guest_exec = {
          path      = "/pool/control-plane"
          role_id   = "ScopedGuestExec"
          propagate = true
        }
      }
    }
    pool-monitoring = {
      comment       = "Pool token for monitoring guests on r640"
      item_title    = "opentofu-pool-monitoring-token"
      token_version = 1
      acls = {
        pool_vm_admin = {
          path      = "/pool/monitoring"
          role_id   = "PVEVMAdmin"
          propagate = true
        }
        pool_guest_exec = {
          path      = "/pool/monitoring"
          role_id   = "ScopedGuestExec"
          propagate = true
        }
      }
    }
  }
}
