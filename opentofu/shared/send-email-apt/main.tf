# This file retains read-only Cloudflare data lookups while Terrakube destroys legacy send-email-apt resources before workspace removal.

data "cloudflare_pages_projects" "send_email_apt" {
  provider = cloudflare.pages

  account_id = module.contracts.cloudflare_account_id
}

data "cloudflare_dns_records" "send_email_apt" {
  provider = cloudflare.dns

  zone_id = module.contracts.cloudflare_zones.goodkind_io.id
}

output "pages_project_count" {
  value = length(data.cloudflare_pages_projects.send_email_apt.result)
}

output "dns_record_count" {
  value = length(data.cloudflare_dns_records.send_email_apt.result)
}
