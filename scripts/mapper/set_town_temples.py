#!/usr/bin/env python3
"""Puts the temple (where a trainer is bound, and wakes up after a faint) of every Johto, Sinnoh and
Unova town inside its Pokemon Center, the way Kanto's, the Orange Islands' and Hoenn's are.

    scripts/mapper/set_town_temples.py [--map mapper/map/dev.otbm] [--dry-run]

Those towns' temples were on the street in front of the Pokemon Center, so a trainer who fainted
woke up outside, among whatever was going on there (an event's monsters, a raid). Kanto's temple
is two tiles south of Nurse Joy's Chansey, in front of the counter: the same here, or the nearest
walkable tile under the roof to it if that one isn't. Run scripts/build_holidays.py afterwards:
the decorations' layouts and the raids are worked out from the temples.
"""
import argparse
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.dirname(HERE))
import build_holidays as B  # noqa: E402
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
import walkcheck  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
REGIONS = {'johto', 'sinnoh', 'unova'}
CHANSEY = "Nurse Joy's Chansey"
SKIP = {'Mandarin South 03'}   # an unfinished Orange town listed at 0,0,0


def chanseys(path):
    s = open(path, encoding='latin-1').read()
    out = []
    for m in re.finditer(r'<spawn centerx="(\d+)" centery="(\d+)"[^>]*>(.*?)</spawn>', s, re.S):
        for n in re.finditer(r'<npc name="%s" x="(-?\d+)" y="(-?\d+)" z="(\d+)"' % re.escape(CHANSEY), m.group(3)):
            out.append((int(m.group(1)) + int(n.group(1)), int(m.group(2)) + int(n.group(2)), int(n.group(3))))
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--spawns', default=os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml'))
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    data = open(args.map, 'rb').read()
    towns = [t for t in B.towns_of(data) if B.region_of(*t[2][:2]) in REGIONS and t[1] not in SKIP]
    nurses = chanseys(args.spawns)
    read = johto_edit.read_boxes(data, {tid: (p[0] - 14, p[1] - 14, p[0] + 14, p[1] + 14) for tid, _, p in towns})
    otb = pvmap.Otb(walkcheck.ITEMS_OTB)
    fc = walkcheck.floor_changes()
    moves = {}
    for tid, name, p in sorted(towns):
        s = B.Spots(read[tid], otb, fc)
        near = [c for c in nurses if c[2] == p[2] and max(abs(c[0] - p[0]), abs(c[1] - p[1])) <= 12]
        if not near:
            print('%-16s no Pokemon Center found: left at %d,%d,%d' % (name, *p))
            continue
        cx, cy, cz = min(near, key=lambda c: max(abs(c[0] - p[0]), abs(c[1] - p[1])))
        want = (cx, cy + 2, cz)
        cand = [(max(abs(x - want[0]), abs(y - want[1])), abs(x - want[0]), (x, y, cz))
                for x in range(cx - 3, cx + 4) for y in range(cy + 1, cy + 5)
                if s.walkable(x, y, cz) and not s.outdoors(x, y, cz) and not s.door(x, y, cz)]
        if not cand:
            print('%-16s no free tile inside the Pokemon Center: left at %d,%d,%d' % (name, *p))
            continue
        temple = min(cand)[2]
        moves[tid] = temple
        print('%-16s %d,%d,%d -> %d,%d,%d%s' % (name, *p, *temple, '' if temple == want else ' (nearest free tile)'))
    print('%d temples moved' % len(moves))
    if not args.dry_run:
        pvmap.write_map(data, args.map, {}, (), town_moves=moves)
        print('wrote', args.map)


if __name__ == '__main__':
    main()
