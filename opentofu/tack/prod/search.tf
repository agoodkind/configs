resource "pveguest_file" "search_firewall" {
  node = local.search.node
  vmid = local.search.vmid
  kind = local.search.kind
  path = "/etc/nftables.d/tack-search.nft"
  content = templatefile("${path.module}/files/search.nft.tftpl", {
    address = local.search.address
    callers = join(", ", concat([local.kafka.address, local.docker_subnet], local.k3s_callers))
  })
  validate = "/usr/sbin/nft --check --file %s"
}

resource "pveguest_file" "nftables" {
  node       = local.search.node
  vmid       = local.search.vmid
  kind       = local.search.kind
  path       = "/etc/nftables.conf"
  mode       = "0755"
  content    = file("${path.module}/files/nftables.conf")
  depends_on = [pveguest_file.search_firewall]
}

resource "pveguest_file" "search_firewall_unit" {
  node    = local.search.node
  vmid    = local.search.vmid
  kind    = local.search.kind
  path    = "/etc/systemd/system/tack-search-firewall.service"
  content = file("${path.module}/files/tack-search-firewall.service")
}

resource "pveguest_systemd_unit" "search_firewall" {
  node    = local.search.node
  vmid    = local.search.vmid
  kind    = local.search.kind
  name    = "tack-search-firewall.service"
  enabled = true
  active  = true
  restart_on = {
    rules  = pveguest_file.search_firewall.write_id
    config = pveguest_file.nftables.write_id
    unit   = pveguest_file.search_firewall_unit.write_id
  }
}
