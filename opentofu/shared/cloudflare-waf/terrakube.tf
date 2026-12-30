# This file defines Terrakube WAF path lists and rule expressions that shared/cloudflare-waf uses to skip Super Bot Fight Mode for automated clients.

locals {
  terrakube_exact_paths = [
    "/healthz",
    "/.well-known/terraform.json",
  ]

  terrakube_exact_conditions = [
    for path in local.terrakube_exact_paths :
    "http.request.uri.path eq \"${path}\""
  ]

  terrakube_terraform_prefix = "/terraform/"

  terrakube_api_path_prefixes = [
    "/access-token/",
    "/api/",
    "/context/",
    "/graphql/",
    "/logs/",
    "/oauth/",
    "/pat/",
    "/remote/",
    "/tfoutput/",
    "/tfstate/",
  ]

  terrakube_dashboard_exact_paths = [
    "/healthz",
  ]

  terrakube_dashboard_exact_conditions = [
    for path in local.terrakube_dashboard_exact_paths :
    "http.request.uri.path eq \"${path}\""
  ]

  terrakube_dashboard_path_prefixes = [
    "/dex/",
  ]

  terrakube_dashboard_prefix_conditions = [
    for prefix in local.terrakube_dashboard_path_prefixes :
    "starts_with(http.request.uri.path, \"${prefix}\")"
  ]

  terrakube_dashboard_path_match = join(
    " or ",
    concat(
      local.terrakube_dashboard_exact_conditions,
      local.terrakube_dashboard_prefix_conditions,
    ),
  )

  terrakube_dashboard_expression = format(
    "(http.host eq \"%s\" and (%s))",
    module.terrakube_contracts.dashboard_hostname,
    local.terrakube_dashboard_path_match,
  )

  terrakube_api_prefix_conditions = [
    for prefix in local.terrakube_api_path_prefixes :
    "starts_with(http.request.uri.path, \"${prefix}\")"
  ]

  terrakube_mcp_conditions = [
    "(http.request.method in {\"GET\" \"POST\" \"DELETE\"} and http.request.uri.path eq \"/mcp\")",
    "(http.request.method eq \"GET\" and http.request.uri.path in {\"/.well-known/oauth-protected-resource/mcp\" \"/.well-known/oauth-authorization-server/mcp\"})",
    "(http.request.method eq \"POST\" and http.request.uri.path in {\"/mcp-oauth/register\" \"/mcp-oauth/token\" \"/mcp-oauth/revoke\"})",
  ]

  terrakube_api_path_match = join(
    " or ",
    concat(
      local.terrakube_exact_conditions,
      local.terrakube_api_prefix_conditions,
      local.terrakube_mcp_conditions,
    ),
  )

  terrakube_api_expression = format(
    "(http.host eq \"%s\" and (%s))",
    module.terrakube_contracts.api_hostname,
    local.terrakube_api_path_match,
  )

  terrakube_registry_path_prefixes = [
    "/registry/v1/",
    local.terrakube_terraform_prefix,
  ]

  terrakube_registry_prefix_conditions = [
    for prefix in local.terrakube_registry_path_prefixes :
    "starts_with(http.request.uri.path, \"${prefix}\")"
  ]

  terrakube_registry_path_match = join(
    " or ",
    concat(
      local.terrakube_exact_conditions,
      local.terrakube_registry_prefix_conditions,
    ),
  )

  terrakube_registry_expression = format(
    "(http.host eq \"%s\" and (%s))",
    module.terrakube_contracts.registry_hostname,
    local.terrakube_registry_path_match,
  )

  terrakube_hooks_path_match = join(
    " or ",
    [
      "http.request.uri.path eq \"/healthz\"",
      "starts_with(http.request.uri.path, \"/webhook/v1/\")",
    ],
  )

  terrakube_hooks_expression = format(
    "(http.host eq \"%s\" and (%s))",
    module.terrakube_contracts.hooks_hostname,
    local.terrakube_hooks_path_match,
  )
}
