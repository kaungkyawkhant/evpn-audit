#!/usr/bin/env bash
# reset.sh - undo the 3 planted faults so the EVPN fabric is healthy again.
# Safe to run any time, even if the fabric is not broken.
# Usage: bash faults/reset.sh

LAB="clab-evpn-fabric"
LEAF1="$LAB-leaf1"
LEAF2="$LAB-leaf2"

echo "== Fault 1: restore route target 65000:1000 on leaf2"
docker exec "$LEAF2" vtysh \
  -c "conf t" \
  -c "router bgp 65102" \
  -c "address-family l2vpn evpn" \
  -c "vni 1000" \
  -c "no route-target import 65000:9999" \
  -c "route-target import 65000:1000" \
  -c "end" 2>/dev/null

echo "== Fault 2: map VLAN 10 back to vni1000 on leaf1"
docker exec "$LEAF1" bridge vlan add dev vni1000 vid 10 pvid untagged 2>/dev/null

echo "== Fault 3: activate EVPN toward spine2 (swp2) on leaf1"
docker exec "$LEAF1" vtysh \
  -c "conf t" \
  -c "router bgp 65101" \
  -c "address-family l2vpn evpn" \
  -c "neighbor swp2 activate" \
  -c "end" 2>/dev/null

echo "== Refresh EVPN routes on both leaves"
for leaf in "$LEAF1" "$LEAF2"; do
  docker exec "$leaf" vtysh -c "clear bgp l2vpn evpn * soft" >/dev/null 2>&1
done

echo "== Waiting 15 seconds for routes to settle"
sleep 15

echo "== Check: each leaf should show swp1 and swp2 Established, VNI 1000 with 1 remote VTEP"
for leaf in "$LEAF1" "$LEAF2"; do
  echo "--- $leaf"
  docker exec "$leaf" vtysh -c "show bgp l2vpn evpn summary" | grep -E "swp[12]"
  docker exec "$leaf" vtysh -c "show evpn vni" | grep -E "^1000"
  docker exec "$leaf" bridge vlan show dev vni1000 | grep -E "\b10\b"
done

echo "== Reset done. Run /evpn-audit to confirm 6 PASS."
