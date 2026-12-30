# This file installs OpenTelemetry Collector contrib Debian package and systemd unit that Proxmox host workspaces use to export host metrics over IPv6 OTLP.

terraform {
  required_providers {
    linux = {
      source  = "registry.tf.infra.goodkind.io/goodkind/linux"
      version = ">= 1.3.5"
    }
  }
}

variable "host_name" {
  description = "Short hostname reported as host.name on exported metrics."
  type        = string
}

variable "site" {
  description = "Site label reported as homelab.site on exported metrics."
  type        = string
}

variable "otlp_endpoint" {
  description = "Host and port of OTLP gRPC ingest endpoint."
  type        = string
  default     = "otel.vmnet.collingwood.goodkind.io:4317"
}

variable "collection_interval" {
  description = "Scrape interval for hostmetrics receiver."
  type        = string
  default     = "30s"
}

locals {
  otelcol_version         = "v0.167.0"
  otelcol_sha256          = "2e4ef4cf8de3249834de36409ea2b58b0acc77910630a1bbc6a60f89ef92f943"
  otelcol_version_prefix  = "v"
  otelcol_url_format      = "https://github.com/open-telemetry/opentelemetry-collector-releases/releases/download/%s/otelcol-contrib_%s_linux_amd64.deb"
  otelcol_deb_path        = "/var/cache/goodkind/otelcol-contrib.deb"
  otelcol_config_path     = "/etc/otelcol-contrib/config.yaml"
  otelcol_unit_name       = "otelcol-contrib.service"
  otelcol_file_mode       = "0644"
  otelcol_file_owner      = "root"
  otelcol_create_parents  = true
  otelcol_install_command = "dpkg -i /var/cache/goodkind/otelcol-contrib.deb"
}

resource "linux_download" "otelcol" {
  url            = local.otelcol_deb_url
  sha256         = local.otelcol_sha256
  path           = local.otelcol_deb_path
  mode           = local.otelcol_file_mode
  create_parents = local.otelcol_create_parents
}

resource "linux_command" "otelcol" {
  create   = local.otelcol_install_command
  update   = local.otelcol_install_command
  triggers = local.otelcol_install_triggers

  depends_on = [linux_download.otelcol]
}

resource "linux_file" "config" {
  path  = local.otelcol_config_path
  mode  = local.otelcol_file_mode
  owner = local.otelcol_file_owner
  group = local.otelcol_file_owner
  content = templatefile("${path.module}/files/config.yaml.tftpl", {
    host_name           = var.host_name
    site                = var.site
    otlp_endpoint       = var.otlp_endpoint
    collection_interval = var.collection_interval
  })

  depends_on = [linux_command.otelcol]
}

resource "linux_systemd_unit" "otelcol" {
  name              = local.otelcol_unit_name
  daemon_reload     = true
  enabled           = true
  active            = true
  revert_on_destroy = true
  triggers          = local.otelcol_unit_triggers

  depends_on = [linux_file.config]
}
