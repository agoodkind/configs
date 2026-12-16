#!/usr/bin/env bash
set -euo pipefail

UPLINK_INTERFACE=vmbr0
ROUTE_PROBE_ADDRESS=2606:4700:4700::1111

rm -f \
  /etc/network/interfaces.d/testbed-masquerade.conf \
  /etc/network/interfaces.d/testbed-transit-routes.conf \
  /etc/network/interfaces.d/testbed-vmbr1-ipv6.conf

while iptables -w -t nat -D POSTROUTING -s 10.240.5.0/24 -o "$UPLINK_INTERFACE" -j SNAT --to-source 10.240.0.148 2>/dev/null; do :; done
while iptables -w -t nat -D POSTROUTING -s 10.240.200.0/24 -o "$UPLINK_INTERFACE" -j MASQUERADE 2>/dev/null; do :; done

ip6tables -w -t nat -S POSTROUTING | awk '/-s 3d06:bad:b01:210::\/64 -o vmbr0 -j SNAT/ { sub(/^-A /, ""); print }' | while read -r rule; do
  # shellcheck disable=SC2086
  ip6tables -w -t nat -D $rule || true
done

sysctl --load=/etc/sysctl.d/99-p8z68-uplink-ipv6.conf
ifreload -a
rdisc6 -1 "$UPLINK_INTERFACE"
ip -6 route get "$ROUTE_PROBE_ADDRESS" dev "$UPLINK_INTERFACE"
