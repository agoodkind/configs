# This file defines administrative OpenBao policy rules that Dex OIDC admin users receive after signing in.
path "*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}
