locals {
  release = {
    commit          = "779e7618fe694a56f4100bacece9c3cb8d646f1f"
    server_digest   = "sha256:96e29f5779dcf796a3ba48ef416686f636cc3b58d1de1a1897ae64a115cfe806"
    consumer_digest = "sha256:b6ae9690989832ec7dae502bcaa13b06a2cdd368b1083c328f4658fdc9fc478b"
    accountable     = "alex@goodkind.io"
  }
  backup_check = {
    commit        = "717ac163a732593411cc7e5bd6000d36e516be61"
    server_digest = "sha256:29417aec682992e674f3f6528c9cee2e54560b697df5893ab809064b1c28095d"
  }
  server_image       = "ghcr.io/agoodkind/tack-server@${local.release.server_digest}"
  backup_check_tag   = "${local.backup_check.commit}@${local.backup_check.server_digest}"
  backup_check_image = "ghcr.io/agoodkind/tack-server:${local.backup_check_tag}"
  release_compose    = [basename(pveguest_file.kafka_compose.path), basename(pveguest_file.release_images.path)]
}

resource "pveguest_file" "release_images" {
  node = local.kafka.node
  vmid = local.kafka.vmid
  kind = local.kafka.kind
  path = "/root/tack/docker-compose.release.yml"
  content = yamlencode({
    services = {
      app            = { image = local.server_image }
      audit-ops      = { image = local.server_image }
      audit-consumer = { image = "ghcr.io/agoodkind/tack-audit-consumer@${local.release.consumer_digest}" }
      tack-ops       = { image = "$${TACK_OPS_IMAGE:-${local.server_image}}" }
    }
  })
}

resource "pveguest_file" "compose_environment" {
  node = local.kafka.node
  vmid = local.kafka.vmid
  kind = local.kafka.kind
  path = "/etc/systemd/system/tack-.service.d/compose.conf"
  content = join("\n", [
    "[Service]",
    "Environment=COMPOSE_FILE=${join(":", concat(["docker-compose.yml", "docker-compose.override.yml"], local.release_compose))}",
    "Environment=TACK_IMAGE_TAG=${local.release.commit}",
    "Environment=OPENSEARCH_ENDPOINT=https://[${local.search.address}]:9200",
    "",
  ])
}

module "tack_release" {
  source = "../../modules/tack-release"

  node                     = local.kafka.node
  vmid                     = local.kafka.vmid
  kind                     = local.kafka.kind
  additional_compose_files = local.release_compose
  configuration_revisions = {
    environment = pveguest_file.compose_environment.write_id
    images      = pveguest_file.release_images.write_id
  }
  commit            = local.release.commit
  accountable_email = local.release.accountable

  depends_on = [pveguest_systemd_unit.kafka_listener, pveguest_systemd_unit.backup_check_pull]
}

resource "pveguest_file" "backup_check_image" {
  node = local.kafka.node
  vmid = local.kafka.vmid
  kind = local.kafka.kind
  path = "/etc/systemd/system/tack-backup-staleness.service.d/image.conf"
  content = join("\n", [
    "[Service]",
    "Environment=TACK_IMAGE_TAG=${local.backup_check_tag}",
    "Environment=TACK_OPS_IMAGE=${local.backup_check_image}",
    "",
  ])
}

resource "pveguest_file" "backup_check_pull_unit" {
  node = local.kafka.node
  vmid = local.kafka.vmid
  kind = local.kafka.kind
  path = "/etc/systemd/system/tack-backup-check-pull.service"
  content = join("\n", [
    "[Unit]",
    "Description=Pull the Tack backup checker image",
    "After=docker.service",
    "Requires=docker.service",
    "",
    "[Service]",
    "Type=oneshot",
    "RemainAfterExit=yes",
    "TimeoutStartSec=280",
    "ExecStart=/usr/bin/docker pull ${local.backup_check_image}",
    "",
  ])
}

resource "pveguest_systemd_unit" "backup_check_pull" {
  node    = local.kafka.node
  vmid    = local.kafka.vmid
  kind    = local.kafka.kind
  name    = "tack-backup-check-pull.service"
  enabled = false
  active  = true
  restart_on = {
    image = pveguest_file.backup_check_image.write_id
    unit  = pveguest_file.backup_check_pull_unit.write_id
  }
  depends_on = [pveguest_file.compose_environment]
}
