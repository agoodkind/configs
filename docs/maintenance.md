# Complete a Terrakube maintenance pause

Native Terrakube Open Policy Agent (OPA) rules pause a run in `waitingApproval` when an OpenTofu plan modifies explicitly declared critical infrastructure or existing control-plane credentials. Protected workspaces and critical reusable modules declare only runtime-disruptive resources in `output "maintenance_critical_resources"`, so day-1 `depends_on` prerequisites and non-disruptive helpers (such as host patch scripts, guest setup helpers, image downloads, and standalone templates) apply automatically alongside ordinary workloads, host telemetry, mail, pure additive credentials, and allowed metadata updates. The procedures below cover the remaining changes that can interrupt Terrakube, OpenBao, an infrastructure Kubernetes cluster, or a hypervisor host running control-plane guests.

On a pull request, Terrakube runs a `plan-only` preview and pauses to display the changed resource, its critical dependency, and the matching maintenance class. Read the plan diff and merge the pull request without running cluster commands because a preview does not modify live infrastructure. Perform the matching procedure below only after merge, when the `plan-and-apply` run pauses in `waitingApproval`.

Every procedure that pauses new Terrakube Jobs uses the `terrakube-maintenance` ConfigMap in namespace `terrakube` on the infrastructure Kubernetes cluster. Kubernetes enforces that ConfigMap through a `ValidatingAdmissionPolicy` named `terrakube-maintenance`.

## Service and cluster restarts

Use these procedures when `critical_graph` reports maintenance class `service_restart`. OpenTofu still performs the upgrade or restart automatically after approval. Pausing unrelated Terrakube Jobs prevents scheduled runs and concurrent pull request previews from colliding with the restart.

### Upgrade or restart Terrakube

In the Terrakube service workspace, the API deployment uses `deploymentStrategy: Recreate` and the Terrakube Helm release sets `wait = false`. Upgrading the Helm chart, Postgres, Valkey, Dex, nginx proxy, or `cloudflared` restarts core Terrakube pods while the apply Job runs.

1. Note the paused Terrakube Job ID (`<job-id>`) from the Terrakube UI run URL.
2. Patch ConfigMap `terrakube-maintenance` in namespace `terrakube` to block unrelated new Jobs while allowing `<job-id>`:

   ```bash
   kubectl -n terrakube patch configmap terrakube-maintenance --type merge -p '{"data":{"owner":"<operator>","allowed":"<job-id>","phase":"maintenance"}}'
   ```

3. Inspect active Kubernetes Jobs in namespace `terrakube` and wait until every unrelated Job exits:

   ```bash
   kubectl -n terrakube get jobs
   ```

4. Open the paused run in the Terrakube UI, enter an audit justification, and select **Approve**. Kubernetes admits `job-<job-id>-*` because `allowed` lists `<job-id>`, and OpenTofu applies the Helm release.
5. Watch Terrakube pods return to `Running` and `Ready`:

   ```bash
   kubectl -n terrakube get pods -w
   ```

6. Confirm that the Job finished in the Terrakube UI. If the API pod restart interrupted the completion callback from `job-<job-id>-*`, inspect the Job pod logs with `kubectl -n terrakube logs` and queue one `plan-only` preview on the Terrakube service workspace to confirm zero remaining changes.
7. Clear ConfigMap `terrakube-maintenance` so scheduled runs and pull request previews resume:

   ```bash
   kubectl -n terrakube patch configmap terrakube-maintenance --type merge -p '{"data":{"owner":null,"allowed":null,"phase":null}}'
   ```

### Upgrade or restart OpenBao

The secrets service workspace runs a three-voter OpenBao Raft cluster in namespace `secrets` on the infrastructure Kubernetes cluster. A Helm upgrade, unseal secret revision, or audit configuration update restarts OpenBao pods and can transfer Raft leadership.

1. Note the paused Terrakube Job ID (`<job-id>`) from the Terrakube UI.
2. Patch ConfigMap `terrakube-maintenance` with `owner` and `allowed` set to `<job-id>`, then wait until unrelated Jobs in namespace `terrakube` exit:

   ```bash
   kubectl -n terrakube patch configmap terrakube-maintenance --type merge -p '{"data":{"owner":"<operator>","allowed":"<job-id>","phase":"maintenance"}}'
   kubectl -n terrakube get jobs
   ```

3. Verify that all three OpenBao Raft voters report healthy peers and that a recent encrypted Raft snapshot succeeded in namespace `secrets` using the checks in [secrets.md](secrets.md).
4. Open the paused run in the Terrakube UI and select **Approve**.
5. Watch every OpenBao pod return to `Ready`:

   ```bash
   kubectl -n secrets get pods -w
   ```

6. Run `bao status`, confirm `Sealed: false`, confirm three voting peers with `bao operator raft list-peers`, and verify both audit devices plus a controlled read against the active leader before resuming Jobs. A standby server can return HTTP 500 immediately after a leadership transfer until the active leader initializes audit salts.
7. Clear ConfigMap `terrakube-maintenance`:

   ```bash
   kubectl -n terrakube patch configmap terrakube-maintenance --type merge -p '{"data":{"owner":null,"allowed":null,"phase":null}}'
   ```

### Upgrade an infrastructure Kubernetes cluster

