variable "vault_tack_audit_consumer_dsn" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "vault_tack_audit_signing_key" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "vault_tack_audit_reader_dsn" {
  type      = string
  sensitive = true
  ephemeral = true
}

locals {
  audit_ledger_hosts = [for hostname, address in module.configuration.tack_k3s_application.ledger_hosts : {
    ip = address, hostnames = [hostname]
  }]
  audit_files = {
    writer  = { path = "/var/lib/tack/audit/writer.dsn", version = 1 }
    signing = { path = "/var/lib/tack/audit/signing.pem", version = 1 }
    fdb = {
      path    = "/var/lib/tack/audit/fdb.cluster"
      version = module.configuration.tack_k3s_application.secret_versions.fdb_bootstrap
    }
  }
  audit_secrets = {
    writer  = var.vault_tack_audit_consumer_dsn
    signing = var.vault_tack_audit_signing_key
    fdb     = var.vault_tack_k3s_fdb_bootstrap
  }
}

resource "pveguest_file" "audit_secret" {
  for_each           = local.audit_files
  node               = local.audit_worker.node
  vmid               = local.audit_worker.vmid
  kind               = "qemu"
  path               = each.value.path
  mode               = "0600"
  content_wo         = "${chomp(local.audit_secrets[each.key])}\n"
  content_wo_version = each.value.version
}

resource "pveguest_file" "audit_ledger_ca" {
  node    = local.audit_worker.node
  vmid    = local.audit_worker.vmid
  kind    = "qemu"
  path    = "/etc/tack/ledger-certs/ca.crt"
  content = file("${path.module}/files/prod-ledger-ca.crt")
}
