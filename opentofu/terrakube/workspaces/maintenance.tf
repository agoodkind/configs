# Terrakube uses these workspace roles to identify changes that can interrupt its own jobs.
locals {
  maintenance_mode     = "enforce"
  maintenance_template = "${path.module}/files/maintenance.sh.tftpl"
  maintenance_roles = {
    vp6670                       = "the infrastructure hypervisor"
    vp6670-infra                 = "the infrastructure virtual machines"
    proxmox-access-vp6670        = "hypervisor access"
    kubernetes-infra-collingwood = "the infrastructure cluster"
    secrets-service              = "OpenBao"
    secrets-config               = "workspace credentials"
    terrakube-service            = "Terrakube and its database"
    terrakube-workspaces         = "Terrakube scheduling"
  }
  maintenance_guests = {
    "129" = "the Kubernetes control plane"
    "130" = "Terrakube and its database"
    "131" = "the Terrakube executors"
  }
}
