module "poweredge_hypervisor" { source = "../../../poweredge/services/poweredge_hypervisor" }
locals {
  service_mapping = {
    poweredge_hypervisor = module.poweredge_hypervisor.value
  }
}
output "service_mapping" { value = local.service_mapping }
locals {
  lock_targets = {
    "lock_free_types" = ["cloudflare_dns_record", "cloudflare_certificate_pack"]
  }
}
output "lock_targets" { value = local.lock_targets }

output "managed_guests" { value = {} }
