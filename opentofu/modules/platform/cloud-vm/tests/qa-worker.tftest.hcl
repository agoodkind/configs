mock_provider "proxmox" {
  mock_resource "proxmox_virtual_environment_file" {
    defaults = { id = "local:snippets/worker-cloud-init.yaml" }
  }
  mock_resource "proxmox_virtual_environment_vm" {
    defaults = { id = "229" }
  }
}

run "boot_qa_worker_on_existing_bridge" {
  command = plan

  variables {
    guest = {
      node              = "suburban"
      node_name         = "hypervisor"
      vmid              = 229
      hostname          = "worker.example.test"
      service_key       = "worker"
      bridge            = "vmnet"
      mac_address       = "02:00:00:00:02:29"
      ipv4_cidr         = "10.240.5.11/24"
      ipv4_gateway      = "10.240.5.254"
      ipv6_cidr         = "3d06:bad:b01:210::229/64"
      ipv6_gateway      = "3d06:bad:b01:210::254"
      dns_servers       = ["2001:db8::53"]
      datastore_id      = "local-zfs"
      image_datastore   = "local"
      snippet_datastore = "local"
    }
    cloud_image           = null
    shared_cloud_image_id = "local:import/debian.qcow2"
    smbios_family         = "k3s-worker"
    vm_capacity           = { cores = 4, memory_mib = 8192, disk_gib = 40 }
    tags                  = []
    initialization        = { public_keys = [], packages = ["qemu-guest-agent"], filename_prefix = "worker" }
  }

  assert {
    condition = (
      proxmox_virtual_environment_vm.server.vm_id == 229 &&
      one(proxmox_virtual_environment_vm.server.cpu).cores == 4 &&
      one(proxmox_virtual_environment_vm.server.memory).dedicated == 8192 &&
      one(proxmox_virtual_environment_vm.server.disk).size == 40 &&
      length(proxmox_download_file.cloud_image) == 0
    )
    error_message = "Provision QA VM229 with four cores, 8 GiB RAM, and a 40 GiB disk from the existing image."
  }

  assert {
    condition = (
      one(proxmox_virtual_environment_vm.server.network_device).bridge == "vmnet" &&
      length(proxmox_virtual_environment_vm.server.hostpci) == 0 &&
      one(proxmox_virtual_environment_vm.server.initialization).ip_config[0].ipv4[0].address == "10.240.5.11/24" &&
      one(proxmox_virtual_environment_vm.server.initialization).ip_config[0].ipv6[0].address == "3d06:bad:b01:210::229/64"
    )
    error_message = "Configure the QA worker's declared addresses on the existing Suburban bridge."
  }
}
