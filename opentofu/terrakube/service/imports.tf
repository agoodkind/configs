# This file looks up and imports existing Terrakube Cloudflare Tunnel, certificate pack, and DNS records into terrakube/service state during migration from shared Cloudflare workspaces.

data "cloudflare_zero_trust_tunnel_cloudflared" "existing_terrakube" {
  account_id = module.contracts.cloudflare_account_id
  filter = {
    name       = module.terrakube_contracts.tunnel_name
    is_deleted = false
  }
}

data "cloudflare_certificate_packs" "existing_goodkind_io" {
  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  status  = "all"
}

data "cloudflare_dns_record" "existing_terrakube_api" {
  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  filter = {
    name = { exact = local.api_hostname }
    type = local.dns_record_type
  }
}

data "cloudflare_dns_record" "existing_terrakube_dashboard" {
  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  filter = {
    name = { exact = local.dashboard_hostname }
    type = local.dns_record_type
  }
}

data "cloudflare_dns_record" "existing_terrakube_hooks" {
  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  filter = {
    name = { exact = local.hooks_hostname }
    type = local.dns_record_type
  }
}

data "cloudflare_dns_record" "existing_terrakube_registry" {
  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
  filter = {
    name = { exact = local.registry_hostname }
    type = local.dns_record_type
  }
}

locals {
  existing_terrakube_cert_pack_id = one([
    for pack in data.cloudflare_certificate_packs.existing_goodkind_io.result :
    pack.id
    if contains(pack.hosts, local.terrakube_wildcard_hostname)
  ])
}

import {
  to = cloudflare_zero_trust_tunnel_cloudflared.terrakube
  id = "${module.contracts.cloudflare_account_id}/${data.cloudflare_zero_trust_tunnel_cloudflared.existing_terrakube.id}"
}

import {
  to = cloudflare_zero_trust_tunnel_cloudflared_config.terrakube
  id = "${module.contracts.cloudflare_account_id}/${data.cloudflare_zero_trust_tunnel_cloudflared.existing_terrakube.id}"
}

import {
  to = cloudflare_certificate_pack.terrakube
  id = "${module.contracts.cloudflare_zones.goodkind_io.id}/${local.existing_terrakube_cert_pack_id}"
}

import {
  to = cloudflare_dns_record.terrakube_api
  id = "${module.contracts.cloudflare_zones.goodkind_io.id}/${data.cloudflare_dns_record.existing_terrakube_api.id}"
}

import {
  to = cloudflare_dns_record.terrakube_dashboard
  id = "${module.contracts.cloudflare_zones.goodkind_io.id}/${data.cloudflare_dns_record.existing_terrakube_dashboard.id}"
}

import {
  to = cloudflare_dns_record.terrakube_hooks
  id = "${module.contracts.cloudflare_zones.goodkind_io.id}/${data.cloudflare_dns_record.existing_terrakube_hooks.id}"
}

import {
  to = cloudflare_dns_record.terrakube_registry
  id = "${module.contracts.cloudflare_zones.goodkind_io.id}/${data.cloudflare_dns_record.existing_terrakube_registry.id}"
}
