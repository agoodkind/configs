# Manage OpenBao secrets

Terrakube workspaces read and write runtime secrets through OpenBao running in namespace `secrets` on the [kubernetes/infra/collingwood](../opentofu/kubernetes/infra/collingwood) cluster. Workspaces connect over the cluster internal address `http://secrets.secrets.svc.cluster.local:8200`, and operators sign in over HTTPS at `https://secrets.infra.goodkind.io`.

Routine workspaces authenticate with scoped AppRole credentials. Foundational workspaces that provision the cluster, deploy OpenBao, or distribute workspace variables read bootstrap credentials directly from sensitive Terrakube environment variables to avoid a circular dependency during disaster recovery.

The table below compares the two workspace authentication modes in [workspaces.tf](../opentofu/terrakube/workspaces/workspaces.tf).

Workspace authentication modes:

| Mode | Workspaces | Terrakube variables |
| --- | --- | --- |
| AppRole (`secrets_access = true`) | All routine host, cluster, shared, and service workspaces | `VAULT_ADDR`, `TF_VAR_vault_role_id`, `TF_VAR_vault_secret_id` |
| Bootstrap (`secrets_access` omitted) | `collingwood-vp6670-1-bootstrap`, `kubernetes-infra-collingwood`, `secrets-service`, `secrets-config`, `terrakube-workspaces` | Workspace-specific `TF_VAR_*` inputs |

## Grant a workspace OpenBao access

Onboard a routine workspace in three ordered pull requests so each apply reads outputs that the previous apply created.

1. Add a `secrets-access.yaml` manifest in the workspace directory listing the workspace name, read-only KV prefixes, write KV prefixes, and any shared workspaces permitted to write into prefixes this workspace accesses:

   ```yaml
   # This file defines OpenBao KV access rules for example-service.
   workspace: example-service
   tier: ordinary
   read:
     - example_service
   write: []
   writers:
     example_service:
       - shared-cloudflare-tokens # Writes Cloudflare service API token minted for example-service.
   ```

   Omit `tier` or set `tier: ordinary` for routine workspaces, set `tier: protected` for foundational infrastructure workspaces, and set `tier: control` for OpenBao and Terrakube governance workspaces (see [workspaces.md](workspaces.md)).

2. Open and merge the pull request. The matching secrets workspace (`secrets/workspaces` for `ordinary`, `secrets/protected` for `protected`, or `secrets/config` for `control`) creates the HCL policy, AppRole role, and AppRole credentials under `secret/terrakube_workspaces/<tier>/<workspace>`.
3. Set `secrets_access = true` and `token_version = 1` for that workspace in the owning Terrakube workspace definition (`terrakube/deployments` for ordinary workspaces or `terrakube/workspaces` for protected and control workspaces), then open and merge the second pull request. A Terrakube apply writes `VAULT_ADDR`, `TF_VAR_vault_role_id`, and `TF_VAR_vault_secret_id` to the Terrakube workspace.
4. Configure the `hashicorp/vault` provider with `skip_child_token = true`, declare ephemeral `vault_role_id` and `vault_secret_id` variables, and read secrets with `ephemeral "vault_kv_secret_v2"` in the third pull request. That `skip_child_token = true` setting prevents the provider from calling `POST /v1/auth/token/create`, which least-privilege AppRole policies deny.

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

1. Check workspace configuration and live policies for the old path. Verify audit coverage before comparing values. Record the request IDs of comparison reads to distinguish them from client activity.
2. Compare both complete data objects in memory without printing secret values. Record the old path and version in the change request. Stop if the values differ or a client still uses the old path.
3. After approval, run `bao kv metadata get -mount=secret OLD_PATH` for each old key. Stop if the current version differs from the approved version. Repeat the data comparison before each deletion.
4. Run `bao kv delete -mount=secret -versions=VERSION OLD_PATH` with the approved version number and path relative to the mount.
5. Confirm that the old version has a deletion timestamp and the replacement still serves the expected data. Check the affected service before continuing.
6. If a client fails, stop and run `bao kv undelete -mount=secret -versions=VERSION OLD_PATH` for the affected version. Verify that the client can read it again.

## Verify and restore Raft snapshots

A Kubernetes CronJob in [secrets/service](../opentofu/secrets/service) uploads encrypted OpenBao Raft snapshots to `s3://tofu-state/openbao-snapshots/` on Cloudflare R2.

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

## Verify audit coverage after a rollout

1. Keep deployment jobs paused until every voter serves authenticated reads. After
   the first leadership transfer with auditing enabled, direct a controlled read
   to the active server first. A standby can return HTTP 500 while it waits for
   the leader to initialize the audit salts.
2. Run `bao operator raft list-peers` and confirm three voting peers. Run
   `bao audit list` and confirm both `telemetry/` and `local/`. Verify the
   controlled read through each server and the normal service address.
3. Match the request ID and response in ClickStack and the active server's
   local audit file. After rotation, verify that new events appear in the
   current file. Restrict access to both copies because records include request
   paths and caller information.
4. Before retiring a prefix, review events across all replicas for the approved
   observation period, including rotated files. Match the exact prefix and its descendants
   under both `secret/data/` and `secret/metadata/`. Check reads and lists,
   including denied attempts. Count each request ID once across both copies.
5. Investigate any matching client before retiring the prefix. If neither
   destination covers part of the interval, restore logging and restart the
   observation period. Verify each scheduled client that did not run during
   the interval separately.

## Recover foundational bootstrap credentials

The offline disaster recovery record `OpenBao Secrets Server (Disaster Recovery & Bootstrap)` in the `Infra` vault of `Goodkind Family` stores the OpenBao recovery keys, static unseal key, and `secrets-config` bootstrap AppRole credentials. Use those credentials only when rebuilding the Collingwood control-plane cluster or rotating foundational Terrakube `TF_VAR_*` variables while OpenBao is unavailable.
