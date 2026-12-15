# This file defines one-time state moves into module.workloads for tack/prod.

moved {
  from = kubernetes_secret_v1.tack_app_secrets
  to   = module.workloads.kubernetes_secret_v1.application["app"]
}

moved {
  from = kubernetes_config_map_v1.tack_app_config
  to   = module.workloads.kubernetes_config_map_v1.ledger_ca["tack-app-config"]
}

moved {
  from = helm_release.tack
  to   = module.workloads.helm_release.tack
}

moved {
  from = kubernetes_secret_v1.tack_tidb_backup
  to   = module.workloads.kubernetes_secret_v1.tidb_backup["tack-tidb-backup"]
}

moved {
  from = helm_release.tack_tidb
  to   = module.workloads.helm_release.tidb["tack-tidb"]
}

moved {
  from = helm_release.tack_kafka
  to   = module.workloads.helm_release.kafka["tack-kafka"]
}

moved {
  from = helm_release.tack_foundationdb
  to   = module.workloads.helm_release.foundationdb["tack-foundationdb"]
}
