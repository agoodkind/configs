# This file defines 1Password Connect WAF path constants that shared/cloudflare-waf uses to skip bot checks for automated OpenTofu clients.

locals {
  connect_exact_paths = [
    "/health",
    "/heartbeat",
  ]

  connect_api_prefix        = "/v1/"
  connect_exact_format      = "http.request.uri.path eq \"%s\""
  connect_prefix_format     = "starts_with(http.request.uri.path, \"%s\")"
  connect_expression_format = "(http.host eq \"%s\" and (%s))"
  connect_condition_join    = " or "
}
