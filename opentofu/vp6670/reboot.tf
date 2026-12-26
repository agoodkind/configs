# This file documents why vp6670 disables automatic weekly reboots to protect single-host production K3s availability.
#
# Scheduled reboots via module "scheduled_reboot" are disabled on vp6670.
# On 2026-12-24, an automatic host reboot restarted all three production Tack K3s servers simultaneously and caused an outage (TiDB log backup failed with LogBackupTaskNotFound).
# Keep automatic reboots disabled on vp6670 until production K3s control-plane and workload nodes span multiple Proxmox hosts and tolerate an unplanned single-host reboot.
