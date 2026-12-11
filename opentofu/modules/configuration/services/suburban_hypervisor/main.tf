terraform {
  required_version = ">= 1.11"
}

output "value" { value = {
  "ipv6"         = "3d06:bad:b01:200::1"
  "ssh_host_key" = "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBDYly+YudbJH20zzDOycUVbN+slPUF1DACTfyId4WZY/NLaYS7eCFB2lsO8KmBvM1swIgeXE8JxR/08dgnYjwqDI8c3h4gtiLTnb4EL3GKwNvGfdiWeybCMn5+zB2V6EQA=="
} }
