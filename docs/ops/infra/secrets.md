# Manage OpenBao secrets

Terrakube workspaces read and write runtime secrets through OpenBao running in namespace `secrets` on the [kubernetes/infra/collingwood](../../../opentofu/kubernetes/infra/collingwood) cluster. Workspaces connect over the cluster internal address `http://secrets.secrets.svc.cluster.local:8200`, and operators sign in over HTTPS at `https://secrets.infra.goodkind.io`.

Routine workspaces authenticate with scoped AppRole credentials. Foundational workspaces that provision the cluster, deploy OpenBao, or distribute workspace variables read bootstrap credentials directly from sensitive Terrakube environment variables to avoid a circular dependency during disaster recovery.

The table below compares the two workspace authentication modes in [workspaces.tf](../../../opentofu/terrakube/workspaces/workspaces.tf).

Workspace authentication modes:

| Mode | Workspaces | Terrakube variables |
| --- | --- | --- |
| AppRole (`secrets_access = true`) | All routine host, cluster, shared, and service workspaces | `VAULT_ADDR`, `TF_VAR_vault_role_id`, `TF_VAR_vault_secret_id` |
| Bootstrap (`secrets_access` omitted) | `vp6670-infra`, `kubernetes-infra-collingwood`, `secrets-service`, `secrets-config`, `terrakube-workspaces` | Workspace-specific `TF_VAR_*` inputs |

## Grant a workspace OpenBao access

Onboard a routine workspace in three ordered pull requests so each apply reads outputs that the previous apply created.

1. Add a `secrets-access.yaml` manifest in the workspace directory listing the workspace name, read-only KV prefixes, write KV prefixes, and any shared workspaces permitted to write into prefixes this workspace accesses:

   ```yaml
   # This file defines OpenBao KV access rules that secrets/config applies to example-service.
   workspace: example-service
   read:
     - example_service
   write: []
   writers:
     example_service:
       - shared-cloudflare-tokens # Writes Cloudflare service API token minted for example-service.
   ```

2. Open and merge the pull request. Applying [secrets/config](../../../opentofu/secrets/config) creates the HCL policy, AppRole role, and AppRole credentials under `secret/terrakube_workspaces/<workspace>`.
3. Set `secrets_access = true` and `token_version = 1` for that workspace in `workspaces.tf`, then open and merge the second pull request. Applying `terrakube-workspaces` writes `VAULT_ADDR`, `TF_VAR_vault_role_id`, and `TF_VAR_vault_secret_id` to the Terrakube workspace.
4. Configure the `hashicorp/vault` provider with `skip_child_token = true`, declare ephemeral `vault_role_id` and `vault_secret_id` variables, and read secrets with `ephemeral "vault_kv_secret_v2"` in the third pull request. Setting `skip_child_token = true` prevents the provider from calling `POST /v1/auth/token/create`, which least-privilege AppRole policies deny.

## Sign in as an operator

OpenBao authenticates human operators through Dex OIDC behind Cloudflare Zero Trust Access.

1. Open `https://secrets.infra.goodkind.io` in a browser and select the `OIDC` login method.
2. Complete Cloudflare Zero Trust and Dex authentication to receive an `admin`-policy token.
3. For CLI access from a local workstation, export `BAO_ADDR="https://secrets.infra.goodkind.io"` and run:

   ```bash
   bao login -method=oidc role=admin
   ```

## Retire duplicate OpenBao secrets

Use this procedure only for copies that OpenTofu no longer manages. A soft delete hides one version from normal reads and preserves its data for recovery.

1. Check workspace configuration and live policies for the old path. Review audit records for reads since the cutover. If records do not cover that period, confirm usage with the owners of external clients before proceeding.
2. Compare both complete data objects in memory without printing secret values. Record the old path and version in the change request. Stop if the values differ or a client still uses the old path.
3. After approval, run `bao kv metadata get -mount=secret OLD_PATH` for each old key. Stop if the current version differs from the approved version. Repeat the data comparison before each deletion.
4. Run `bao kv delete -mount=secret -versions=VERSION OLD_PATH` with the approved version number and path relative to the mount.
5. Confirm that the old version has a deletion timestamp and the replacement still serves the expected data. Check the affected service before continuing.
6. If a client fails, stop and run `bao kv undelete -mount=secret -versions=VERSION OLD_PATH` for the affected version. Verify that the client can read it again.

## Verify and restore Raft snapshots

A Kubernetes CronJob in [secrets/service](../../../opentofu/secrets/service) uploads encrypted OpenBao Raft snapshots to `s3://tofu-state/openbao-snapshots/` on Cloudflare R2.

1. Inspect recent snapshot job runs in namespace `secrets`:

   ```bash
   kubectl -n secrets get cronjob,jobs,pods
   ```

2. Trigger an on-demand snapshot verification job:

   ```bash
   kubectl -n secrets create job --from=cronjob/secrets-snapshot secrets-snapshot-manual
   kubectl -n secrets logs job/secrets-snapshot-manual
   ```

3. To restore a snapshot into a running unsealed cluster, copy the target `.snapshot` archive into pod `secrets-0` and run:

   ```bash
   kubectl -n secrets exec secrets-0 -- bao operator raft snapshot restore -force /tmp/backup.snapshot
   ```

## Recover foundational bootstrap credentials

The offline disaster recovery record `OpenBao Secrets Server (Disaster Recovery & Bootstrap)` in the `Infra` vault of `Goodkind Family` stores the OpenBao recovery keys, static unseal key, and `secrets-config` bootstrap AppRole credentials. Use those credentials only when rebuilding the Collingwood control-plane cluster or rotating foundational Terrakube `TF_VAR_*` variables while OpenBao is unavailable.
