locals {
  docker_subnet          = "3d06:bad:b01:0:7ac::/96"
  kafka_address          = cidrhost(local.docker_subnet, 4)
  audit_consumer_address = cidrhost(local.docker_subnet, 5)
}

resource "pveguest_download" "compose" {
  node   = local.kafka.node
  vmid   = local.kafka.vmid
  kind   = local.kafka.kind
  url    = "https://raw.githubusercontent.com/agoodkind/tack/7a8489d9e5b3e43f602bccd3927f11d9d2c7be14/docker-compose.yml"
  sha256 = "72b546aa941f9bd169d8aa5195055e1ac7ce8daffca7d848b4d5aa38eb08985a"
  fetch  = "controller"
  path   = "/root/tack/docker-compose.yml"
}

resource "pveguest_file" "kafka_compose" {
  node = local.kafka.node
  vmid = local.kafka.vmid
  kind = local.kafka.kind
  path = "/root/tack/docker-compose.k3s-kafka.yml"
  content = templatefile("${path.module}/files/k3s-kafka.compose.yml.tftpl", {
    subnet           = local.docker_subnet
    dynamic_range    = cidrsubnet(local.docker_subnet, 1, 1)
    kafka_address    = local.kafka_address
    consumer_address = local.audit_consumer_address
  })
}

resource "pveguest_file" "kafka_unit" {
  node    = local.kafka.node
  vmid    = local.kafka.vmid
  kind    = local.kafka.kind
  path    = "/etc/systemd/system/tack-k3s-kafka-listener.service"
  content = file("${path.module}/../../modules/tack/application/files/tack-k3s-kafka-listener.service")
}

resource "pveguest_systemd_unit" "kafka_listener" {
  node    = local.kafka.node
  vmid    = local.kafka.vmid
  kind    = local.kafka.kind
  name    = "tack-k3s-kafka-listener.service"
  enabled = true
  active  = true
  restart_on = {
    compose = pveguest_download.compose.write_id
    overlay = pveguest_file.kafka_compose.write_id
    unit    = pveguest_file.kafka_unit.write_id
  }
}

resource "pveguest_file" "ndppd_config" {
  node = local.kafka.node
  vmid = local.kafka.vmid
  kind = local.kafka.kind
  path = "/etc/ndppd.conf"
  content = templatefile("${path.module}/../../modules/docker-guest/files/ndppd.conf.tftpl", {
    interface = "eth0"
    prefix    = local.docker_subnet
    method    = "static"
  })
}

resource "pveguest_file" "ndppd_unit" {
  node    = local.kafka.node
  vmid    = local.kafka.vmid
  kind    = local.kafka.kind
  path    = "/etc/systemd/system/ndppd.service"
  content = file("${path.module}/../../modules/docker-guest/files/ndppd.service")
}

resource "pveguest_systemd_unit" "ndppd" {
  node    = local.kafka.node
  vmid    = local.kafka.vmid
  kind    = local.kafka.kind
  name    = "ndppd.service"
  enabled = true
  active  = true
  restart_on = {
    config = pveguest_file.ndppd_config.write_id
    unit   = pveguest_file.ndppd_unit.write_id
  }
}
