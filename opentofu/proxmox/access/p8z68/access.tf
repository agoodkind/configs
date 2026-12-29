# This file defines Proxmox pools, user ACLs, and scoped tokens that proxmox/access/p8z68 manages on hypervisor p8z68.

locals {
  pools = {
    kubernetes = {
      comment = "Kubernetes cluster virtual machines"
    }
    storage = {
      comment = "Object and block storage guests"
    }
  }

  pool_memberships = {
    seaweedfs_qa = {
      pool_id = "storage"
      vm_id   = 218
    }
    storage_qa_k3s_1 = {
      pool_id = "storage"
      vm_id   = 228
    }
    tack_qa_k3s_1 = {
      pool_id = "kubernetes"
      vm_id   = 225
    }
    tack_qa_k3s_2 = {
      pool_id = "kubernetes"
      vm_id   = 226
    }
    tack_qa_k3s_3 = {
      pool_id = "kubernetes"
      vm_id   = 227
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
    root_host_artifacts = {
      path      = "/"
      role_id   = "ScopedHostArtifacts"
      propagate = true
    }
    root_host_network = {
      path      = "/"
      role_id   = "ScopedHostNetwork"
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

  tokens = {
    host = {
      comment       = "Host administration token for p8z68"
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
        root_host_artifacts = {
          path      = "/"
          role_id   = "ScopedHostArtifacts"
          propagate = true
        }
        root_host_network = {
          path      = "/"
          role_id   = "ScopedHostNetwork"
          propagate = true
        }
      }
    }
    acme = {
      comment       = "ACME certificate management token for p8z68"
      item_title    = "opentofu-acme-token"
      token_version = 1
      acls = {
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
      }
    }
    pool-kubernetes = {
      comment       = "Pool token for kubernetes guests on p8z68"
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
      comment       = "Pool token for storage guests on p8z68"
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
  }
}
