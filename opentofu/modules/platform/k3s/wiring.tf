locals {
  initial_server_key = coalesce(var.initial_server, sort(keys(var.servers))[0])
  initial_server     = var.servers[local.initial_server_key]
  initial_endpoint   = "https://[${local.initial_server.address}]:6443"

  snapshot_configuration = {
    "etcd-snapshot-compress"      = true
    "etcd-snapshot-schedule-cron" = "0 */12 * * *"
    "etcd-snapshot-retention"     = 5
    "etcd-s3"                     = true
    "etcd-s3-endpoint"            = try(var.snapshot.endpoint, null)
    "etcd-s3-insecure"            = try(var.snapshot.insecure, null)
    "etcd-s3-bucket"              = try(var.snapshot.bucket, null)
    "etcd-s3-folder"              = try(var.snapshot.folder, null)
    "etcd-s3-retention"           = 5
    "etcd-s3-bucket-lookup-type"  = "path"
    "etcd-s3-region"              = try(var.snapshot.region, null)
  }

  cluster_configurations = {
    for name, guest in var.servers : name => merge(
      { for key, value in { "cluster-init" = true } : key => value if name == local.initial_server_key },
      { for key, value in { "server" = local.initial_endpoint } : key => value if name != local.initial_server_key },
      {
        "secrets-encryption"    = true
        "node-name"             = guest.hostname
        "node-ip"               = guest.address
        "advertise-address"     = guest.address
        "bind-address"          = "::"
        "tls-san"               = [guest.hostname, guest.address]
        "cluster-cidr"          = var.cluster_network.pod_cidr
        "service-cidr"          = var.cluster_network.service_cidr
        "cluster-dns"           = var.cluster_network.dns_address
        "flannel-ipv6-masq"     = true
        "disable"               = ["traefik", "servicelb"]
        "token-file"            = "/etc/rancher/k3s/server-token"
        "write-kubeconfig-mode" = "0600"
      },
      {
        for key, value in local.snapshot_configuration : key => value
        if var.snapshots_enabled && value != null
      },
      {
        for key, value in { "etcd-disable-snapshots" = true } : key => value
        if !var.snapshots_enabled
      },
    )
  }

  servers = {
    for name, guest in var.servers : name => {
      node         = guest.node
      vmid         = guest.vmid
      guest        = guest
      config_yaml  = yamlencode(local.cluster_configurations[name])
      token_prefix = name == local.initial_server_key ? "" : "K10${var.ca_hash}::server:"
    }
  }

  snapshot_servers = var.snapshots_enabled ? local.servers : {}
}
