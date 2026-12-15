# Network Automation Scripts

Bash and Python scripts built for operating the Containerlab leaf-spine
fabric in `labs/day1-fabric/`, from a Python/Bash network-automation
training program (Weeks 1-3). Common habits across all three: inventory
driven from a file (not hardcoded), pass/fail summary, and a verdict exit
code so cron or another script can act on the result without parsing prose.

Run from this directory. The Bash scripts read `nodes.txt` by default
(leaf1, leaf2, spine1, spine2) and accept a different inventory file as
the first argument; they expect containers named `clab-day1-fabric-<node>`.

## health_chk.sh (Bash)

Five checks: each fabric container running, plus a loopback-to-loopback
ping (leaf1 -> leaf2) sourced from the loopback so it proves the routed
path, not just link state. Timestamped PASS/FAIL log file, summary, exit
code 0 only if everything passed.

    ./health_chk.sh
    echo "exit code: $?"

## backup_cfg.sh (Bash)

Captures `show running-config` from every node via
`docker exec ... vtysh` into a timestamped folder,
`backups/<timestamp>/<node>.cfg`, so a new backup never overwrites an
older one and any two sets can be diffed to prove what changed. A backup
only counts as PASS if the captured file is non-empty.

    ./backup_cfg.sh
    diff -r backups/<older> backups/<newer>

## parse_bgp.py (Python)

Parses FRR `show bgp summary` output and sorts neighbors into established
(numeric State/PfxRcd = prefixes received) vs flagged (word state such as
Idle or (Policy)). Takes the capture file as an argument, defaulting to
`bgp_summary.txt`; exits 1 if anything is flagged, 0 if all established.

    python3 parse_bgp.py                  # sample capture, all established
    python3 parse_bgp.py test_summary.txt # synthetic capture, one Idle neighbor

Sample captures are included so the parser can be run without a live lab:
`bgp_summary.txt` (dual-stack, 4 established) and `test_summary.txt`
(1 established, 1 flagged).
