# This file defines Cloudflare Pages and DNS resources that shared/apt manages for apt.goodkind.io.

locals {
  zone              = "goodkind.io"
  hostname          = "apt.goodkind.io"
  project_name      = "goodkind-apt"
  production_branch = "main"
  dns_record_type   = "CNAME"
  dns_ttl           = 1
  dns_proxied       = true
}

resource "cloudflare_pages_project" "goodkind_apt" {
  provider = cloudflare.pages

  account_id        = local.cloudflare_account_id
  name              = local.project_name
  production_branch = local.production_branch
}

resource "cloudflare_pages_domain" "goodkind_apt" {
  provider = cloudflare.pages

  account_id   = local.cloudflare_account_id
  project_name = cloudflare_pages_project.goodkind_apt.name
  name         = local.hostname
}

resource "cloudflare_dns_record" "goodkind_apt" {
  provider = cloudflare.dns

  zone_id = local.cloudflare_zone_ids[local.zone]
  name    = local.hostname
  type    = local.dns_record_type
  content = cloudflare_pages_project.goodkind_apt.subdomain
  ttl     = local.dns_ttl
  proxied = local.dns_proxied
}