The infrastructure cluster workspace manages K3s nodes plus the `secrets` and `terrakube` tenant namespaces and deployer tokens. A K3s upgrade restarts the API server and kubelets that run both OpenBao and Terrakube.

1. Note the paused Terrakube Job ID (`<job-id>`) from the Terrakube UI.
2. Patch ConfigMap `terrakube-maintenance` with `owner` and `allowed` set to `<job-id>`, then wait until unrelated Jobs in namespace `terrakube` exit.
3. Confirm that every cluster node reports `Ready`:

   ```bash
   kubectl get nodes
   ```

4. Open the paused run in the Terrakube UI and select **Approve**.
5. Watch the nodes and control-plane pods return to `Ready`:

   ```bash
   kubectl get nodes -w
   kubectl -n secrets get pods
   kubectl -n terrakube get pods
   ```

6. Clear ConfigMap `terrakube-maintenance` after every node and pod reports `Ready`.

## Proxmox host and infrastructure VM changes

Use this procedure when `critical_graph` reports maintenance class `host_or_vm`. Changing VM memory, CPU, disks, or netplan on an infrastructure guest can restart the virtual machines that run OpenBao and Terrakube. Changing management networking, DNS, SR-IOV host ports, or storage on a hypervisor hosting control-plane guests can interrupt every virtual machine on that host, including single-host production clusters.

1. Note the paused Terrakube Job ID (`<job-id>`) from the Terrakube UI.
2. Patch ConfigMap `terrakube-maintenance` with `owner` and `allowed` set to `<job-id>`, then wait until unrelated Jobs in namespace `terrakube` exit.
3. Verify direct SSH access to `<proxmox-host>` and serial console access (`qm terminal <vmid>`) using [access.md](access.md) before approving any network or VM change. For offline boot or netplan recovery tests, follow [recovery.md](recovery.md).
4. Open the paused run in the Terrakube UI and select **Approve**.
5. Watch Proxmox and Kubernetes recovery from the operator workstation:

   ```bash
   ssh root@<proxmox-host> 'qm list'
   kubectl get nodes
   kubectl -n secrets get pods
   kubectl -n terrakube get pods
   ```

6. Confirm that every affected virtual machine reports `running`, every infrastructure K3s node reports `Ready`, and OpenBao and Terrakube pods report `Ready`. If a VM reboot interrupted the Terrakube Job callback, inspect `kubectl -n terrakube logs` on the Job pod and queue one `plan-only` preview on `<workspace>` to confirm zero remaining changes.
7. Clear ConfigMap `terrakube-maintenance`.

### Stop Terrakube completely for offline host maintenance

When maintenance requires rebooting a control-plane hypervisor or taking the infrastructure cluster offline outside Terrakube, do not set an `allowed` Job ID. Instead, run the operator CLI drain sequence from an independent workstation:

1. Export `TERRAKUBE_MAINTENANCE_RECORD`, `TERRAKUBE_MAINTENANCE_OWNER`, `TERRAKUBE_MAINTENANCE_ORGANIZATION`, `TERRAKUBE_MAINTENANCE_CONTEXT`, and `TERRAKUBE_MAINTENANCE_CHANGE`.
2. Run `tofu-workflows maintenance begin` and repeat it after active runs finish until the command reports `paused` with `allowed` empty.
3. Complete the offline host operation and verify Proxmox, Kubernetes, OpenBao, and Terrakube recovery.
4. Set `TERRAKUBE_VERIFIED_CHANGE` to match `TERRAKUBE_MAINTENANCE_CHANGE`, run `tofu-workflows maintenance verify` to execute the `maintenance-canary` Job, and run `tofu-workflows maintenance resume` to clear ConfigMap `terrakube-maintenance`.

## Control-plane credentials and RBAC

Use this procedure when `critical_graph` reports maintenance class `control_credentials` in a hypervisor access workspace, or when `additive_credentials` pauses an update, replacement, or deletion in an OpenBao or Terrakube control workspace. Pure additions of new workspaces, AppRoles, or OpenBao policies pass automatically without a pause.

1. Read the full OpenTofu plan diff in the Terrakube UI to confirm that the change does not revoke permissions that Terrakube, OpenBao, or control-plane host workspaces need to authenticate.
2. If the plan rotates a live Proxmox API token or OpenBao AppRole credential that active runs use, inspect `kubectl -n terrakube get jobs` and wait until unrelated active Jobs finish.
3. Open the paused run in the Terrakube UI, record what changed in the justification field, and select **Approve**.
4. Queue one `plan-only` preview on a workspace that consumes the modified credential or policy and confirm that initialization and plan succeed.

If a broken credential change locks out Terrakube or OpenBao, recover access from an operator workstation with the offline disaster-recovery credentials documented in [secrets.md](secrets.md).

## Handle a confirmed false positive

When a `soft_mandatory` policy pauses a change that cannot interrupt control-plane availability, choose the smallest matching remedy:

1. For a one-time safe change, select **Approve** in the Terrakube UI as a member of `Infrastructure Administrators` and record why the change is safe in the audit justification.
2. For a repeatable safe in-place attribute update, add the resource type and attribute to the `safe_updates` policy set parameter in the Terrakube governance workspace and add a matching unit test under `policies/`.
3. For a temporary rule waiver on a specific workspace or resource, declare a time-bounded `terrakube_policy_exemption` with a ticket reference, justification, and expiration timestamp in the Terrakube governance workspace.
