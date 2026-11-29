resource "proxmox_hardware_mapping_dir" "kafka" {
  name = "tack-kafka"
  map = [{
    node = module.vault_network.node.name
    path = "/mnt/pve/storage/tack/kafka"
  }]
}

resource "pveguest_file" "kafka_mount" {
  node = local.audit_worker.node
  vmid = local.audit_worker.vmid
  kind = "qemu"
  path = "/etc/systemd/system/srv-tack-kafka.mount"
  content = join("\n", [
    "[Unit]",
    "Description=Mount the Tack Kafka data directory",
    "Before=k3s-agent.service",
    "",
    "[Mount]",
    "What=${proxmox_hardware_mapping_dir.kafka.name}",
    "Where=/srv/tack/kafka",
    "Type=virtiofs",
    "",
    "[Install]",
    "WantedBy=multi-user.target",
    "",
  ])
}

resource "pveguest_systemd_unit" "kafka_mount" {
  node             = local.audit_worker.node
  vmid             = local.audit_worker.vmid
  kind             = "qemu"
  name             = basename(pveguest_file.kafka_mount.path)
  enabled          = true
  active           = true
  remove_on_delete = true
  restart_on       = { unit = pveguest_file.kafka_mount.write_id }
}
