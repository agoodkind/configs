# This file defines Proxmox pools, user ACLs, and scoped tokens that proxmox/access/vp6670 manages on hypervisor vp6670.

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
    seaweedfs = {
      pool_id = "storage"
      vm_id   = 118
    }
    storage_k3s_3 = {
      pool_id = "storage"
      vm_id   = 132
    }
    tack_k3s_1 = {
      pool_id = "kubernetes"
      vm_id   = 124
    }
    tack_k3s_2 = {
      pool_id = "kubernetes"
      vm_id   = 127
    }
    tack_k3s_3 = {
      pool_id = "kubernetes"
      vm_id   = 128
    }
    infra_k3s_1 = {
      pool_id = "control-plane"
      vm_id   = 129
    }
    infra_k3s_2 = {
      pool_id = "control-plane"
      vm_id   = 130
    }
    infra_k3s_3 = {
      pool_id = "control-plane"
      vm_id   = 131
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
    hostnic_vfct118 = {
      path      = "/hostnic/vfct118"
      role_id   = "ScopedHostNicUse"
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
    eth_enp4s0 = {
      path      = "/nodes/vp6670/network/enp4s0"
      role_id   = "ScopedEthernet"
      propagate = false
    }
    vm118_pve_admin = {
      path      = "/vms/118"
      role_id   = "PVEAdmin"
      propagate = true
    }
    vm118_vm_admin = {
      path      = "/vms/118"
      role_id   = "PVEVMAdmin"
      propagate = true
    }
    vm118_container_features = {
      path      = "/vms/118"
      role_id   = "ScopedContainerFeatures"
      propagate = true
    }
    vm118_guest_exec = {
      path      = "/vms/118"
      role_id   = "ScopedGuestExec"
      propagate = true
    }
    vm118_hostnic = {
      path      = "/vms/118"
      role_id   = "ScopedHostNic"
      propagate = true
    }
    vm118_vsock = {
      path      = "/vms/118"
      role_id   = "ScopedVsock"
      propagate = true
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
        eth_enp4s0 = {
          path      = "/nodes/vp6670/network/enp4s0"
          role_id   = "ScopedEthernet"
          propagate = false
        }
        hostnic_vfct118 = {
          path      = "/hostnic/vfct118"
          role_id   = "ScopedHostNicUse"
          propagate = true
        }
        vm118_pve_admin = {
          path      = "/vms/118"
          role_id   = "PVEAdmin"
          propagate = true
        }
        vm118_vm_admin = {
          path      = "/vms/118"
          role_id   = "PVEVMAdmin"
          propagate = true
        }
        vm118_container_features = {
          path      = "/vms/118"
          role_id   = "ScopedContainerFeatures"
          propagate = true
        }
        vm118_guest_exec = {
          path      = "/vms/118"
          role_id   = "ScopedGuestExec"
          propagate = true
        }
        vm118_hostnic = {
          path      = "/vms/118"
          role_id   = "ScopedHostNic"
          propagate = true
        }
        vm118_vsock = {
          path      = "/vms/118"
          role_id   = "ScopedVsock"
          propagate = true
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
