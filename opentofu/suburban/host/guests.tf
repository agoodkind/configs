# This file defines guest provisioning constants that suburban/host uses to create and configure Suburban guests.

locals {
  debian_cloud_image_file_name             = "debian-13-generic-amd64-20261103-2651.qcow2"
  debian_cloud_image_url                   = "https://cloud.debian.org/images/cloud/trixie/20261103-2651/debian-13-generic-amd64-20261103-2651.qcow2"
  debian_cloud_image_sha512                = "1207e6e3efaff8ee77ab7a32c156a3eea6a9e53f94cfc48efbd1f49ba554ca36ac62ab27395aa813a1775a8c0a393b1a1ce5377d9e5670f6113e3110c57fee4b"
  lxc_template_file_id                     = "local:vztmpl/debian-13-standard_13.1-2_amd64.tar.zst"
  vm_cloud_image                           = null
  vm_network_data_file_id                  = null
  vm_pci_mapping                           = null
  vm_packages                              = ["qemu-guest-agent", "curl", "iptables", "conntrack"]
  guest_public_keys                        = []
  guest_authorized_key_lines               = []
  guest_restricted_key_lines               = []
  guest_networkd_wait_online_enabled       = false
  guest_timezone                           = "America/Los_Angeles"
  mail_relay_password_version              = 1
  scripts_updater_activation_run           = true
  scripts_updater_randomized_delay_seconds = 300
}
