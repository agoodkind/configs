# This file defines literal virtual machine and base configuration settings that vp6670-infra passes to guest modules.

locals {
  lookup_default            = ""
  shared_cloud_image_id     = "local:import/debian-13-generic-amd64-20261103-2651.qcow2"
  vm_datastore_id           = "local-lvm"
  vm_image_datastore        = "local"
  vm_snippet_datastore      = "local"
  vm_snippet_dir            = "/var/lib/vz/snippets"
  vm_snippet_id_format      = "%s:snippets/%s"
  vm_cloud_image            = null
  vm_public_keys            = []
  vm_packages               = ["qemu-guest-agent", "curl", "iptables", "conntrack", "perl"]
  base_public_keys          = []
  base_authorized_keys      = []
  base_restricted_keys      = []
  base_wait_online          = null
  base_timezone             = "America/Los_Angeles"
  base_mail_local_recipient = "alex@goodkind.io"
  base_password_version     = 1
  base_updater_run          = true
  base_updater_delay        = 300
  empty_data_disks          = {}
  vm_data_disks = [
    {
      vmid         = 130
      interface    = "scsi1"
      datastore_id = "local-lvm"
      size_gib     = 20
      serial       = "vm130-storage"
      backup       = true
      replicate    = false
    },
  ]
}
