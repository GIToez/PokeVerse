#!/usr/bin/env python3
"""One pass over the generated regions: green trees and bushes standing on snow become snowy
pines, snowy trees on grass become green ones (restyle_terrain.py now lays them out that way).

    scripts/mapper/fix_tree_biomes.py [--map mapper/map/dev.otbm]
"""
import argparse
import os
import random
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import autoborder  # noqa: E402
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
import restyle_terrain as R  # noqa: E402


def read_raw(data, keys):
    """{(x, y, z): RawTile} for the given tiles, in one pass."""
    out = {}
    area = cur = None
    for ev, t, depth, a, b, _ in pvmap.walk(data):
        if ev == 'open':
            if t == pvmap.TILE_AREA:
                area = struct.unpack_from('<HHB', pvmap.unescape(data[a:b]), 0)
            elif t in (pvmap.TILE, pvmap.HOUSETILE):
                p = pvmap.unescape(data[a:b])
                k = (area[0] + p[0], area[1] + p[1], area[2])
                cur = None
                if k in keys:
                    _, _, house, flags, item = pvmap.parse_tile_props(p, t == pvmap.HOUSETILE)
                    cur = (k, pvmap.RawTile(house, flags, item, b))
        elif t in (pvmap.TILE, pvmap.HOUSETILE) and cur is not None:
            cur[1].children = data[cur[1].children:b - 1]
            out[cur[0]] = cur[1]
            cur = None
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--map', default=R.DEV)
    args = ap.parse_args()
    B = autoborder.Brushes()
    D = R.doodad_ids()
    snowy = set(R.EXTRA_TREES)
    for n in ('snowy dead trees', 'snowy alive trees', 'snowy trees'):
        snowy.update(D.get(n, ()))
    green = set()
    for n in ('green trees', 'trees', 'bushes', 'blueberry bushes'):
        green.update(D.get(n, ()))
    green -= snowy
    to_snowy = [2698, 7023, 8139]
    to_green = [i for i in D.get('green trees', []) if i not in snowy] or [2700]
    rng = random.Random(9)
    data = open(args.map, 'rb').read()

    def wanted(x, y):
        return (any(x0 <= x <= x1 and y0 <= y <= y1 for x0, y0, x1, y1 in R.REGIONS.values())
                and not any(a <= x <= c and b <= y <= d for a, b, c, d in R.NEVER))

    # one pass that keeps only the tiles to fix
    fixes = {}
    area = tile = None
    for ev, t, depth, a_, b_, _ in pvmap.walk(data):
        if ev == 'open':
            if t == pvmap.TILE_AREA:
                area = struct.unpack_from('<HHB', pvmap.unescape(data[a_:b_]), 0)
            elif t in (pvmap.TILE, pvmap.HOUSETILE):
                p = pvmap.unescape(data[a_:b_])
                x, y = area[0] + p[0], area[1] + p[1]
                tile = None
                if wanted(x, y):
                    _, _, _, _, item = pvmap.parse_tile_props(p, t == pvmap.HOUSETILE)
                    tile = [(x, y, area[2]), [item] if item is not None else [], depth]
            elif t == pvmap.ITEM and tile is not None and depth == tile[2] + 1:
                tile[1].append(struct.unpack_from('<H', pvmap.unescape(data[a_:a_ + 4]), 0)[0])
        elif t in (pvmap.TILE, pvmap.HOUSETILE) and tile is not None:
            k, ids = tile[0], tile[1]
            tile = None
            g = B.by_item.get(ids[0]) if ids else None
            if g is None:
                continue
            if g.name in R.SNOWY and any(i in green for i in ids[1:]):
                fixes[k] = [ids[0]] + [rng.choice(to_snowy) if i in green else i for i in ids[1:]]
            elif g.name == 'grass' and any(i in snowy for i in ids[1:]):
                fixes[k] = [ids[0]] + [rng.choice(to_green) if i in snowy else i for i in ids[1:]]
    base = read_raw(data, set(fixes))
    edit = johto_edit.Edit(base)
    for k, ids in fixes.items():
        edit.set(k, ids)
    print('%d tiles fixed' % len(fixes))
    new, remove = edit.tiles()
    pvmap.write_map(data, args.map, new, remove)
    print('wrote', args.map)


if __name__ == '__main__':
    main()
