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
}

resource "tailscale_acl" "sites" {
  acl                  = local.rendered_policy_json
  reset_acl_on_destroy = false
}
