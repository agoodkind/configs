# Create a workspace 1Password token

Note: Please update or remove this doc if/when 1Password is retired

Each OpenTofu workspace reads 1Password with its own service account token. The token can only read the vaults that workspace uses. 1Password lets only a person create a service account. An operator creates each token by hand.

Create a token when a workspace starts running in Terrakube, or when a workspace needs a different set of vaults. A service account's vault access cannot change after creation. A workspace that needs a different vault list needs a new service account.

1. Run `unset OP_SERVICE_ACCOUNT_TOKEN`, then run `op signin` with the operator's own 1Password account. While that variable is set, `op` signs in as the service account it names instead of the operator.
2. Create the service account with read-only access to each vault the workspace reads. Name it `tofu-` followed by the workspace path, with `/` replaced by `-`:

   ```bash
   op service-account create tofu-tack-prod \
     --vault tack-prod:read_items \
     --vault kubernetes-tack-prod:read_items \
     --vault proxmox-vp6670:read_items
   ```

3. Save the printed token as a Password item named `op-token-tack-prod` in the `terrakube-prod` vault.
4. In `terrakube/prod`, increase `value_wo_version` for that workspace and merge the PR. The apply sets the workspace's `OP_SERVICE_ACCOUNT_TOKEN` in Terrakube.
5. When the new token replaces an old one, delete the old service account on 1Password.com under **Developer** > **Service accounts**.
