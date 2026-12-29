locals {
  initial_server_key = coalesce(var.initial_server, sort(keys(var.servers))[0])
  initial_server     = var.servers[local.initial_server_key]
  initial_endpoint   = "https://[${local.initial_server.address}]:6443"

  ipv4_node_cidrs = compact([try(var.cluster_network.ipv4.node_cidr, local.null_value)])

  cluster_cidr = join(local.cidr_separator, compact([
    var.cluster_network.pod_cidr,
    try(var.cluster_network.ipv4.pod_cidr, local.null_value),
  ]))

  service_cidr = join(local.cidr_separator, compact([
    var.cluster_network.service_cidr,
    try(var.cluster_network.ipv4.service_cidr, local.null_value),
  ]))

  node_ips = {
    for name, guest in merge(var.servers, var.agents) : name => join(
      local.cidr_separator,
      concat(
        [guest.address],
        [for cidr in local.ipv4_node_cidrs : cidrhost(cidr, guest.vmid)],
      ),
    )
  }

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

  oidc_apiserver_args = {
    for oidc in compact([try(var.oidc.issuer_url, local.null_value)]) :
    local.kube_apiserver_arg_key => [
      format(local.oidc_issuer_arg_format, var.oidc.issuer_url),
      format(local.oidc_client_id_arg_format, var.oidc.client_id),
      format(local.oidc_username_arg_format, var.oidc.username_claim),
      format(local.oidc_groups_arg_format, var.oidc.groups_claim),
    ]
  }

  cluster_configurations = {
    for name, guest in var.servers : name => merge(
      { for key, value in { "cluster-init" = true } : key => value if name == local.initial_server_key },
      { for key, value in { "server" = local.initial_endpoint } : key => value if name != local.initial_server_key },
      {
        (local.node_ip_key)     = lookup(local.node_ips, name, guest.address)
        "secrets-encryption"    = true
        "node-name"             = guest.hostname
        "advertise-address"     = guest.address
        "bind-address"          = "::"
        "tls-san"               = distinct(concat([guest.hostname, guest.address], var.tls_sans))
        "cluster-cidr"          = local.cluster_cidr
        "service-cidr"          = local.service_cidr
        "cluster-dns"           = var.cluster_network.dns_address
        "flannel-ipv6-masq"     = true
        (local.disable_key)     = lookup(local.k3s_disabled_by_servicelb, tostring(var.enable_servicelb), local.k3s_disabled_by_servicelb.false)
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
      {
        for key, value in { (local.node_taint_key) = local.control_plane_taints } : key => value
        if var.taint_control_plane && length(var.agents) > local.zero_count
      },
      local.oidc_apiserver_args,
    )
  }

  agent_ca_prefixes = {
    for hash in compact([var.ca_hash]) :
    local.server_key => format(local.ca_token_prefix_format, hash)
  }

  agent_token_prefix = lookup(local.agent_ca_prefixes, local.server_key, local.empty_token_prefix)

  agent_configurations = {
    for name, guest in var.agents : name => merge(
      {
        (local.node_ip_key)    = lookup(local.node_ips, name, guest.address)
        (local.server_key)     = local.initial_endpoint
        (local.node_name_key)  = guest.hostname
        (local.token_file_key) = local.agent_token_path
      },
      {
        for key, values in {
          (local.node_label_key) = guest.node_labels
          (local.node_taint_key) = guest.node_taints
        } : key => values if length(values) > local.zero_count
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

  agents = {
    for name, guest in var.agents : name => {
      node         = guest.node
      vmid         = guest.vmid
      guest        = guest
      config_yaml  = lookup(local.encoded_agent_configurations, name, local.empty_token_prefix)
      token_prefix = local.agent_token_prefix
    }
  }

  encoded_agent_configurations = {
    for name, config in local.agent_configurations :
    name => yamlencode(config)
  }

  snapshot_servers = var.snapshots_enabled ? local.servers : {}
}

module "agent_runtime" {
  source                       = "../k3s-runtime"
  for_each                     = local.agents
  guest                        = each.value.guest
  k3s_artifact                 = var.k3s_artifact
  registry_credentials         = var.registry_credentials
  registry_credentials_version = var.registry_credentials_version

  depends_on = [pveguest_systemd_unit.agent_disable_server]
}
