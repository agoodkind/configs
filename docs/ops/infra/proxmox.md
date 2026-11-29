# Rotate Proxmox API credentials

Set `OP_SERVICE_ACCOUNT_TOKEN` before updating credentials with `configsctl`.

1. Create a replacement API token for `configs@pve` in the target hypervisor's
   **Datacenter > Permissions > API Tokens** page. Preserve the existing
   permissions and privilege-separation setting.
2. Update the matching secret in 1Password with `configsctl set-secrets`.

   | Hypervisor | Secret key |
   | --- | --- |
   | Vault | `vault_proxmox_token_secret` |
   | Suburban | `vault_suburban_testbed_pve_token_secret` |
   | PowerEdge | `vault_poweredge_pve_token_secret` |

3. Run `./configsctl tofu <workspace> plan` for a workspace on that hypervisor.
   Confirm that provider reads succeed before retiring the previous token.

An HTTP 403 response indicates that the account or token lacks permission for
the requested operation. Inspect its ACL entries and the failed operation
before changing its grants.
