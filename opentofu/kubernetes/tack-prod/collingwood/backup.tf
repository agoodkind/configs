# This file defines a checkpoint monitor that production Tack uses to detect stalled TiDB backups and stale operator reports.

locals {
  monitor_name      = "tidb-backup-watch"
  monitor_namespace = "tack"
  monitor_backup    = "log-tack-tidb"
  monitor_timer     = "${local.monitor_name}.timer"
  monitor_directory = "/etc/${local.monitor_name}"
  monitor_recipient = "alex@goodkind.io"
  monitor_endpoint  = "/apis/pingcap.com/v1alpha1/namespaces/${local.monitor_namespace}/backups/${local.monitor_backup}"
  monitor_files = {
    script = {
      path    = "${local.monitor_directory}/check.sh"
      content = file("${path.module}/backup/check.sh")
    }
    backup = {
      path    = "${local.monitor_directory}/backup.jq"
      content = file("${path.module}/backup/backup.jq")
    }
    stores = {
      path    = "${local.monitor_directory}/stores.jq"
      content = file("${path.module}/backup/stores.jq")
    }
    ca = {
      path    = "${local.monitor_directory}/ca.crt"
      content = local.monitor_ca
    }
    service = {
      path = "/etc/systemd/system/${local.monitor_name}.service"
      content = templatefile("${path.module}/backup/watch.service.tftpl", {
        directory = local.monitor_directory
        name      = local.monitor_name
        api       = local.monitor_api
        recipient = local.monitor_recipient
      })
    }
    timer = {
      path    = "/etc/systemd/system/${local.monitor_timer}"
      content = file("${path.module}/backup/watch.timer")
    }
  }
}

resource "kubernetes_service_account_v1" "monitor" {
  metadata {
    name      = local.monitor_name
    namespace = local.monitor_namespace
  }

  automount_service_account_token = false
  depends_on                      = [module.tack_cluster]
}

resource "kubernetes_role_v1" "monitor" {
  metadata {
    name      = local.monitor_name
    namespace = local.monitor_namespace
  }

  rule {
    api_groups     = ["pingcap.com"]
    resources      = ["backups"]
    resource_names = [local.monitor_backup]
    verbs          = ["get"]
  }

  depends_on = [module.tack_cluster]
}

resource "kubernetes_role_binding_v1" "monitor" {
  metadata {
    name      = local.monitor_name
    namespace = local.monitor_namespace
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = one(kubernetes_role_v1.monitor.metadata).name
  }

  subject {
    kind      = "ServiceAccount"
    name      = one(kubernetes_service_account_v1.monitor.metadata).name
    namespace = local.monitor_namespace
  }
}

resource "kubernetes_secret_v1" "monitor" {
  metadata {
    name      = local.monitor_name
    namespace = local.monitor_namespace
    annotations = {
      "kubernetes.io/service-account.name" = one(kubernetes_service_account_v1.monitor.metadata).name
    }
  }

  type                           = "kubernetes.io/service-account-token"
  wait_for_service_account_token = true
}

resource "pveguest_file" "monitor_header" {
  provider           = pveguest.storage
  node               = local.seaweedfs.node
  vmid               = local.seaweedfs.vmid
  kind               = local.seaweedfs.kind
  path               = "${local.monitor_directory}/authorization"
  mode               = "0600"
  content_wo         = "Authorization: Bearer ${kubernetes_secret_v1.monitor.data.token}"
  content_wo_version = 1

  lifecycle {
    replace_triggered_by = [kubernetes_secret_v1.monitor]
  }
}

resource "pveguest_file" "monitor" {
  provider = pveguest.storage
  for_each = local.monitor_files

  node    = local.seaweedfs.node
  vmid    = local.seaweedfs.vmid
  kind    = local.seaweedfs.kind
  path    = each.value.path
  content = each.value.content
  mode    = "0644"
}

resource "pveguest_systemd_unit" "monitor" {
  provider = pveguest.storage
  node     = local.seaweedfs.node
  vmid     = local.seaweedfs.vmid
  kind     = local.seaweedfs.kind

  name       = local.monitor_timer
  enabled    = true
  active     = true
  restart_on = local.monitor_writes

  depends_on = [
    kubernetes_role_binding_v1.monitor,
    pveguest_file.monitor_header,
  ]
}
