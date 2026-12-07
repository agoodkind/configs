locals {
  initial_server_key = coalesce(var.initial_server, sort(keys(var.servers))[0])
  initial_server     = var.servers[local.initial_server_key]
  initial_endpoint   = "https://[${local.initial_server.address}]:6443"

  dual_stack   = var.cluster_network.ipv4_pod_cidr != null
  cluster_cidr = local.dual_stack ? "${var.cluster_network.pod_cidr},${var.cluster_network.ipv4_pod_cidr}" : var.cluster_network.pod_cidr
  service_cidr = local.dual_stack ? "${var.cluster_network.service_cidr},${var.cluster_network.ipv4_service_cidr}" : var.cluster_network.service_cidr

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
      { for key, value in { "node-ip" = guest.address } : key => value if !local.dual_stack },
      {
        "secrets-encryption"    = true
        "node-name"             = guest.hostname
        "advertise-address"     = guest.address
        "bind-address"          = "::"
        "tls-san"               = [guest.hostname, guest.address]
        "cluster-cidr"          = local.cluster_cidr
        "service-cidr"          = local.service_cidr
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
      address      = guest.address
      guest        = guest
      config_yaml  = yamlencode(local.cluster_configurations[name])
      token_prefix = name == local.initial_server_key ? "" : "K10${var.ca_hash}::server:"
    }
  }

  snapshot_servers   = var.snapshots_enabled ? local.servers : {}
  dual_stack_servers = local.dual_stack ? local.servers : {}

  server_restart_on = {
    for name, server in local.servers : name => merge(
      {
        binary               = module.runtime[name].binary_write_id
        configuration        = pveguest_file.configuration[name].write_id
        server_token         = pveguest_file.server_token[name].write_id
        snapshot_credentials = try(pveguest_file.snapshot_credentials[name].write_id, "disabled")
        registry             = module.runtime[name].registry_write_id
        service              = pveguest_file.service[name].write_id
      },
      local.dual_stack ? {
        node_ip_script = pveguest_file.node_ip_script[name].write_id
        node_ip_dropin = pveguest_file.node_ip_dropin[name].write_id
      } : {},
    )
  }
}
