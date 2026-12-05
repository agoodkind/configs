# PostgreSQL updates Terrakube's password before Kubernetes receives new application
# credentials. A separate administrator login permits updates to an existing database.

locals {
  database = {
    service  = "terrakube-postgres"
    name     = "terrakube"
    user     = "terrakube"
    admin    = "postgres"
    port     = 5432
    loopback = "127.0.0.1"
    address  = cidrhost(module.configuration.k3s_network.service_cidr, 16)
  }
  database_ready_unit = "terrakube-postgres-ready.service"
  database_manifest = templatefile("${path.module}/files/database.yaml.tftpl", {
    database  = local.database
    images    = module.configuration.workload_images
    namespace = local.namespace
  })
}

resource "pveguest_file" "database_secret" {
  node = local.guest.node
  vmid = module.vm.vmid
  kind = module.configuration.network.kind
  path = "${local.manifest_path}/terrakube-postgres-secret.yaml"
  mode = "0600"
  content_wo = templatefile("${path.module}/files/secrets.yaml.tftpl", {
    namespace = local.namespace
    secrets   = { (local.database.service) = { password = local.credentials.postgres_admin_password } }
  })
  # PostgreSQL reads this bootstrap password only when its volume is empty.
  content_wo_version = 1

  depends_on = [pveguest_file.namespace]
}

resource "pveguest_file" "database" {
  node    = local.guest.node
  vmid    = module.vm.vmid
  kind    = module.configuration.network.kind
  path    = "${local.manifest_path}/terrakube-postgres.yaml"
  content = local.database_manifest

  depends_on = [pveguest_file.database_secret]
}

resource "pveguest_file" "database_ready" {
  node = local.guest.node
  vmid = module.vm.vmid
  kind = module.configuration.network.kind
  path = "/etc/systemd/system/${local.database_ready_unit}"
  content = templatefile("${path.module}/files/database-ready.service.tftpl", {
    namespace = local.namespace
    service   = local.database.service
  })
}

resource "pveguest_systemd_unit" "database_ready" {
  node    = local.guest.node
  vmid    = module.vm.vmid
  kind    = module.configuration.network.kind
  name    = local.database_ready_unit
  enabled = false
  active  = true
  restart_on = {
    manifest = pveguest_file.database.write_id
    unit     = pveguest_file.database_ready.write_id
  }
}

# Preserve an existing database address during planning. First creation still waits
# for PostgreSQL readiness before a provider connects.
resource "terraform_data" "database_initialized" {
  input = local.database.address

  depends_on = [pveguest_systemd_unit.database_ready]
}

ephemeral "tunnel_ssh" "database" {
  ssh_host    = split("/", local.guest.ipv6_cidr)[0]
  ssh_user    = "root"
  local_host  = local.database.loopback
  target_host = terraform_data.database_initialized.output
  target_port = local.database.port
}

provider "postgresql" {
  host     = ephemeral.tunnel_ssh.database.local_host
  port     = ephemeral.tunnel_ssh.database.local_port
  database = local.database.admin
  username = local.database.admin
  password = local.credentials.postgres_admin_password
  sslmode  = "disable"
}

resource "postgresql_role" "terrakube" {
  name                = local.database.user
  login               = true
  password_wo         = local.credentials.postgres_password
  password_wo_version = tostring(var.terrakube_credentials_version)

  depends_on = [pveguest_systemd_unit.database_ready]
}

resource "postgresql_database" "terrakube" {
  name  = local.database.name
  owner = postgresql_role.terrakube.name
}
