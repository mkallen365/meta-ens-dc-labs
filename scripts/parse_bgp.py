#!/usr/bin/env python3
"""Parse FRR 'show bgp summary' output and flag non-established neighbors.

Usage: python3 parse_bgp.py [summary-file]
Exits 0 when every neighbor is established, 1 when any are flagged.
"""

import sys


def parse(filename):
    established = 0
    flagged = 0
    with open(filename) as f:
        for line in f:
            parts = line.split()
            if len(parts) < 10:
                continue
            neighbor = parts[0]
            if "." not in neighbor and ":" not in neighbor:
                continue
            state = parts[9]
            if state.isdigit():
                established += 1
                print(f"OK   {neighbor} prefixes recieved: {state}")
            else:
                flagged += 1
                print(f"Check   {neighbor} state: {state}")
    print(f"Summary: {established} established, {flagged} flagged")
    return flagged


def main():
    filename = sys.argv[1] if len(sys.argv) > 1 else "bgp_summary.txt"
    flagged = parse(filename)
    return 1 if flagged else 0

if __name__ == "__main__":
    sys.exit(main())
