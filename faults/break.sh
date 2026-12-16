# 1. Wrong route target on leaf2
docker exec clab-evpn-fabric-leaf2 vtysh -c "conf t" -c "router bgp 65102" \
  -c "address-family l2vpn evpn" -c "vni 1000" \
  -c "no route-target import 65000:1000" -c "route-target import 65000:9999"
# 2. VLAN-to-VNI mapping missing on leaf1
docker exec clab-evpn-fabric-leaf1 bridge vlan del dev vni1000 vid 10
# 3. EVPN address family off toward spine2 on leaf1 (swp2)
docker exec clab-evpn-fabric-leaf1 vtysh -c "conf t" -c "router bgp 65101" \
  -c "address-family l2vpn evpn" -c "no neighbor swp2 activate"

