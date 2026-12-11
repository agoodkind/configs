terraform {
  required_version = ">= 1.11"
}

output "value" { value = {
  "hostname"     = "poweredge.management.collingwood.goodkind.io"
  "ipv4"         = "10.230.0.254"
  "ipv6"         = "3d06:bad:b01:300::254"
  "ssh_host_key" = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPme8UjWhfJqn2jH0stziVfH9RgtRTEgf6kfd9AEMG4W"
} }
