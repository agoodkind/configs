# This file defines QA SeaweedFS S3 backup endpoint details that Tack workspaces use without importing host inventory.

variable "vmnet_domain" {
  type = string
}

output "hostname" {
  value = "seaweedfs-qa.${var.vmnet_domain}"
}

output "endpoint" {
  value = "http://seaweedfs-qa.${var.vmnet_domain}:8333"
}

output "bucket" {
  value = "tack-backups"
}

output "region" {
  value = "us-east-1"
}
