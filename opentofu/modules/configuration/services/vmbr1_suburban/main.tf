terraform {
  required_version = ">= 1.11"
}

output "value" { value = {
  "ipv4" = "10.240.200.1"
  "ipv6" = "3d06:bad:b01:200::1"
} }
