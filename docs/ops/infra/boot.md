# Test VM startup and network recovery

Use this procedure to check whether a managed virtual machine (VM) can finish booting without network access and recover when connectivity returns. Each test can interrupt workloads. Test one VM at a time during an approved maintenance window.

## Identify a test target

1. Select a VM and network interface from an approved rollout PR. Identify which OpenTofu workspace manages that interface. Check a fresh plan for the approved revision. Exclude unrelated changes from testing.
2. Check the workspace configuration and its [host inventory](../../../opentofu/hosts/). Find the VM ID, host and network adapter’s hardware address (MAC address). Stop if any value is missing or ambiguous. Exclude containers and unmanaged guests from discovery and testing.
3. Open a management console for that VM only. Compare the VM ID, host and MAC address with the inventory. Confirm which interface name this VM uses. Stop if any detail differs.
4. Identify which services depend on this VM and which other machines can serve them. Record the planned test order in the rollout PR. Start with a low-impact VM and verify recovery before choosing another. Repeat these checks whenever placement or membership changes.

## Prepare recovery

1. Record current adapter settings, addresses, routes, DNS servers and startup policy. Save a reference to a working configuration revision.
2. Verify console access and a guest agent connection without relying on guest networking. On Proxmox, run `qm agent <id> ping` on the host with the verified VM ID. Keep both recovery paths available throughout testing.
3. Check application availability and storage health. For clustered services, verify that enough healthy members will remain to make decisions and serve requests. Schedule downtime for any service that cannot stay available during testing.
4. If this VM supports deployment jobs, pause new jobs and let active runs finish. For Terrakube, review [maintenance checks](https://github.com/agoodkind/tofu-workflows/blob/main/docs/maintenance.md) and confirm a pause from an independent operator machine.
5. Record workloads on the VM. Move workloads that can run elsewhere. Respect disruption limits and local data. Stop if moving a workload would discard data or interrupt a service outside the approved window.
6. Arrange automatic restoration from the host or an independent management system. Limit each restoration to the selected adapter or test rule. Verify that restoration works before isolating the VM. Stop if isolation would affect a shared network component.

## Check startup settings

1. Identify which network configuration controls the selected adapter. For Netplan, match the adapter’s MAC address to an Ethernet definition. Run `netplan get ethernets.<id>.optional` with the definition ID and confirm that it returns `true`. A definition ID can differ from an interface name.
2. If systemd manages networking through networkd, run `systemctl daemon-reload` to regenerate startup dependencies. Record the output of `systemctl is-enabled systemd-networkd-wait-online.service`. This command can return a nonzero status for a disabled service.
3. For networkd, run `systemctl list-dependencies --plain network-online.target`. Stop if a systemd override called a mask still blocks the wait service or a startup link still requests it. If another interface requires a network wait, investigate that dependency before testing. Leave unrelated interfaces unchanged.
4. Compare addresses, routes and DNS servers with the values recorded before testing. Stop if any difference falls outside the approved change.

## Exercise each failure

Start each case from a healthy VM. Watch startup through the console. Record the VM’s boot ID and measure elapsed time from the host. Restore connectivity and verify recovery after each case.

1. Reboot with networking available and record normal startup time.
2. Disconnect only the selected adapter and reboot. For a bridged VM, disconnect its individual virtual link. For a dedicated hardware virtual function, change only that function’s link state. Leave shared ports and bridges unchanged. Confirm through the console that the adapter reports a disconnected link throughout startup. Restore its original link state five minutes after power on.
3. Keep the link up and isolate only this VM from its default gateway. Confirm that a request outside its subnet fails. Reboot, verify that isolation persists and restore connectivity.
4. Block DNS requests only from this VM to its configured resolvers. Verify that a fresh lookup fails while a request to an IP address succeeds. Reboot, check again and remove the test rule.
5. Disconnect and reconnect only this adapter while the VM runs. Confirm that its boot ID stays unchanged.
6. Reboot with normal connectivity and repeat the startup checks.

For each systemd boot, run `systemctl is-active multi-user.target` from the console to confirm that Linux finished normal startup. When networkd manages the interface, check `journalctl -b -o short-monotonic -u systemd-networkd-wait-online.service` for any attempt to start the wait service. If startup stalls, record `systemctl list-jobs` and inspect logs for each pending service. An application can delay boot while it waits to report readiness.

## Verify recovery

Measure startup from power on. Measure recovery from the moment an operator or timer reverses each test restriction. Apply workload checks to services identified during preparation.

| Check | Limit |
| --- | --- |
| The guest agent responds and Linux finishes normal startup, even offline. | 60 seconds from power on |
| The network wait service starts. | 0 starts |
| The VM regains its expected address, route, off-subnet access and DNS resolution. | 30 seconds from restoration |
| A Kubernetes node reports Ready, if applicable. | 3 minutes from restoration |
| Storage replicas and application health checks recover. | 5 minutes from restoration |
| An operator restarts a service or reboots the VM to recover. | 0 interventions |

1. For a Kubernetes workload, match the VM to its current node and check `kubectl get node <node>`. Restore scheduling when the node reports Ready. Check storage health and send an application request from a healthy client. Confirm fresh samples for monitoring services.
2. If testing required a deployment pause, verify access to credentials and run a test job before resuming normal work.
3. Run a fresh workspace plan after the final reboot. Require zero additions, changes and deletions. If a separate cleanup removes tracking entries, verify those removals after cleanup.
4. In the rollout PR, record the VM ID, scenario, boot ID, measured times, health checks, wait service logs and plan link. Record any missed limit and recovery action. Exclude credentials.

## Stop after a failure

Restore the original adapter settings and remove only the test rules for this VM. Confirm connectivity before canceling automatic restoration. If a configuration change prevents recovery, use the console to restore the recorded settings and previous startup policy. Reconcile OpenTofu with the last working revision. Verify service health and cluster membership before resuming jobs. Keep the rollout paused until the failing case passes.
