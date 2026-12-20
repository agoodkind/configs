# This file exports non-secret Cloudflare account token metadata that operators use to audit existing account tokens during a plan.

output "account_tokens_inventory" {
  description = "Non-secret metadata for Cloudflare account tokens"
  value       = local.account_tokens_inventory
}
