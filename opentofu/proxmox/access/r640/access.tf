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
  }

  pool_memberships = {
    seaweedfs_r640 = {
      pool_id = "storage"
      vm_id   = 140
    }
    storage_k3s_1 = {
      pool_id = "storage"
      vm_id   = 144
    }
    storage_k3s_2 = {
      pool_id = "storage"
      vm_id   = 145
    }
    tack_k3s_4 = {
      pool_id = "kubernetes"
      vm_id   = 141
    }
    tack_k3s_5 = {
      pool_id = "kubernetes"
      vm_id   = 142
    }
    tack_k3s_6 = {
      pool_id = "kubernetes"
      vm_id   = 143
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
          propagate = false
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
  }
}
