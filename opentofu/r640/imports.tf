# This file imports existing Proxmox directory and ZFS storage entries that r640 adopts into OpenTofu state.

import {
  to = proxmox_storage_directory.local
  id = "local"
}

import {
  to = proxmox_storage_zfspool.tier["nvme_hot"]
  id = "nvme-hot"
}

import {
  to = proxmox_storage_zfspool.tier["ssd_warm"]
  id = "ssd-warm"
}

import {
  to = proxmox_storage_zfspool.tier["hdd_cold"]
  id = "hdd-cold"
}
