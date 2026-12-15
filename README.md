# Meta ENS - Data Center Fabric Labs

Hands-on lab portfolio built during a three-week study sprint (Oct 21 - Nov 10, 2026) preparing for Meta's **Network Engineer, Deployment & Support** role in **Edge & Network Services (ENS)** - data center deployment focus - plus the Bash/Python automation work that grew out of operating the fabric.

## What this is

Leaf-spine (Clos) data center fabrics, built and deliberately broken: deployment lifecycle, fabric routing (eBGP / IS-IS), physical-layer fundamentals, and the automation habits used to deploy and operate networks at scale.

## Lab environment

- Apple Silicon MacBook (M5) running an OrbStack Ubuntu VM (`clab`)
- [Containerlab](https://containerlab.dev) orchestrating containerized network OS images
- FRRouting 10.1.2 nodes (leaf/spine); FRR daemon files are bind-mounted into the topology so every redeploy comes up with the right daemons already running, and node configs are applied live with `vtysh -f`

## Labs

| Lab | Focus | Status |
| --- | --- | --- |
| [Day 1 fabric](labs/day1-fabric/) | 4-node leaf-spine bring-up (leaf1/leaf2/spine1/spine2); FRR daemon setup (`bgpd`/`isisd`/`staticd`) baked into the topology via bind mounts. Current configs in that folder are the evolved dual-stack state | Done |
| bgp01 | Two-router eBGP (AS 65001 <-> AS 65002), loopback advertisement, break-fix drill (shutdown neighbor, watch session/prefixes/ping fail, restore) | Done |
| [Day 2 - eBGP fabric](labs/day02-ebgp-fabric/) | eBGP across the fabric: shared spine AS 65000, leaf ASes 65101/65102, loopback + server-subnet advertisement, ECMP | Done |
| Day 3 | BGP troubleshooting - deliberately breaking the fabric, including RFC 8212 (`ebgp-requires-policy`) Established-with-zero-prefixes behavior, admin-down vs unreachable, and origination vs propagation | Done |
| Day 4 | IS-IS level-2 underlay on the same fabric: point-to-point links, passive loopbacks | Done |
| IPv6 dual-stack | IPv6 addressing and dual-stack eBGP with explicit route-map policy in both families; forwarding and break-fix drills | Done |

## Scripts

[scripts/](scripts/) - Bash/Python tools for operating the fabric, built in a Python/Bash network-automation program:

- `health_chk.sh` - container and loopback-ping health checks with verdict exit code
- `backup_cfg.sh` - timestamped running-config backups for all four nodes, diffable across time
- `parse_bgp.py` - parses `show bgp summary`, flags non-established neighbors, verdict exit code

## Themes across the sprint

- Meta DC fabric architecture: Clos/spine-leaf, planes and pods, Wedge / Minipack / FBOSS
- Fabric routing: eBGP (RFC 7938 style) and IS-IS; failure domains and blast radius (capacity vs. reachability)
- Fiber, optics, and physical-layer deployment
- Deployment automation (Python/Linux), vendor and on-site operations

## Layout

- `labs/` - one folder per lab: topology file, node configs, and a README with the goal, addressing plan, and verification output
- `scripts/` - fabric operations scripts with sample captures
- `notes/` - concept checks and interview-style Q&A from each study day
