# This file defines a cloudflared connector that terrakube/prod uses to connect Terrakube to Cloudflare.

module "cloudflared" {
  source = "../../modules/platform/cloudflared"

  guest = {
    node        = local.terrakube.node
    vmid        = local.terrakube.vmid
    dns_servers = local.host.dns_servers
  }
  tunnel_id        = module.contracts.terrakube_tunnel_names.prod
  token            = trimspace(ephemeral.onepassword_item.cloudflared_tunnel_token.password)
  token_version    = 1
  connector_count  = 1
  namespace        = local.namespace
  connector_prefix = "cloudflared"
  manifest_prefix  = "terrakube-cloudflared"
  revision_label   = "terrakube-revision"
  image            = local.images.cloudflared

  depends_on = [pveguest_file.namespace]
}
