resource "pveguest_file" "audit_reader_dsn" {
  node               = module.tack_k3s.node
  vmid               = module.tack_k3s.vmid
  kind               = "qemu"
  path               = "/var/lib/tack/audit-ops/reader.dsn"
  mode               = "0600"
  content_wo         = "${chomp(var.vault_tack_audit_reader_dsn)}\n"
  content_wo_version = 1
}

locals {
  audit_checks = {
    offsets = ["consumer-offsets"]
    dlq     = ["dlq", "inspect"]
  }
}

resource "pveguest_file" "audit_check" {
  for_each = local.audit_checks
  node     = module.tack_k3s.node
  vmid     = module.tack_k3s.vmid
  kind     = "qemu"
  path     = "/etc/tack/jobs/audit-${each.key}.yaml"
  content = templatefile("${path.module}/files/audit-check.yaml.tftpl", {
    name      = "audit-${each.key}"
    namespace = local.audit_namespace
    server    = module.tack_k3s.hostname
    image     = local.server_image
    arguments = concat(["ops", "audit"], each.value, module.tack_release.operator_arguments)
    aliases   = local.audit_ledger_hosts
    brokers   = module.configuration.tack_k3s_application.environment.AUDIT_KAFKA_BROKERS
    reader    = pveguest_file.audit_reader_dsn.path
  })
}

resource "pveguest_file" "audit_check_unit" {
  for_each = local.audit_checks
  node     = module.tack_k3s.node
  vmid     = module.tack_k3s.vmid
  kind     = "qemu"
  path     = "/etc/systemd/system/tack-audit-${each.key}.service"
  content = join("\n", [
    "[Unit]",
    "Description=Run the Tack audit ${each.key} release check",
    "After=k3s.service",
    "",
    "[Service]",
    "Type=oneshot",
    "RemainAfterExit=yes",
    "TimeoutStartSec=10min",
    "ExecStart=/usr/local/bin/k3s kubectl -n ${local.audit_namespace} wait --for=create deployment/audit-consumer --timeout=1m",
    "ExecStart=/usr/local/bin/k3s kubectl -n ${local.audit_namespace} rollout status deployment/audit-consumer --timeout=4m",
    "ExecStart=/usr/local/bin/k3s kubectl delete -f ${pveguest_file.audit_check[each.key].path} --ignore-not-found",
    "ExecStart=/usr/local/bin/k3s kubectl create -f ${pveguest_file.audit_check[each.key].path}",
    "ExecStart=/usr/local/bin/k3s kubectl wait -f ${pveguest_file.audit_check[each.key].path} --for=condition=complete --timeout=4m",
    "",
  ])
}

resource "pveguest_systemd_unit" "audit_check" {
  for_each = local.audit_checks
  node     = module.tack_k3s.node
  vmid     = module.tack_k3s.vmid
  kind     = "qemu"
  name     = basename(pveguest_file.audit_check_unit[each.key].path)
  enabled  = false
  active   = true
  restart_on = {
    unit   = pveguest_file.audit_check_unit[each.key].write_id
    job    = pveguest_file.audit_check[each.key].write_id
    reader = pveguest_file.audit_reader_dsn.write_id
  }
  depends_on = [module.tack_application, pveguest_file.audit_manifest]
}
