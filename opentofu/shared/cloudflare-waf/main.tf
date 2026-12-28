# This file defines custom Cloudflare WAF firewall rulesets that shared/cloudflare-waf manages for goodkind.io.

locals {
  bot_fight_mode = ["http_request_sbfm"]
  bot_fight_mode_and_managed_rules = [
    "http_request_sbfm",
    "http_request_firewall_managed",
  ]
  browser_integrity_check       = ["bic"]
  update_feed_products          = ["securityLevel", "bic", "waf", "rateLimit"]
  openbao_api_expression_format = "(http.host eq \"%s\" and starts_with(http.request.uri.path, \"%s\"))"
  openbao_api_path_prefix       = "/v1/"
}

resource "cloudflare_ruleset" "goodkind_io_custom_firewall" {
  zone_id = local.zone_id
  kind    = "zone"
  name    = "default"
  phase   = "http_request_firewall_custom"

  rules = [
    {
      ref         = "6cf67a4eebbd4ec6aee95c24733f9eec"
      enabled     = true
      description = "cloudflared-opnsense-pkg.goodkind.io"
      expression  = "(http.host wildcard r\"cloudflared-opnsense-pkg.goodkind.io\")"
      action      = "skip"
      action_parameters = {
        phases = local.bot_fight_mode
      }
      logging = { enabled = true }
    },
    {
      ref         = "2e282671aeab49958f69071f789a27c1"
      enabled     = true
      description = "go-get vanity imports"
      expression  = "(http.host eq \"goodkind.io\" and http.request.uri.query contains \"go-get=1\")"
      action      = "skip"
      action_parameters = {
        phases = local.bot_fight_mode
      }
      logging = { enabled = true }
    },
    {
      ref         = "56d68036ca1849049715b8adf6f4c467"
      enabled     = true
      description = "Sparkle appcast and update feed"
      expression  = "(http.host eq \"goodkind.io\" and (starts_with(http.request.uri.path, \"/fancurve\") or starts_with(http.request.uri.path, \"/stickies-improved\")))"
      action      = "skip"
      action_parameters = {
        phases   = local.bot_fight_mode_and_managed_rules
        products = local.update_feed_products
      }
      logging = { enabled = true }
    },
    {
      ref         = "b771985e28db4334a3a771d28a2b69e8"
      enabled     = true
      description = "Clyde OpenAI API"
      expression  = "(http.host eq \"clyde-suburban.goodkind.io\")"
      action      = "skip"
      action_parameters = {
        phases   = local.bot_fight_mode_and_managed_rules
        products = local.update_feed_products
      }
      logging = { enabled = true }
    },
    {
      enabled     = true
      description = "apt.goodkind.io"
      expression  = "(http.host eq \"apt.goodkind.io\")"
      action      = "skip"
      action_parameters = {
        phases = local.bot_fight_mode
      }
      logging = { enabled = true }
    },
    {
      ref         = "tack_mcp_post"
      enabled     = true
      description = "Tack MCP clients"
      expression  = "(http.host in {\"tack.goodkind.io\" \"tack.home.goodkind.io\"} and http.request.method eq \"POST\" and http.request.uri.path eq \"/mcp\" and starts_with(http.request.headers[\"authorization\"][0], \"Bearer \"))"
      action      = "skip"
      action_parameters = {
        phases = local.bot_fight_mode
      }
      logging = { enabled = true }
    },
    {
      ref         = "tack_healthz_get"
      enabled     = true
      description = "Tack health checks"
      expression  = "(http.host in {\"tack.goodkind.io\" \"tack.home.goodkind.io\"} and http.request.method eq \"GET\" and http.request.uri.path eq \"/healthz\")"
      action      = "skip"
      action_parameters = {
        phases = local.bot_fight_mode
      }
      logging = { enabled = true }
    },
    {
      ref         = "terrakube_dashboard_api"
      enabled     = true
      description = "Terrakube dashboard health checks and Dex OIDC"
      expression  = local.terrakube_dashboard_expression
      action      = "skip"
      action_parameters = {
        phases   = local.bot_fight_mode
        products = local.browser_integrity_check
      }
      logging = { enabled = true }
    },
    {
      ref         = "terrakube_hooks"
      enabled     = true
      description = "Terrakube webhooks and health checks"
      expression  = local.terrakube_hooks_expression
      action      = "skip"
      action_parameters = {
        phases   = local.bot_fight_mode
        products = local.browser_integrity_check
      }
      logging = { enabled = true }
    },
    {
      ref         = "terrakube_api"
      enabled     = true
      description = "Terrakube API and CLI clients"
      expression  = local.terrakube_api_expression
      action      = "skip"
      action_parameters = {
        phases   = local.bot_fight_mode
        products = local.browser_integrity_check
      }
      logging = { enabled = true }
    },
    {
      ref         = "terrakube_registry"
      enabled     = true
      description = "Terrakube provider and module registry"
      expression  = local.terrakube_registry_expression
      action      = "skip"
      action_parameters = {
        phases   = local.bot_fight_mode
        products = local.browser_integrity_check
      }
      logging = { enabled = true }
    },
    {
      ref         = "openbao_api"
      enabled     = true
      description = "OpenBao API and CLI clients"
      expression  = local.openbao_api_expression
      action      = "skip"
      action_parameters = {
        phases   = local.bot_fight_mode
        products = local.browser_integrity_check
      }
      logging = { enabled = true }
    },
  ]
}
