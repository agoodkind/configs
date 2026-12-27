# This file defines literal constants that platform/cloudflared uses to assemble cloudflared Deployment manifests.

locals {
  image                       = var.image
  primary_connector_key       = "a"
  dual_connector_count        = 2
  connector_ports             = { a = 2000, b = 2001 }
  connector_name_format       = "%s-%s"
  metrics_address_format      = "[::1]:%d"
  part_of_label_key           = "app.kubernetes.io/part-of"
  zone_topology_key           = "topology.kubernetes.io/zone"
  host_topology_key           = "kubernetes.io/hostname"
  zone_anti_affinity_weight   = 100
  host_anti_affinity_weight   = 50
  host_network_enabled        = true
  dns_policy                  = "ClusterFirstWithHostNet"
  automount_token_enabled     = false
  pod_uid_gid                 = 65532
  run_as_non_root             = true
  container_name              = "cloudflared"
  args_before_metrics         = ["tunnel", "--no-autoupdate", "--edge-ip-version", "auto", "--protocol", "auto", "--metrics"]
  args_after_metrics          = ["run", "--token-file", "/etc/cloudflared/token"]
  allow_privilege_escalation  = false
  read_only_root_filesystem   = true
  dropped_capabilities        = ["ALL"]
  probe_host                  = "::1"
  probe_path                  = "/ready"
  probe_timeout_seconds       = 2
  startup_period_seconds      = 5
  startup_failure_threshold   = 30
  readiness_period_seconds    = 5
  readiness_failure_threshold = 3
  liveness_period_seconds     = 10
  liveness_failure_threshold  = 6
  token_volume_name           = "token"
  token_mount_path            = "/etc/cloudflared"
  token_mount_read_only       = true
  token_secret_mode           = 288
  revision_prefix_start       = 0
  revision_prefix_length      = 40
  deployment_api_version      = "apps/v1"
  deployment_kind             = "Deployment"
  deployment_replicas         = 1
  deployment_strategy_type    = "RollingUpdate"
  deployment_max_surge        = 0
  deployment_max_unavailable  = 1
}
