# Verify offline VM boot and network recovery

A Linux virtual machine (VM) that uses Netplan and `systemd-networkd` can hang during startup when a network outage occurs. Netplan can mark an Ethernet definition with `optional: true`. When systemd excludes `systemd-networkd-wait-online.service` from `network-online.target`, Linux finishes booting offline and recovers automatically after connectivity returns.

This procedure runs four disruptive network tests against a single managed VM:

- Reboot while a VM's network adapter has a disconnected link.
- Reboot with the link up while the VM cannot connect to its default gateway.
- Reboot while DNS requests fail and direct IP traffic succeeds.
- Disconnect and reconnect a VM's network adapter while Linux runs.

Each test interrupts network traffic on that VM. Test one VM at a time during an approved maintenance window.

## 1. Identify a target VM and confirm recovery paths

1. Look up a target VM ID, Proxmox host, and network adapter hardware address (MAC address) in [host inventory](../opentofu/hosts/). Exclude containers and unmanaged guests.
2. Open a serial console from the Proxmox host with `qm terminal <vmid>` (see [access.md](access.md)), and confirm that the Proxmox guest agent responds without guest networking:

   ```bash
   ssh root@<proxmox-host> 'qm agent <vmid> ping'
   ```

   Keep both recovery paths available throughout testing.
3. Compare the VM ID, Proxmox host, and guest MAC address (`ip link show`) with host inventory. Stop if any value differs.
4. Record current addresses, routes, DNS servers, and boot ID inside the VM before changing anything:

   ```bash
   ip addr show
   ip route show
   ip -6 route show
   resolvectl status
   cat /proc/sys/kernel/random/boot_id
   ```

5. Check storage health and application availability. For a clustered service, confirm that enough healthy members remain to maintain quorum and serve requests. Move workloads that can run elsewhere without discarding local data.
6. If this VM runs or supports Terrakube deployment jobs, follow [Terrakube maintenance checks](https://github.com/agoodkind/tofu-workflows/blob/main/docs/maintenance.md) from an independent operator machine to pause new jobs and let active runs finish.
7. Schedule an automatic restoration timer on the Proxmox host or an independent management host before isolating the VM (for example, `systemd-run --on-active=5m` to restore link state or remove a temporary firewall rule). Limit each restoration to the selected adapter or test rule. Stop if isolation would affect a shared bridge or physical port.

## 2. Check Netplan and systemd-networkd startup settings

1. Match the adapter MAC address to a Netplan Ethernet definition ID, which can differ from a Linux interface name. Confirm that `optional` returns `true`:

   ```bash
   netplan get ethernets
   netplan get ethernets.<definition-id>.optional
   ```

2. Reload systemd units and inspect `systemd-networkd-wait-online.service` and `network-online.target`:

   ```bash
   systemctl daemon-reload
   systemctl is-enabled systemd-networkd-wait-online.service
   systemctl list-dependencies --plain network-online.target
   ```

   Note that `systemctl is-enabled` returns a nonzero exit status when systemd disables a service. Stop if a systemd override called a mask blocks `systemd-networkd-wait-online.service` or if `network-online.target` still depends on it. Investigate any other interface that requires a network wait before testing.

## 3. Run each failure test

Start each test from a healthy VM and watch startup on the Proxmox console. Measure boot time from power on and recovery time from restoration.

1. Reboot with normal connectivity and record baseline startup time and boot ID.
2. Disconnect only the selected adapter and reboot:
   - For a bridged VM on Proxmox, set `link_down=1` on that virtual adapter only.
   - For a dedicated hardware virtual function, disable link state on that virtual function only (`ip link set <pf> vf <n> state disable` on the Proxmox host).
   - Leave shared bridges and physical ports unchanged.
   - Confirm on the console that the adapter does not report a physical link signal (carrier) throughout startup. Restore original link state or allow the five-minute automatic restoration timer to restore it.
3. Keep the adapter link up and block traffic between this VM and its default gateway with a scoped temporary rule matching only this VM's address. Confirm that a request outside its subnet fails. Reboot, confirm that isolation persists across boot, and remove that rule.
4. Block UDP and TCP port 53 from this VM to its configured DNS resolvers. Confirm that a fresh lookup fails while a request to an IP address succeeds. Reboot, confirm that DNS still fails while IP requests succeed, and remove that rule.
5. Disconnect and reconnect only this adapter while Linux runs. Confirm that `/proc/sys/kernel/random/boot_id` stays unchanged.
6. Reboot with normal connectivity and confirm that addresses, routes, and DNS servers match the baseline values recorded earlier.

After each reboot, run these checks from the console:

```bash
systemctl is-active multi-user.target
journalctl -b -o short-monotonic -u systemd-networkd-wait-online.service
```

If startup stalls, run `systemctl list-jobs` and inspect logs for each pending unit with `journalctl -b -u <unit>`. An application service can delay boot while waiting to report readiness.

## 4. Verify recovery limits

Each test must meet every timing and intervention limit below without manual service restarts or extra reboots.

Recovery limits:

| Check | Limit |
| --- | --- |
| Linux activates `multi-user.target` and Proxmox guest agent responds to `ping`, even offline | 60 seconds from power on |
| `systemd-networkd-wait-online.service` starts | 0 starts |
| VM regains expected addresses, routes, off-subnet access, and DNS resolution | 30 seconds from restoration |
| Kubernetes node reports `Ready`, for a Kubernetes VM | 3 minutes from restoration |
| Storage replicas and application health checks recover | 5 minutes from restoration |
| Manual service restarts or extra reboots | 0 interventions |

1. For a Kubernetes VM, run `kubectl get node <node>`, restore scheduling after the node reports `Ready`, check storage health, and send an application request from a healthy client.
2. If testing paused Terrakube deployment jobs, verify credential access and run a test job before resuming normal jobs.
3. Run a fresh OpenTofu plan for the workspace that manages this VM after the final reboot and confirm zero additions, changes, and deletions.

## 5. Recover from a failed test

1. Restore original adapter settings and remove only the temporary isolation rules for this VM.
2. Confirm network connectivity before canceling automatic restoration timers.
3. If a configuration change prevents recovery, use the Proxmox console to restore recorded Netplan settings and startup policy, then reconcile OpenTofu with a known working revision.
4. Verify cluster membership and service health before resuming deployment jobs or testing another VM.
