resource "pveguest_file" "audit_reader_dsn" {
  node               = module.tack_k3s.node
  vmid               = module.tack_k3s.vmid
  kind               = "qemu"
  path               = "/var/lib/tack/audit-ops/reader.dsn"
  mode               = "0600"
  content_wo         = "${chomp(var.vault_tack_audit_reader_dsn)}\n"
  content_wo_version = 1
}

variable "vault_tack_search_maintenance_password" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "search_maintenance_username" {
  type = string
}

resource "pveguest_file" "search_maintenance_password" {
  node               = module.tack_k3s.node
  vmid               = module.tack_k3s.vmid
  kind               = "qemu"
  path               = "/var/lib/tack/release/OPENSEARCH_MAINTENANCE_PASSWORD"
  mode               = "0600"
  content_wo         = "${chomp(var.vault_tack_search_maintenance_password)}\n"
  content_wo_version = 1
}
