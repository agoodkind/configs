# This file defines Dell iDRAC9 static IPv6 and web server host-header settings managed through Redfish for Collingwood servers.

locals {
  idrac_username              = "root"
  idrac_ssl_insecure          = true
  idrac_endpoint_format       = "https://%s"
  idrac_gateway_format        = "%s::1"
  idrac_host_key_r640         = "r640"
  idrac_host_key_xr11         = "xr11"
  idrac_attr_ipv6_address1    = "IPv6.1.Address1"
  idrac_attr_ipv6_gateway     = "IPv6.1.Gateway"
  idrac_attr_manual_dns_entry = "WebServer.1.ManualDNSEntry"
  idrac_common_attributes = {
    "IPv6.1.Enable"               = "Enabled"
    "IPv6.1.AutoConfig"           = "Disabled"
    "IPv6.1.DNSFromDHCP6"         = "Disabled"
    "IPv6.1.PrefixLength"         = "64"
    "WebServer.1.HostHeaderCheck" = "Enabled"
  }
}

resource "redfish_dell_idrac_attributes" "host" {
  for_each = local.idrac_hosts

  redfish_server {
    redfish_alias = each.key
  }

  attributes = each.value.attributes
}
