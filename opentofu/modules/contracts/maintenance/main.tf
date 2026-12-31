# This file defines protected infrastructure workspaces, core guest IDs, and control workspaces that OpenBao and Terrakube workspaces share.

locals {
  protected_workspaces = {
    vp6670                       = "the infrastructure hypervisor"
    vp6670-infra                 = "the infrastructure virtual machines"
    proxmox-access-vp6670        = "hypervisor access"
    kubernetes-infra-collingwood = "the infrastructure cluster"
    secrets-service              = "OpenBao"
    secrets-config               = "workspace credentials"
    terrakube-service            = "Terrakube and its database"
    terrakube-workspaces         = "Terrakube scheduling"
  }

  protected_guests = {
    "129" = "the Kubernetes control plane"
    "130" = "Terrakube and its database"
    "131" = "the Terrakube executors"
  }

  control_workspaces = [
    "secrets-workspaces",
    "terrakube-deployments",
  ]
}
