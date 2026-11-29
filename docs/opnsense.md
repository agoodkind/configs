# OPNsense router

OPNsense provides LAN routing and network services for goodkind.io. Its configuration defines interfaces, addresses, VLANs, DHCP reservations, and aliases.

## LAN

OPNsense provides the household LAN and separates it into trust zones. It terminates the WireGuard tunnels and runs the NAT64 translator that lets IPv6-only clients reach the IPv4 internet. The guest and captive-portal zone does not support IPv6, by design.

## Anchored services

A few services run on the router itself rather than on a guest. OPNsense runs Unbound as the household resolver, forwarding upstream queries to NextDNS, and the DHCP servers for the LAN.

## WireGuard

OPNsense is the single WireGuard hub for the homelab, so every roaming tunnel terminates on it. The tunnel that matters for infrastructure connects the suburban testbed hypervisor back to production, and the rest are personal access paths that let a few laptops and a phone reach the network from outside.

## Reading the current state

To see the router's live state rather than what a doc claims, reach it over SSH, preferring IPv6 per [access.md](ops/infra/access.md), and read it directly. Read the router's own configuration (interfaces, VLANs, DHCP reservations, gateways, aliases) through the GUI, or over the out-of-band serial channel per [daemon.md](ops/opnsense/daemon.md). These commands are read-only:

```bash
ssh agoodkind@<router> 'ifconfig -a'                       # interfaces and their addresses
ssh agoodkind@<router> 'netstat -rn'                       # the kernel routing table
ssh agoodkind@<router> 'sudo vtysh -c "show bgp summary"'  # BGP neighbors and state
ssh agoodkind@<router> 'sudo pfctl -sn'                    # the loaded NAT rules
```
