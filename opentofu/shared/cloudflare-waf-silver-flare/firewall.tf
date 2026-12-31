# Cloudflare restricts broker requests by path and webhook deliveries by source network.

locals {
  broker_host_format = "darwin-gh-broker.%s"
  network_separator  = " "
  webhook_format     = "(http.host eq \"%s\" and http.request.uri.path eq \"/webhook\" and not ip.src in {%s})"
  path_format        = "(http.host eq \"%s\" and not %s and not %s and not %s)"
  exact_path_match   = "http.request.uri.path in {\"/webhook\" \"/capacity\" \"/healthz\"}"
  or_separator       = " or "
  and_separator      = " and "

  cache_rpc_format    = "(http.request.method eq \"POST\" and (%s))"
  prefix_match_format = "starts_with(http.request.uri.path, \"%s\")"
  cache_rpc_prefixes = [
    "/compilation_cache_service.cas.v1.CASDBService/",
    "/compilation_cache_service.keyvalue.v1.KeyValueDB/",
  ]

  telemetry_format = "((%s) and %s)"
  telemetry_routes = [
    "(http.request.method eq \"GET\" and http.request.uri.path eq \"/cas/metrics\")",
    "(http.request.method eq \"POST\" and http.request.uri.path eq \"/cas/reports/\")",
  ]
  bearer_checks = [
    "starts_with(lower(http.request.headers[\"authorization\"][0]), \"bearer \")",
    "len(http.request.headers[\"authorization\"][0]) gt 7",
  ]
}

data "github_ip_ranges" "github" {}

resource "cloudflare_ruleset" "broker" {
  zone_id = local.zone.id
  kind    = "zone"
  name    = "default"
  phase   = "http_request_firewall_custom"

  rules = [
    {
      ref         = "87c30e34a4b64158a6beb8d97746bbb7"
      enabled     = true
      description = "gha-mac-broker: block webhook from non-GitHub IPs"
      expression  = local.webhook_rule
      action      = "block"
    },
    {
      ref         = "fb2c382baffb4bb8aa9fcbafeb11a444"
      enabled     = true
      description = "gha-mac-broker: default-deny non-broker paths"
      expression  = local.path_rule
      action      = "block"
    },
  ]
}
