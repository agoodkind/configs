# Declare Proxmox connections, storage, and guest networks for Tack servers.

locals {
  k3s_hosts = {
    for key, settings in yamldecode(file("${path.module}/hosts.yaml")) :
    key => yamldecode(file("${path.module}/${settings}"))
  }
}

output "k3s_hosts" { value = local.k3s_hosts }
