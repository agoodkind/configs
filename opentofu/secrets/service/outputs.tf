# This file exports critical OpenBao service resources that Terrakube OPA policies inspect on secrets/service.

output "maintenance_critical_resources" {
  description = "Critical OpenBao Helm release, unseal secret, audit rotation, and Cloudflare Tunnel resources."
  value = {
    maintenance_class = "service_restart"
    instance_prefixes = []
  }

  depends_on = [
    helm_release.secrets,
    module.cloudflared,
    cloudflare_zero_trust_tunnel_cloudflared.secrets,
    cloudflare_zero_trust_tunnel_cloudflared_config.secrets,
    cloudflare_certificate_pack.secrets,
    cloudflare_dns_record.secrets,
  ]
}
