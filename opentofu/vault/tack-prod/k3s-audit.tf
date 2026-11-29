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

resource "pveguest_file" "audit_manifest" {
  node = module.tack_k3s.node
  vmid = module.tack_k3s.vmid
  kind = "qemu"
  path = "/var/lib/rancher/k3s/server/manifests/tack-audit-consumer.yaml"
  content = templatefile("${path.module}/files/audit-consumer.yaml.tftpl", {
    namespace    = local.audit_namespace
    image        = "ghcr.io/agoodkind/tack-audit-consumer@${local.tack_release.consumer_digest}"
    placement    = local.audit_placement
    aliases      = local.audit_ledger_hosts
    brokers      = module.configuration.tack_k3s_application.environment.AUDIT_KAFKA_BROKERS
    signing_host = local.audit_worker.hostname
    credentials  = dirname(pveguest_file.audit_secret["writer"].path)
    certificate  = dirname(pveguest_file.audit_ledger_ca.path)
    revision     = sha256(jsonencode([for entry in pveguest_file.audit_secret : entry.write_id]))
  })
  depends_on = [pveguest_file.kafka_manifest]
}
