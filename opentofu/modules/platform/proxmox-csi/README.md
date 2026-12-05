# Proxmox CSI module

This module installs the upstream Proxmox CSI chart and creates a StorageClass
with `Retain` and `WaitForFirstConsumer`. Removing a claim preserves its backing
disk. Kubernetes selects a node before the driver provisions the disk.

The caller configures the Helm provider and supplies an existing namespace and
Secret. The namespace must allow privileged pods. The Secret contains the
Proxmox cluster configuration under the selected data key. The module passes
the Secret reference to the chart and does not read its contents.

Every participating Kubernetes node must have a
`topology.kubernetes.io/region` label matching `region` and a
`topology.kubernetes.io/zone` label matching its Proxmox node name. The selected
datastore must exist in each allowed zone. Each virtual machine must use the
`VirtIO SCSI single` or `VirtIO SCSI` controller type for disk attachment.

The chart creates the driver workloads and their Kubernetes permissions.
The node driver and controller tolerate taints on the selected region's nodes.
The module does not create Proxmox credentials or node topology labels.

The [upstream installation requirements](https://github.com/sergelogvinov/proxmox-csi-plugin/blob/v0.22.1/docs/install.md)
define the Proxmox API permissions and Secret format.
