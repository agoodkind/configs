# OpenTofu state operations

## Plan and apply a workspace

Run these commands from the repository root. Replace `<workspace>` with the workspace directory relative to `opentofu/`. Configsctl initializes providers when it creates a plan.

1. Save the plan to a private location.

   ```sh
   ./configsctl tofu '<workspace>' plan -out='<absolute_plan_path>'
   ```

2. Review the proposed resource and attribute changes. If the plan fails, fix the cause and review the complete new plan.
3. Apply the reviewed plan.

   ```sh
   ./configsctl tofu '<workspace>' apply '<absolute_plan_path>'
   ```

## Add a workspace secret

1. Create a field in the appropriate 1Password vault and add its reference to [secrets.json](../secrets.json).
2. Declare a variable with the same key name in the workspace that reads the secret.

Preserve the existing state encryption passphrase when migrating credentials. OpenTofu needs it to read the encrypted state.

## Import an existing resource

1. Confirm the workspace configuration matches the live object. Obtain its import ID from the provider documentation.
2. Import the object at its configured address.

   ```sh
   ./configsctl tofu '<workspace>' import '<resource_address>' '<provider_import_id>'
   ```

3. Run a full workspace plan and review the differences before applying.
