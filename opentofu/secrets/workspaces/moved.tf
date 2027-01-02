# This file moves secrets-protected policy state to a temporary address so removed.tf can forget it without deleting a live OpenBao policy.

moved {
  from = vault_policy.workspace["secrets-protected"]
  to   = vault_policy.orphaned_secrets_protected
}
