# Create a workspace 1Password token

Workspaces in Terrakube read secrets from 1Password Business through scoped tokens. Routine workspaces authenticate to the 1Password Connect server at `https://1password.infra.goodkind.io`. That server runs in the [onepassword/connect](../../../opentofu/onepassword/connect) workspace on the [kubernetes/infra/collingwood](../../../opentofu/kubernetes/infra/collingwood) K3s cluster.

Foundational workspaces that deploy or recover the Connect server authenticate directly to 1Password Business with a service account token. Direct authentication prevents a circular dependency when the Connect server is offline.

The table below compares the two workspace authentication modes in [workspaces.tf](../../../opentofu/terrakube/workspaces/workspaces.tf).

Workspace authentication modes:

| Mode | Workspaces | Terrakube variables |
| --- | --- | --- |
| `connect` | All routine workspaces | `OP_CONNECT_HOST`, `OP_CONNECT_TOKEN` |
| `service_account` | `kubernetes-infra-collingwood`, `onepassword-connect` | `OP_SERVICE_ACCOUNT_TOKEN` |

1Password prevents vault permission edits after token creation. When a workspace needs access to a different set of vaults, issue a new token and revoke the previous one.

## Sign in as an operator

Clear automation environment variables before creating tokens with the 1Password CLI. While any of those variables exist in the shell, `op` authenticates with the automation token instead of the operator account.

1. Unset the 1Password automation environment variables:

   ```bash
   unset OP_CONNECT_HOST OP_CONNECT_TOKEN OP_SERVICE_ACCOUNT_TOKEN
   ```

2. Sign in to the 1Password Business account:

   ```bash
   op signin
   ```

## Create a Connect token

Use this procedure for every routine workspace that sets `auth_mode` to `connect`.

1. Grant the Connect server access to any vault that it cannot read yet:

   ```bash
   op connect vault grant --server <connect-server-name> --vault <vault-name>
   ```

2. Issue a Connect token with read-only access (`,r`) to each vault the workspace reads. Omit `,r` only for vaults that the workspace writes:

   ```bash
   op connect token create tofu-tack-prod \
     --server <connect-server-name> \
     --vault tack_prod,r \
     --vault kubernetes_tack_prod,r \
     --vault proxmox_vp6670,r \
     --vault seaweedfs_prod,r
   ```

3. Save the printed token as a Password item in the `terrakube_workspaces` vault. Set the item title to the workspace's `op_token_item` value, such as `op-token-tack-prod`.
4. Add the workspace entry or increase `token_version` in the Terrakube workspaces configuration, then merge the pull request. Applying the Terrakube workspaces configuration updates `OP_CONNECT_HOST` and `OP_CONNECT_TOKEN` in Terrakube.
5. Revoke any replaced Connect token after the apply succeeds:

   ```bash
   op connect token delete <old-token-name> --server <connect-server-name>
   ```

## Create a service account token

Use this procedure only for foundational workspaces that set `auth_mode` to `service_account`.

1. Create a 1Password Business service account with the minimum vault permissions for that workspace. Grant `read_items` for read-only vaults, and add `write_items` only when the workspace writes items to a vault:

   ```bash
   op service-account create tofu-onepassword-connect \
     --vault onepassword_connect:read_items
   ```

2. Save the printed token as a Password item in the `terrakube_workspaces` vault. Set the item title to the workspace's `op_token_item` value, such as `op-token-onepassword-connect`.
3. Increase `token_version` for that workspace in the Terrakube workspaces configuration and merge the pull request. Applying the Terrakube workspaces configuration updates `OP_SERVICE_ACCOUNT_TOKEN` in Terrakube.
4. Delete any replaced service account on 1Password.com under **Developer** > **Service accounts**.
