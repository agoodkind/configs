# This file defines storage units that Suburban QA uses to isolate container writes from databases.

locals {
  runtime_server = local.k3s_servers.tack-qa-k3s-3
  runtime_units = toset([
    "k3s-containerd-filesystem.service",
    "var-lib-rancher-k3s-agent-containerd.mount",
    "k3s.service.d/containerd.conf",
  ])
}

resource "pveguest_file" "runtime_unit" {
  for_each = local.runtime_units
  node     = local.runtime_server.node
  vmid     = local.runtime_server.vmid
  kind     = local.runtime_server.kind
  path     = "/etc/systemd/system/${each.key}"
  content  = file("${path.module}/files/${each.value}")
}
