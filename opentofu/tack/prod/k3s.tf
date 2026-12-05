# Provision production Tack Kubernetes servers.

locals {
  k3s_initial_server = module.configuration.tack_k3s.guest.service_key
  k3s_servers        = module.configuration.k3s_servers
}

locals {
  # Record VM 124's verified server CA hash after its bootstrap apply.
  k3s_server_ca_hash = ""

  k3s_deployment = {
    stopped_guest_ids = var.stopped_guest_ids
    server_ca_hash    = local.k3s_server_ca_hash
  }
  k3s_credentials = {
    server_token = var.tack_prod_k3s_server_token
    registry = {
      username = module.configuration.vm_recipe.registry_username
      token    = var.tack_prod_ghcr_pull_token
    }
    snapshot = {
      access_key = trimspace(var.vault_seaweedfs_s3_access_key)
      secret_key = trimspace(var.vault_seaweedfs_s3_secret_key)
    }
  }
}

module "k3s_vp6670" {
  source       = "../../modules/tack/proxmox-installation"
  providers    = { proxmox = proxmox, pveguest = pveguest }
  installation = "vp6670"
  deployment   = local.k3s_deployment
  credentials  = local.k3s_credentials
}

locals {
  provisioned_servers = module.k3s_vp6670.servers
}

locals {
  ledger_connection = module.configuration.tack_k3s_application.ledger_connection
  ledger_addresses = format(
    "%s:%d/%s?sslmode=%s&sslrootcert=%s",
    local.ledger_connection.host,
    local.ledger_connection.port,
    local.ledger_connection.database,
    local.ledger_connection.ssl_mode,
    local.ledger_connection.root_certificate,
  )
}

module "tack_application" {
  for_each             = local.k3s_servers
  source               = "../../modules/tack/application"
  guest                = local.provisioned_servers[each.key].guest
  identity             = module.configuration.application_identity
  application_replicas = module.configuration.application_replicas
  application_strategy = module.configuration.application_strategy
  application = {
    image         = local.server_image
    environment   = module.configuration.tack_k3s_application.environment
    ledger_hosts  = module.configuration.tack_k3s_application.ledger_hosts
    ledger_ca_pem = file("${path.module}/files/prod-ledger-ca.crt")
  }
  application_secret_versions = module.configuration.tack_k3s_application.secret_versions
  application_secrets = {
    database_url       = "postgres://${local.ledger_connection.app_username}:${urlencode(var.tack_prod_app_password)}@${local.ledger_addresses}"
    audit_operator_dsn = "postgres://${local.ledger_connection.audit_operator_username}:${urlencode(var.tack_prod_audit_operator_password)}@${local.ledger_addresses}"
    search_password    = var.tack_prod_search_password
    search_cursor_key  = var.tack_prod_search_cursor_key
    search_ca          = var.tack_prod_search_ca
    fdb_bootstrap      = var.tack_prod_k3s_fdb_bootstrap
  }

  depends_on = [module.k3s_vp6670, pveguest_systemd_unit.k3s_kafka_listener, pveguest_systemd_unit.search_firewall]
}

# Write each VM's Kubernetes Node manifest on its assigned peer.
resource "pveguest_file" "server_membership" {
  for_each = { for key, server in local.k3s_servers : key => server if server.peer != null }
  node     = local.k3s_servers[each.value.peer].node
  vmid     = local.provisioned_servers[each.value.peer].vmid
  kind     = "qemu"
  path     = "/var/lib/rancher/k3s/server/manifests/member-${each.value.vmid}.yaml"
  content = templatefile("${path.module}/files/k3s-member.yaml.tftpl", {
    node_name = local.provisioned_servers[each.key].node_name
  })
}

output "tack_k3s" {
  description = "Production k3s VM identity, addresses, and nonsecret cluster configuration."
  value = {
    vmid     = local.provisioned_servers[local.k3s_initial_server].vmid
    node     = module.configuration.tack_k3s.guest.node
    hostname = module.configuration.tack_k3s.guest.hostname
    ipv6     = module.configuration.tack_k3s.guest.ipv6
    cluster  = local.provisioned_servers[local.k3s_initial_server].cluster
  }
}
