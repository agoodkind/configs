# This file exports critical Terrakube runtime resources that Terrakube OPA policies inspect on terrakube/service.

output "maintenance_critical_resources" {
  description = "Critical Terrakube Helm release, Postgres, Dex, nginx proxy, secrets, and Cloudflare Tunnel resources."
  value = {
    maintenance_class = "service_restart"
    instance_prefixes = []
  }

  depends_on = [
    helm_release.terrakube,
    kubernetes_stateful_set_v1.postgres,
    kubernetes_service_v1.postgres,
    kubernetes_config_map_v1.postgres_init,
    kubernetes_deployment_v1.dex,
    kubernetes_service_v1.dex,
    kubernetes_deployment_v1.proxy,
    kubernetes_service_v1.proxy,
    kubernetes_config_map_v1.proxy,
    kubernetes_secret_v1.terrakube,
    kubernetes_secret_v1.mcp,
    module.cloudflared_connector,
    cloudflare_zero_trust_tunnel_cloudflared.terrakube,
    cloudflare_zero_trust_tunnel_cloudflared_config.terrakube,
    cloudflare_certificate_pack.terrakube,
    cloudflare_dns_record.terrakube_api,
    cloudflare_dns_record.terrakube_dashboard,
    cloudflare_dns_record.terrakube_hooks,
    cloudflare_dns_record.terrakube_registry,
  ]
}
