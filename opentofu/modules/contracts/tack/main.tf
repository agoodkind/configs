# This file defines Tack Cloudflare tunnel names and domain alias zone IDs that Cloudflare workspaces share.

output "k3s_tunnel_names" {
  value = {
    prod = "tack-k3s"
  }
}

output "domain_aliases" {
  value = {
    "get-tack.com"    = "cfff9eaba9a95c6b6375be80bb88a31c"
    "tack.so"         = "ab327a658a8a5c849315a2833c6ae007"
    "tack.technology" = "6b20dd82026942a481429af4447d75f2"
  }
}
