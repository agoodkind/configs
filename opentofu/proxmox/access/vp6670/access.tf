# This file defines Proxmox pools, user ACLs, and scoped tokens that proxmox/access/vp6670 manages on hypervisor vp6670.

locals {
  guest_vm_ids         = [124, 127, 128, 132]
  guest_vm_path_format = "/vms/%d"
  guest_token_key      = "workload-guests"
  guest_token_item     = "workload_guests/api-token"
  guest_token_comment  = "Manage four existing workload VMs on vp6670"
  guest_token_version  = 1
  guest_propagate      = false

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
    root_sriov = {
      path      = "/"
      role_id   = "ScopedSRIOV"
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
    pci_mapping = {
      path      = "/mapping/pci"
      role_id   = "ScopedPCIMapping"
      propagate = true
    }
    node_access_network = {
      path      = "/nodes/vp6670"
      role_id   = "ScopedAccessNetwork"
      propagate = false
    }
    node_acme_cert = {
      path      = "/nodes/vp6670"
      role_id   = "ScopedAcmeCertificate"
      propagate = false
    }
    node_dns = {
      path      = "/nodes/vp6670"
      role_id   = "ScopedDNS"
      propagate = false
    }
    node_sriov = {
      path      = "/nodes/vp6670"
      role_id   = "ScopedSRIOV"
      propagate = false
    }
    eth_enp2s0f0np0 = {
      path      = "/nodes/vp6670/network/enp2s0f0np0"
      role_id   = "ScopedEthernet"
      propagate = false
    }
    eth_enp2s0f1np1 = {
      path      = "/nodes/vp6670/network/enp2s0f1np1"
      role_id   = "ScopedEthernet"
      propagate = false
    }
    eth_enp4s0 = {
      path      = "/nodes/vp6670/network/enp4s0"
      role_id   = "ScopedEthernet"
      propagate = false
    }
  }

  tokens = {
    host = {
      comment       = "Host administration token for vp6670"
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
        node_access_network = {
          path      = "/nodes/vp6670"
          role_id   = "ScopedAccessNetwork"
          propagate = false
        }
        node_dns = {
          path      = "/nodes/vp6670"
          role_id   = "ScopedDNS"
          propagate = false
        }
        eth_enp2s0f0np0 = {
          path      = "/nodes/vp6670/network/enp2s0f0np0"
          role_id   = "ScopedEthernet"
          propagate = false
        }
        eth_enp2s0f1np1 = {
          path      = "/nodes/vp6670/network/enp2s0f1np1"
          role_id   = "ScopedEthernet"
          propagate = false
        }
        eth_enp4s0 = {
          path      = "/nodes/vp6670/network/enp4s0"
          role_id   = "ScopedEthernet"
          propagate = false
        }
      }
    }
    acme = {
      comment       = "ACME certificate management token for vp6670"
      item_title    = "opentofu-acme-token"
      token_version = 1
      acls = {
        node_acme_cert = {
          path      = "/nodes/vp6670"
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
    sriov = {
      comment       = "SR-IOV and PCI mapping token for vp6670"
      item_title    = "opentofu-sriov-token"
      token_version = 1
      acls = {
        root_auditor = {
          path      = "/"
          role_id   = "PVEAuditor"
          propagate = true
        }
        node_sriov = {
          path      = "/nodes/vp6670"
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
      comment       = "Pool token for kubernetes guests on vp6670"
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
      comment       = "Pool token for storage guests on vp6670"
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
      comment       = "Pool token for control-plane guests on vp6670"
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

resource "proxmox_virtual_environment_role" "workload_guests" {
  role_id = "WorkloadGuest"
  privileges = [
    "VM.Audit",
    "VM.Config.CPU",
    "VM.Config.Memory",
    "VM.Config.Disk",
    "VM.Config.Options",
    "VM.PowerMgmt",
    "VM.Guest.Exec",
    "VM.Guest.FileRead",
    "VM.Guest.FileWrite",
  ]
}
