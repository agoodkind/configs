# This file defines Cloudflare Zero Trust WARP split tunnel routes and managed network settings that shared/cloudflare-zero-trust passes to module.cloudflare.

locals {
  tack_static_route_label        = "tack-tmp-statics"
  suburban_ipv6_description      = "Suburban IPv6"
  suburban_ipv4_description      = "Suburban IPv4"
  warp_device_cidr               = "100.96.0.0/12"
  warp_device_description        = "WARP device addresses"
  warp_access_host               = "*.cloudflareaccess.com"
  berylax_beacon_sockaddr_format = "%s:%d"
  berylax_beacon_port            = 443
  berylax_beacon_sha256          = "23a17d915ce0e1fa3eb5b1271c136c2bd3e00bd5d4d9cf079b60a99a956024fc"
}
