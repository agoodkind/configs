# Infrastructure overview

Vault runs the production service containers and the Tack Kubernetes VM in San Francisco. Its target configuration assigns the management port to the hypervisor and a separate SFP port to guest virtual functions. Suburban runs the routing testbed in New Jersey.

Cloudflare tunnels provide private guest access and publish web services. Cloudflare hosts DNS for the domain.

OpenTofu owns nonsecret host and feature configuration. Each feature imports the shared identities and defaults that it uses. Guest preparation and controller lock selection read the same native guest definitions. Provider-free roots evaluate the selected feature for controller metadata and host artifacts.

## Collingwood multi-host Tack and data-less `xr11` compute

Collingwood runs three physical Proxmox hosts on the same Layer 2 network: `vp6670`, `r640`, and `xr11`. Two patterns let `xr11` run Tack workloads while storing zero persistent database data locally (`LAB-268`, `LAB-248`):

- Label `xr11` Kubernetes nodes as compute-only and omit local storage classes on `xr11`. Kubernetes pins stateful storage pods (TiKV, FoundationDB storage, Kafka, and OpenSearch) to `r640` and `vp6670`, while `xr11` runs stateless Tack HTTP pods, audit consumers, and stateless TiDB SQL query nodes. Those stateless pods talk to `r640` databases over the dedicated 25 Gbps link using hardware TCP offload or SMC-R.
- When `xr11` needs to run a pod that requires a block volume without storing data on `xr11` disks, `r640` exports ZFS volumes over NVMe-oF using RoCEv2 (`nvmet-rdma`). Host `xr11` attaches those remote volumes with `nvme-rdma` and exposes them to Kubernetes through a CSI driver so all blocks remain on `r640` ZFS pools while `xr11` stays stateless.
