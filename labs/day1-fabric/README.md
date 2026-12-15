# Day 1 Fabric — 4-Node Leaf-Spine (eBGP + IS-IS, Dual-Stack)

A 2-leaf / 2-spine Clos fabric built with Containerlab and FRRouting 10.1.2,
grown over several study days from a plain IPv4 eBGP fabric into a dual-stack
fabric running IS-IS underlay and eBGP with explicit route-map policy.

## Topology

- leaf1 (AS 65101), leaf2 (AS 65102)
- spine1 and spine2 share AS 65000 (RFC 7938 style: spines never peer with
  each other, and own-AS rejection kills leaf-spine-leaf-spine transit paths)
- Links: leaf1-eth1/spine1-eth1, leaf1-eth2/spine2-eth1,
  leaf2-eth1/spine1-eth2, leaf2-eth2/spine2-eth2

## What the configs contain

Node configs in `configs/` are running-config captures from 2026-11-22,
verified identical to the live fabric on 2026-12-14. They include:

- IPv4 link addressing (/30s) and loopbacks (10.10.10.1/32, 10.10.10.2/32)
- IPv6 link addressing (2001:db8:1000:1::/64 through :4::/64), IPv6 loopbacks
  (2001:db8:1000:ff00::1/128, ::2/128), and server segments
  (2001:db8:1000:101::/64, :102::/64)
- Dual-stack eBGP: separate IPv4 and IPv6 sessions per neighbor, loopback and
  server-subnet advertisement, ECMP across both spines
- Explicit import/export route-maps (SPINE-IN/OUT, v6-IN/OUT) instead of the
  `no bgp ebgp-requires-policy` shortcut (RFC 8212 behavior was a Day 3 drill)
- IS-IS level-2 underlay on fabric links, point-to-point, passive loopbacks

`frr-common/` holds the `daemons` and `vtysh.conf` files bind-mounted into
every node by the topology, so bgpd/isisd/staticd start on every redeploy
without manual daemon fixes.

## Deploy

    sudo containerlab deploy -t day1-fabric.clab.yml

The topology starts the containers and daemons; node configs are then loaded
into the running containers (restarting FRR tears down the Containerlab
veth links, so configs are applied live with `vtysh -f`):

    for node in leaf1 leaf2 spine1 spine2; do
      sed -e '1,3d' -e '/^frr version/d' -e '/^frr defaults/d' -e '/^end$/d' \
        configs/$node.cfg > /tmp/$node.apply.txt
      docker cp /tmp/$node.apply.txt clab-day1-fabric-$node:/tmp/$node.apply.txt
      docker exec clab-day1-fabric-$node ls -l /tmp/$node.apply.txt
      docker exec clab-day1-fabric-$node vtysh -f /tmp/$node.apply.txt
    done

## Verify

    docker exec clab-day1-fabric-leaf1 vtysh -c "show bgp summary"
    docker exec clab-day1-fabric-leaf1 vtysh -c "show isis adjacency"
    docker exec clab-day1-fabric-leaf1 ping -I 10.10.10.1 -c 3 10.10.10.2

Expected: both spine neighbors Established in each address family, IS-IS
adjacencies up on eth1/eth2, and loopback-to-loopback ping succeeding
across either spine.
