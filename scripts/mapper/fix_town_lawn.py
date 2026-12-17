#!/usr/bin/env python3
"""Sinnoh's and Unova's towns: the lawn (106, the darker green) painted as Kanto's town grass.

    scripts/mapper/fix_town_lawn.py [--map mapper/map/dev.otbm] [--dry-run]

build_region_towns.py left the clearing round each town (and the ends of the routes inside it) as
the 'lawn' brush, a darker green than the 'grass' every Kanto, Johto and Hoenn town has, so the
two shades sat side by side in the streets. Here every lawn tile on the ground floor of a Sinnoh
or Unova town (and the land just round it) becomes grass, and the borders round them are redone
by RME's rules (autoborder), as the town builder does them. Nothing else on a tile changes.
"""
import argparse
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import autoborder  # noqa: E402
import johto_edit  # noqa: E402
import pvmap  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
ENV = os.path.join(ROOT, 'core', 'client-redemption', 'pokeverse-modern', 'modules', 'game_environment')
Z = 7
PAD = 3


def town_boxes():
    import re
    boxes = {}
    for region in ('sinnoh', 'unova'):
        s = open(os.path.join(ENV, 'areas_%s.lua' % region), encoding='utf-8').read()
        for m in re.finditer(r'\{\s*(\d+),\s*(\d+),\s*(\d+),\s*(\d+),\s*(\d+),\s*(\d+),\s*"([^"]*)"', s):
            x0, y0, _, x1, y1, _ = map(int, m.groups()[:6])
            name = m.group(7)
            if name.startswith(('Route', 'Outskirts', 'Pokemon', 'Sinnoh Sea', 'Unova Sea')) or 'House' in name:
                continue
            b = boxes.setdefault(name, [x0, y0, x1, y1])
            b[0], b[1], b[2], b[3] = min(b[0], x0), min(b[1], y0), max(b[2], x1), max(b[3], y1)
    return {n: (b[0] - PAD, b[1] - PAD, b[2] + PAD, b[3] + PAD) for n, b in boxes.items()}


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    B = autoborder.Brushes()
    lawn, grass = B['lawn'], B['grass']
    rng = np.random.default_rng(106)
    data = open(args.map, 'rb').read()
    boxes = town_boxes()
    read = johto_edit.read_boxes(data, boxes)
    edit = johto_edit.Edit({k: v for b in read.values() for k, v in b.items()})
    ids_g, w = zip(*grass.items)
    w = np.array(w, float) / sum(w)

    changed = set()
    for name, (x0, y0, x1, y1) in boxes.items():
        n = 0
        for (x, y, z) in list(read[name]):
            # inside the town's own box: the padding is only read, so the borders see past it
            if z != Z or not (x0 + PAD <= x <= x1 - PAD and y0 + PAD <= y <= y1 - PAD):
                continue
            ids = edit.get((x, y, z))
            if ids and B.by_item.get(ids[0]) is lawn:
                edit.set((x, y, z), [int(rng.choice(ids_g, p=w))] + ids[1:])
                changed.add((x, y))
                n += 1
        if n:
            print('%-28s %5d lawn tiles' % (name, n))

    def br_at(k):
        ids = edit.get(k + (Z,))
        return B.by_item.get(ids[0]) if ids else None
    ring = {(a + dx, b + dy) for (a, b) in changed for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
    for k in ring:
        cur = edit.get(k + (Z,))
        center = br_at(k)
        if not cur or center is None:
            continue
        a, b = k
        nb = [br_at((a + dx, b + dy)) for dx, dy in autoborder.NEIGHBOURS]
        border = B.borders_for(center, nb)
        rest = [i for i in cur[1:] if i not in B.border_item_ids]
        edit.set(k + (Z,), [cur[0]] + border + rest)
    print('%d tiles repainted, %d reborderd' % (len(changed), len(ring)))
    if not args.dry_run:
        tiles, remove = edit.tiles()
        pvmap.write_map(data, args.map, tiles, remove)


if __name__ == '__main__':
    main()
