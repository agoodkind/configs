# Validate configuration

Install OpenTofu, TFLint, and Go before running these checks from the repository root. These checks validate configuration without accessing 1Password vaults, R2 state, or host infrastructure.

1. Check OpenTofu formatting:

   ```bash
   tofu fmt -check -recursive opentofu
   ```

2. Run TFLint across all OpenTofu directories:

   ```bash
   TFLINT_CONFIG_FILE="$PWD/.tflint.hcl" tflint --chdir=opentofu --recursive
   ```

3. Validate all runnable OpenTofu workspaces:

   ```bash
   go run github.com/agoodkind/tofu-workflows/cmd/tofu-workflows@latest workspace validate --directory opentofu --provider-mirror registry.tf.infra.goodkind.io/goodkind/pveguest=agoodkind/terraform-provider-pveguest --provider-mirror registry.opentofu.org/agoodkind/opadmin=agoodkind/onepassword-admin
   ```

   `tofu-workflows` downloads the latest `pveguest` and `opadmin` provider releases into a temporary local mirror, initializes each workspace without a backend, and runs `tofu validate`.

## KEA DHCP reservations

- DHCPv4: `hw-address` and `client-id` are mutually exclusive.
- DHCPv6: `hw-address` and `duid` are mutually exclusive.

Use one identifier per reservation. Prefer `hw-address` when the MAC is pinned.
