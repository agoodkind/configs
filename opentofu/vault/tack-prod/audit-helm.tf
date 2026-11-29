locals {
  audit_chart = "${path.module}/../../../tack/charts/audit"
  release_checks = {
    offsets = ["audit", "consumer-offsets"]
    dlq     = ["audit", "dlq", "inspect"]
    search  = ["search", "verify"]
  }
}

resource "helm_release" "audit" {
  name          = "tack-audit"
  namespace     = local.audit_namespace
  chart         = local.audit_chart
  wait          = true
  wait_for_jobs = true
  timeout       = 600
  lint          = true
  values = [yamlencode({
    credential_revision = sha256(jsonencode([
      pveguest_file.audit_reader_dsn.write_id,
      pveguest_file.search_maintenance_password.write_id,
    ]))
    chart_revision = sha256(join("", [for path in sort(tolist(fileset(local.audit_chart, "**"))) : filesha256("${local.audit_chart}/${path}")]))
    kafka = {
      image       = module.configuration.kafka_image
      placement   = local.audit_placement
      application = module.configuration.application_identity.name
    }
    consumer = {
      image        = "ghcr.io/agoodkind/tack-audit-consumer@${local.tack_release.consumer_digest}"
      placement    = local.audit_placement
      aliases      = local.audit_ledger_hosts
      brokers      = module.configuration.tack_k3s_application.environment.AUDIT_KAFKA_BROKERS
      signing_host = local.audit_worker.hostname
      credentials  = dirname(pveguest_file.audit_secret["writer"].path)
      certificate  = dirname(pveguest_file.audit_ledger_ca.path)
      revision     = sha256(jsonencode([for entry in pveguest_file.audit_secret : entry.write_id]))
    }
    checks = [for name, arguments in local.release_checks : {
      name                 = "tack-check-${name}"
      image                = local.server_image
      server               = module.tack_k3s.hostname
      aliases              = local.audit_ledger_hosts
      brokers              = module.configuration.tack_k3s_application.environment.AUDIT_KAFKA_BROKERS
      reader               = pveguest_file.audit_reader_dsn.path
      maintenance_password = pveguest_file.search_maintenance_password.path
      arguments            = concat(["ops"], arguments, module.tack_release.operator_arguments)
      environment = {
        OPENSEARCH_ENDPOINT                  = module.configuration.tack_k3s_application.environment.OPENSEARCH_ENDPOINT
        OPENSEARCH_USERNAME                  = module.configuration.tack_k3s_application.environment.OPENSEARCH_USERNAME
        OPENSEARCH_PASSWORD_FILE             = "/search/OPENSEARCH_PASSWORD"
        OPENSEARCH_CURSOR_KEY_FILE           = "/search/OPENSEARCH_CURSOR_KEY"
        OPENSEARCH_CA                        = "/etc/tack/runtime/search-ca.crt"
        OPENSEARCH_MAINTENANCE_USERNAME      = var.search_maintenance_username
        OPENSEARCH_MAINTENANCE_PASSWORD_FILE = "/credentials/search-maintenance"
      }
    }]
  })]
  depends_on = [module.tack_application, pveguest_systemd_unit.kafka_mount]
}
