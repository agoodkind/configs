# Export Vault's host connection for deployment locks.

output "lock_endpoint" { value = local.settings.lock_endpoint }
