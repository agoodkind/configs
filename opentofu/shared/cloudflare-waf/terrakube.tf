# This file defines Terrakube WAF path lists and rule expressions that shared/cloudflare-waf uses to skip Super Bot Fight Mode for automated clients.

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

locals {
  terrakube_dashboard_exact_paths = [
    "/healthz",
    "/.well-known/terraform.json",
  ]

  terrakube_dashboard_path_prefixes = [
    "/access-token/",
    "/api/",
    "/dex/",
    "/logs/",
    "/oauth/",
    "/pat/",
    "/remote/",
    "/terraform/",
    "/tfoutput/",
    "/tfstate/",
  ]

  terrakube_dashboard_path_conditions = concat(
    [for path in local.terrakube_dashboard_exact_paths : "http.request.uri.path eq \"${path}\""],
    [for prefix in local.terrakube_dashboard_path_prefixes : "starts_with(http.request.uri.path, \"${prefix}\")"],
  )

  terrakube_dashboard_expression = "(http.host eq \"${module.terrakube_contracts.prod.dashboard_hostname}\" and (${join(" or ", local.terrakube_dashboard_path_conditions)}))"

  terrakube_hooks_expression = "(http.host eq \"${module.terrakube_contracts.prod.hooks_hostname}\" and (http.request.uri.path eq \"/healthz\" or starts_with(http.request.uri.path, \"/webhook/v1/\")))"
}
