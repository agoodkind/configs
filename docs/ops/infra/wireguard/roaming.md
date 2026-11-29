# WireGuard endpoint roaming across multiple WANs

WireGuard learns a peer's endpoint from authenticated traffic, so a peer behind
several public WAN addresses can move a tunnel onto whichever address sent the
latest valid packet.

## How endpoint roaming works

An endpoint is the remote IP address and UDP port that WireGuard uses for a
peer. A configured hostname or address provides the initial endpoint. After
traffic starts, WireGuard replaces that value with the source address and port
of the latest correctly authenticated packet.

The [`wg(8)` configuration reference](https://git.zx2c4.com/wireguard-tools/tree/src/man/wg.8)
defines this update as standard endpoint behavior. Authentication makes roaming
safe when a peer changes address, but it does not show whether the new address
uses the intended WAN.

## Why several WANs create path drift

A multi-WAN gateway normally keeps one connection symmetric. It records the
provider that received a new inbound connection and sends replies through that
provider.

WireGuard control traffic can open another connection later. A rekey, a peer
address change, or lost connection-tracking state can make the next packet new
to the gateway. If that packet leaves through another provider, the remote peer
authenticates it and learns the other provider's public address. The tunnel has
then drifted even though each individual connection followed a valid route.

Path drift becomes a failure when the two providers do not offer equivalent
reachability. One path can drop packets, retain stale firewall state, or lose
the peer's new prefix while the other path remains healthy. WireGuard continues
to use the last authenticated source until later traffic teaches it another
endpoint.

## Limits of broader fixes

Stock `wg` and `wg-quick` do not expose a setting that disables authenticated
endpoint roaming. Disabling that behavior would also remove the address-change
handling that roaming provides.

A static suburban endpoint would prevent DNS from selecting another provider.
It would therefore replace multi-WAN failover with a single fixed path.

Forcing every inbound packet onto one provider would discard the ingress choice
and break reply symmetry for other services that use the same public addresses.
