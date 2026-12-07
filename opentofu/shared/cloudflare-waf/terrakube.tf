# This file defines Terrakube WAF expressions that shared/cloudflare-waf uses to skip Super Bot Fight Mode for automated clients.

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

locals {
  terrakube_dashboard_expression = replace(
    trimspace(templatefile("${path.module}/expressions/terrakube-dashboard.tftpl", {
      hostname = module.terrakube_contracts.prod.dashboard_hostname
    })),
    "/\\s+/",
    " ",
  )

  terrakube_hooks_expression = replace(
    trimspace(templatefile("${path.module}/expressions/terrakube-hooks.tftpl", {
      hostname = module.terrakube_contracts.prod.hooks_hostname
    })),
    "/\\s+/",
    " ",
  )
}
