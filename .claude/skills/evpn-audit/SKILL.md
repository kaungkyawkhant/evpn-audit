name: evpn-audit
description: Audit an EVPN VXLAN fabric in Containerlab against intent.yaml and report PASS/FAIL per check with fixes. User for "audit the fabric", "check EVPN", "/evpn-audit".
EVPN audit
1. Run containerlab inspect and list the leaves.
2. Read intent.yaml.
3. On each leaf run the show commands below the docker exec.
4. Compare with intent.yaml and print one table: Check | Leaf | Expected | Found | PASS/FAIL.
5. For each FAIL, give the cause in one line and the exact fix commands.
6. Never change config until the user says yes. After fixes, re-run the full audit.

