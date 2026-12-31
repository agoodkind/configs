# This file moves ordinary Terrakube workspaces and variables to temporary legacy addresses so terrakube/workspaces can forget them without destroying live resources.

moved {
  from = terrakube_workspace_vcs.workspace["idrac-proxy-service"]
  to   = terrakube_workspace_vcs.legacy_workspace["idrac-proxy-service"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["idrac-proxy-service"]
  to   = terrakube_workspace_variable.legacy_vault_addr["idrac-proxy-service"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["idrac-proxy-service"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["idrac-proxy-service"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["idrac-proxy-service"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["idrac-proxy-service"]
}

moved {
  from = terrakube_workspace_vcs.workspace["kubernetes-monitoring-collingwood"]
  to   = terrakube_workspace_vcs.legacy_workspace["kubernetes-monitoring-collingwood"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["kubernetes-monitoring-collingwood"]
  to   = terrakube_workspace_variable.legacy_vault_addr["kubernetes-monitoring-collingwood"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["kubernetes-monitoring-collingwood"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["kubernetes-monitoring-collingwood"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["kubernetes-monitoring-collingwood"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["kubernetes-monitoring-collingwood"]
}

moved {
  from = terrakube_workspace_vcs.workspace["kubernetes-storage-collingwood"]
  to   = terrakube_workspace_vcs.legacy_workspace["kubernetes-storage-collingwood"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["kubernetes-storage-collingwood"]
  to   = terrakube_workspace_variable.legacy_vault_addr["kubernetes-storage-collingwood"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["kubernetes-storage-collingwood"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["kubernetes-storage-collingwood"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["kubernetes-storage-collingwood"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["kubernetes-storage-collingwood"]
}

moved {
  from = terrakube_workspace_vcs.workspace["kubernetes-storage-suburban"]
  to   = terrakube_workspace_vcs.legacy_workspace["kubernetes-storage-suburban"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["kubernetes-storage-suburban"]
  to   = terrakube_workspace_variable.legacy_vault_addr["kubernetes-storage-suburban"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["kubernetes-storage-suburban"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["kubernetes-storage-suburban"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["kubernetes-storage-suburban"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["kubernetes-storage-suburban"]
}

moved {
  from = terrakube_workspace_vcs.workspace["kubernetes-tack-prod-collingwood"]
  to   = terrakube_workspace_vcs.legacy_workspace["kubernetes-tack-prod-collingwood"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["kubernetes-tack-prod-collingwood"]
  to   = terrakube_workspace_variable.legacy_vault_addr["kubernetes-tack-prod-collingwood"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["kubernetes-tack-prod-collingwood"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["kubernetes-tack-prod-collingwood"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["kubernetes-tack-prod-collingwood"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["kubernetes-tack-prod-collingwood"]
}

moved {
  from = terrakube_workspace_vcs.workspace["kubernetes-tack-qa-suburban"]
  to   = terrakube_workspace_vcs.legacy_workspace["kubernetes-tack-qa-suburban"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["kubernetes-tack-qa-suburban"]
  to   = terrakube_workspace_variable.legacy_vault_addr["kubernetes-tack-qa-suburban"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["kubernetes-tack-qa-suburban"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["kubernetes-tack-qa-suburban"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["kubernetes-tack-qa-suburban"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["kubernetes-tack-qa-suburban"]
}

moved {
  from = terrakube_workspace_vcs.workspace["monitoring-service"]
  to   = terrakube_workspace_vcs.legacy_workspace["monitoring-service"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["monitoring-service"]
  to   = terrakube_workspace_variable.legacy_vault_addr["monitoring-service"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["monitoring-service"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["monitoring-service"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["monitoring-service"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["monitoring-service"]
}

moved {
  from = terrakube_workspace_vcs.workspace["p8z68"]
  to   = terrakube_workspace_vcs.legacy_workspace["p8z68"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["p8z68"]
  to   = terrakube_workspace_variable.legacy_vault_addr["p8z68"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["p8z68"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["p8z68"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["p8z68"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["p8z68"]
}

moved {
  from = terrakube_workspace_vcs.workspace["proxmox-access-p8z68"]
  to   = terrakube_workspace_vcs.legacy_workspace["proxmox-access-p8z68"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["proxmox-access-p8z68"]
  to   = terrakube_workspace_variable.legacy_vault_addr["proxmox-access-p8z68"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["proxmox-access-p8z68"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["proxmox-access-p8z68"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["proxmox-access-p8z68"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["proxmox-access-p8z68"]
}

moved {
  from = terrakube_workspace_vcs.workspace["proxmox-access-r640"]
  to   = terrakube_workspace_vcs.legacy_workspace["proxmox-access-r640"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["proxmox-access-r640"]
  to   = terrakube_workspace_variable.legacy_vault_addr["proxmox-access-r640"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["proxmox-access-r640"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["proxmox-access-r640"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["proxmox-access-r640"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["proxmox-access-r640"]
}

moved {
  from = terrakube_workspace_vcs.workspace["proxmox-access-xr11"]
  to   = terrakube_workspace_vcs.legacy_workspace["proxmox-access-xr11"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["proxmox-access-xr11"]
  to   = terrakube_workspace_variable.legacy_vault_addr["proxmox-access-xr11"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["proxmox-access-xr11"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["proxmox-access-xr11"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["proxmox-access-xr11"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["proxmox-access-xr11"]
}

moved {
  from = terrakube_workspace_vcs.workspace["r640"]
  to   = terrakube_workspace_vcs.legacy_workspace["r640"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["r640"]
  to   = terrakube_workspace_variable.legacy_vault_addr["r640"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["r640"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["r640"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["r640"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["r640"]
}

moved {
  from = terrakube_workspace_vcs.workspace["seaweedfs-collingwood"]
  to   = terrakube_workspace_vcs.legacy_workspace["seaweedfs-collingwood"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["seaweedfs-collingwood"]
  to   = terrakube_workspace_variable.legacy_vault_addr["seaweedfs-collingwood"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["seaweedfs-collingwood"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["seaweedfs-collingwood"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["seaweedfs-collingwood"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["seaweedfs-collingwood"]
}

moved {
  from = terrakube_workspace_vcs.workspace["seaweedfs-suburban"]
  to   = terrakube_workspace_vcs.legacy_workspace["seaweedfs-suburban"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["seaweedfs-suburban"]
  to   = terrakube_workspace_variable.legacy_vault_addr["seaweedfs-suburban"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["seaweedfs-suburban"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["seaweedfs-suburban"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["seaweedfs-suburban"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["seaweedfs-suburban"]
}

moved {
  from = terrakube_workspace_vcs.workspace["secrets-sso"]
  to   = terrakube_workspace_vcs.legacy_workspace["secrets-sso"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["secrets-sso"]
  to   = terrakube_workspace_variable.legacy_vault_addr["secrets-sso"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["secrets-sso"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["secrets-sso"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["secrets-sso"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["secrets-sso"]
}

moved {
  from = terrakube_workspace_vcs.workspace["shared-apt"]
  to   = terrakube_workspace_vcs.legacy_workspace["shared-apt"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["shared-apt"]
  to   = terrakube_workspace_variable.legacy_vault_addr["shared-apt"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["shared-apt"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["shared-apt"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["shared-apt"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["shared-apt"]
}

moved {
  from = terrakube_workspace_vcs.workspace["shared-cloudflare-dns"]
  to   = terrakube_workspace_vcs.legacy_workspace["shared-cloudflare-dns"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["shared-cloudflare-dns"]
  to   = terrakube_workspace_variable.legacy_vault_addr["shared-cloudflare-dns"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["shared-cloudflare-dns"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["shared-cloudflare-dns"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["shared-cloudflare-dns"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["shared-cloudflare-dns"]
}

moved {
  from = terrakube_workspace_vcs.workspace["shared-cloudflare-r2"]
  to   = terrakube_workspace_vcs.legacy_workspace["shared-cloudflare-r2"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["shared-cloudflare-r2"]
  to   = terrakube_workspace_variable.legacy_vault_addr["shared-cloudflare-r2"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["shared-cloudflare-r2"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["shared-cloudflare-r2"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["shared-cloudflare-r2"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["shared-cloudflare-r2"]
}

moved {
  from = terrakube_workspace_vcs.workspace["shared-cloudflare-tokens"]
  to   = terrakube_workspace_vcs.legacy_workspace["shared-cloudflare-tokens"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["shared-cloudflare-tokens"]
  to   = terrakube_workspace_variable.legacy_vault_addr["shared-cloudflare-tokens"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["shared-cloudflare-tokens"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["shared-cloudflare-tokens"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["shared-cloudflare-tokens"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["shared-cloudflare-tokens"]
}

moved {
  from = terrakube_workspace_vcs.workspace["shared-cloudflare-waf"]
  to   = terrakube_workspace_vcs.legacy_workspace["shared-cloudflare-waf"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["shared-cloudflare-waf"]
  to   = terrakube_workspace_variable.legacy_vault_addr["shared-cloudflare-waf"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["shared-cloudflare-waf"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["shared-cloudflare-waf"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["shared-cloudflare-waf"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["shared-cloudflare-waf"]
}

moved {
  from = terrakube_workspace_vcs.workspace["shared-cloudflare-waf-silver-flare"]
  to   = terrakube_workspace_vcs.legacy_workspace["shared-cloudflare-waf-silver-flare"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["shared-cloudflare-waf-silver-flare"]
  to   = terrakube_workspace_variable.legacy_vault_addr["shared-cloudflare-waf-silver-flare"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["shared-cloudflare-waf-silver-flare"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["shared-cloudflare-waf-silver-flare"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["shared-cloudflare-waf-silver-flare"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["shared-cloudflare-waf-silver-flare"]
}

moved {
  from = terrakube_workspace_vcs.workspace["shared-cloudflare-zero-trust"]
  to   = terrakube_workspace_vcs.legacy_workspace["shared-cloudflare-zero-trust"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["shared-cloudflare-zero-trust"]
  to   = terrakube_workspace_variable.legacy_vault_addr["shared-cloudflare-zero-trust"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["shared-cloudflare-zero-trust"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["shared-cloudflare-zero-trust"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["shared-cloudflare-zero-trust"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["shared-cloudflare-zero-trust"]
}

moved {
  from = terrakube_workspace_vcs.workspace["shared-google-workspace"]
  to   = terrakube_workspace_vcs.legacy_workspace["shared-google-workspace"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["shared-google-workspace"]
  to   = terrakube_workspace_variable.legacy_vault_addr["shared-google-workspace"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["shared-google-workspace"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["shared-google-workspace"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["shared-google-workspace"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["shared-google-workspace"]
}

moved {
  from = terrakube_workspace_vcs.workspace["shared-tailscale"]
  to   = terrakube_workspace_vcs.legacy_workspace["shared-tailscale"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["shared-tailscale"]
  to   = terrakube_workspace_variable.legacy_vault_addr["shared-tailscale"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["shared-tailscale"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["shared-tailscale"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["shared-tailscale"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["shared-tailscale"]
}

moved {
  from = terrakube_workspace_vcs.workspace["tack-prod"]
  to   = terrakube_workspace_vcs.legacy_workspace["tack-prod"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["tack-prod"]
  to   = terrakube_workspace_variable.legacy_vault_addr["tack-prod"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["tack-prod"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["tack-prod"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["tack-prod"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["tack-prod"]
}

moved {
  from = terrakube_workspace_vcs.workspace["tack-qa"]
  to   = terrakube_workspace_vcs.legacy_workspace["tack-qa"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["tack-qa"]
  to   = terrakube_workspace_variable.legacy_vault_addr["tack-qa"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["tack-qa"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["tack-qa"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["tack-qa"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["tack-qa"]
}

moved {
  from = terrakube_workspace_vcs.workspace["xr11"]
  to   = terrakube_workspace_vcs.legacy_workspace["xr11"]
}

moved {
  from = terrakube_workspace_variable.vault_addr["xr11"]
  to   = terrakube_workspace_variable.legacy_vault_addr["xr11"]
}

moved {
  from = terrakube_workspace_variable.vault_role_id["xr11"]
  to   = terrakube_workspace_variable.legacy_vault_role_id["xr11"]
}

moved {
  from = terrakube_workspace_variable.vault_secret_id["xr11"]
  to   = terrakube_workspace_variable.legacy_vault_secret_id["xr11"]
}
