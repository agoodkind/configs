# This file defines image checksums, data disks, and guest preparation constants that r640 uses to provision virtual machines and containers.

locals {
  debian_cloud_image_file_name = "debian-13-generic-amd64-20261103-2651.qcow2"
  debian_cloud_image_url       = "https://cloud.debian.org/images/cloud/trixie/20261103-2651/debian-13-generic-amd64-20261103-2651.qcow2"
  debian_cloud_image_sha512    = "1207e6e3efaff8ee77ab7a32c156a3eea6a9e53f94cfc48efbd1f49ba554ca36ac62ab27395aa813a1775a8c0a393b1a1ce5377d9e5670f6113e3110c57fee4b"

  debian_lxc_template_file_name = "debian-13-standard_13.6-1_amd64.tar.zst"
  debian_lxc_template_url       = "https://download.proxmox.com/images/system/debian-13-standard_13.6-1_amd64.tar.zst"
  debian_lxc_template_sha512    = "4c0c27ca6ceab5ef0b84db57825a00f26157ef1854bafe97297813e1cbe8ecb8cc9c453cab6b3b0efe1ba193a50c47ece1e41d950e411b8730b835b71e9e754b"

  empty_data_disks                         = {}
  lookup_default                           = null
  vm_cloud_image                           = null
  vm_snippet_dir                           = "/var/lib/vz/snippets"
  vm_snippet_id_format                     = "%s:snippets/%s"
  vm_packages                              = ["qemu-guest-agent", "curl", "iptables", "conntrack", "perl"]
  guest_public_keys                        = []
  guest_authorized_key_lines               = []
  guest_restricted_key_lines               = []
  guest_networkd_wait_online_enabled       = false
  guest_timezone                           = "America/Los_Angeles"
  mail_relay_password_version              = 1
  scripts_updater_activation_run           = true
  scripts_updater_randomized_delay_seconds = 300

  vm_data_disks = [
    {
      vmid         = 141
      interface    = "scsi1"
      datastore_id = "ssd-warm"
      size_gib     = 300
      serial       = "vm141-warm"
      backup       = true
      replicate    = false
    },
    {
      vmid         = 141
      interface    = "scsi2"
      datastore_id = "nvme-hot"
      size_gib     = 90
      serial       = "vm141-hot"
      backup       = false
      replicate    = false
    },
    {
      vmid         = 142
      interface    = "scsi1"
      datastore_id = "ssd-warm"
      size_gib     = 300
      serial       = "vm142-warm"
      backup       = true
      replicate    = false
    },
    {
      vmid         = 142
      interface    = "scsi2"
      datastore_id = "nvme-hot"
      size_gib     = 90
      serial       = "vm142-hot"
      backup       = false
      replicate    = false
    },
    {
      vmid         = 143
      interface    = "scsi1"
      datastore_id = "ssd-warm"
      size_gib     = 300
      serial       = "vm143-warm"
      backup       = true
      replicate    = false
    },
    {
      vmid         = 143
      interface    = "scsi2"
      datastore_id = "nvme-hot"
      size_gib     = 90
      serial       = "vm143-hot"
      backup       = false
      replicate    = false
    },
    {
      vmid         = 144
      interface    = "scsi1"
      datastore_id = "ssd-warm"
      size_gib     = 40
      serial       = "vm144-meta"
      backup       = true
      replicate    = false
    },
    {
      vmid         = 144
      interface    = "scsi2"
      datastore_id = "hdd-cold"
      size_gib     = 8000
      serial       = "vm144-cold"
      backup       = false
      replicate    = false
    },
    {
      vmid         = 145
      interface    = "scsi1"
      datastore_id = "ssd-warm"
      size_gib     = 40
      serial       = "vm145-meta"
      backup       = true
      replicate    = false
    },
    {
      vmid         = 145
      interface    = "scsi2"
      datastore_id = "hdd-cold"
      size_gib     = 8000
      serial       = "vm145-cold"
      backup       = false
      replicate    = false
    },
  ]
}
