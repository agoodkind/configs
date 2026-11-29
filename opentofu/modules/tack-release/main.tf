terraform {
  required_providers {
    pveguest = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.3" }
  }
}

variable "node" {
  description = "Provider node key of the guest."
  type        = string
}

variable "vmid" {
  description = "Proxmox ID of the guest."
  type        = number
}

variable "kind" {
  description = "Guest kind."
  type        = string
}

variable "commit" {
  description = "Tack commit with 40 characters used as the image tag."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{40}$", var.commit))
    error_message = "Commit must contain exactly 40 lowercase hexadecimal characters."
  }
}

variable "accountable_email" {
  description = "Email address of the person accountable for the release."
  type        = string
}

variable "configuration_revisions" {
  description = "Changes to these nonsecret Compose configuration values trigger a service update and release checks."
  type        = map(string)
  default     = {}
}

variable "additional_compose_files" {
  description = "Compose files appended after the existing base and override files."
  type        = list(string)
  default     = []
}

locals {
  install_dir        = "/root/tack"
  compose_files      = concat(["docker-compose.yml", "docker-compose.override.yml"], var.additional_compose_files)
  docker             = join(" ", concat(["/usr/bin/docker compose"], [for path in local.compose_files : "-f ${path}"]))
  operator_namespace = "0a6f7572-cafe-dead-beef-000000000004"
  operator_email     = lower(var.accountable_email)
  operator_id        = uuidv5(local.operator_namespace, local.operator_email)
  operator_arguments = [
    "--execute", "--operator-service", "tack-release", "--operator-session", var.commit,
    "--operator-id", local.operator_id, "--operator-email", local.operator_email,
    "--deploy-commit", var.commit,
  ]

  stage_units = {
    "tack-release-pull.service" = {
      description = "Pull the Tack operator image"
      lines = [
        "ExecStart=${local.docker} pull tack-ops",
      ]
    }
  }

  check_units = {
    "tack-release-search-verify.service" = {
      description = "Run ops search verify after the release"
      lines = [
        "ExecStart=${local.docker} run --rm --no-deps tack-ops ops search verify ${join(" ", local.operator_arguments)}",
      ]
    }
  }

  units = merge(local.stage_units, local.check_units)
}

resource "pveguest_file" "unit" {
  for_each = local.units

  node = var.node
  vmid = var.vmid
  kind = var.kind

  path = "/etc/systemd/system/${each.key}"
  content = join("\n", concat([
    "[Unit]",
    "Description=${each.value.description}",
    "After=docker.service",
    "",
    "[Service]",
    "Type=oneshot",
    "RemainAfterExit=yes",
    "WorkingDirectory=${local.install_dir}",
    "TimeoutStartSec=280",
  ], each.value.lines, [""]))
}

resource "pveguest_systemd_unit" "pull" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  name    = "tack-release-pull.service"
  enabled = false
  active  = true

  restart_on = merge(var.configuration_revisions, { unit = pveguest_file.unit["tack-release-pull.service"].write_id })
}

resource "pveguest_systemd_unit" "check" {
  for_each = local.check_units

  node = var.node
  vmid = var.vmid
  kind = var.kind

  name    = each.key
  enabled = false
  active  = true

  restart_on = merge(var.configuration_revisions, { unit = pveguest_file.unit[each.key].write_id })

  depends_on = [pveguest_systemd_unit.pull]
}

output "operator_arguments" { value = local.operator_arguments }
