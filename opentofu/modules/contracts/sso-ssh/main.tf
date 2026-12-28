# This file defines Cloudflare Zero Trust Gateway SSH CA public key constant that hypervisor and guest modules consume.

locals {
  gateway_ssh_ca_public_key = "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBPxKCZVDJHyffRzK9S+1ih3egJCx+WmT00kYbBhvnu7PMC7r1MLrc+GA+TpDOWfeBE/cgxfXNqQZHCosWY4RoM8= open-ssh-ca@cloudflareaccess.org"
}

output "gateway_ssh_ca_public_key" {
  value = local.gateway_ssh_ca_public_key
}
