# A zero count retires Cloudflare Pages while OpenTofu still has both providers it needs to release apt.goodkind.io.

locals {
  pages_deployments = 0
  hostname          = "apt.goodkind.io"
  project_name      = "goodkind-apt"
  production_branch = "main"
  dns_record_type   = "CNAME"
  dns_ttl           = 1
  dns_proxied       = true
}

resource "cloudflare_pages_project" "goodkind_apt" {
  count    = local.pages_deployments
  provider = cloudflare.pages

  account_id        = local.cloudflare_account_id
  name              = local.project_name
  production_branch = local.production_branch
}

resource "cloudflare_pages_domain" "goodkind_apt" {
  count    = local.pages_deployments
  provider = cloudflare.pages

  account_id   = local.cloudflare_account_id
  project_name = one(cloudflare_pages_project.goodkind_apt[*].name)
  name         = local.hostname
}

resource "cloudflare_dns_record" "goodkind_apt" {
  count    = local.pages_deployments
  provider = cloudflare.dns

  zone_id = local.cloudflare_zone_id
  name    = local.hostname
  type    = local.dns_record_type
  content = one(cloudflare_pages_project.goodkind_apt[*].subdomain)
  ttl     = local.dns_ttl
  proxied = local.dns_proxied
}
