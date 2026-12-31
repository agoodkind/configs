# This file defines Tailscale policy constants and ACL resources that shared/tailscale applies to keep personal devices isolated from site routes.

locals {
  router_tag                = "tag:site-router"
  path_join_format          = "%s/%s"
  policy_template_path      = "files/policy.json.tftpl"
  member_autogroup          = "autogroup:member"
  self_autogroup            = "autogroup:self"
  ssh_users                 = ["autogroup:nonroot", "root"]
  suburban_management_ports = ["tcp:22", "tcp:8006"]
  suburban_vmnet_ports      = ["tcp:6443"]
  monitoring_otel_host_id   = "146"
  monitoring_host_cidr_fmt  = "%s::%s/128"
  monitoring_otlp_ports     = ["tcp:4317", "tcp:14317"]
  monitoring_syslog_ports   = ["tcp:4317", "tcp:5514", "udp:5514", "tcp:14317", "tcp:6514"]
}

resource "tailscale_acl" "sites" {
  acl                  = local.rendered_policy_json
  reset_acl_on_destroy = false
}
