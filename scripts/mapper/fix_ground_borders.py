#!/usr/bin/env python3
"""Hoenn's, Sinnoh's and Unova's ground: borders where two grounds meet without one.

    scripts/mapper/fix_ground_borders.py [--map mapper/map/dev.otbm] [--dry-run] [--report out.txt]

Buildings, yards and gardens copied into the new regions brought their own ground (a farm's dirt,
a yard's sand, a garden's grass) and set it down on the region's ground as square patches with
hard edges, some still with the borders of where they came from. Here every ground-floor tile of
those regions whose ground meets another ground (RME's brushes, grounds.xml) and lacks the
borders RME's auto-border puts there gets them (autoborder.py, as the town builder and
fix_town_lawn.py do), in place of the borders it had, so the patches blend in like hand-painted
Kanto. A tile whose borders already include the right ones is left alone, and no item other than
border pieces changes.

The patches are square, too: first their outer corners are rounded off. A tile of a small patch
(at most PATCH_MAX tiles of dirt, sand or the like, mostly ringed by grass) with grass on five or
more of its eight sides becomes grass, unless it touches something that isn't natural ground (a
house's floor, a doorway), so the paths to the doors stay. Kanto, Johto and the Orange Islands are not touched.
"""
import argparse
import os
import struct
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import autoborder  # noqa: E402
import johto_edit  # noqa: E402
import pvmap  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
Z = 7
# 079-weather.lua's boxes, without Johto's and the Orange Islands' (Unova's box takes a strip of Hoenn's sea)
REGIONS = {
    'unova': (0, 0, 1750, 772),
    'hoenn': (48, 773, 2224, 2249),
    'sinnoh': (100, 2250, 2300, 3742),
}
JOHTO = (1700, 20, 3048, 1270)
PATCH_MAX = 400
PATCH_BRUSHES = {'dirt', 'sand', 'earth', 'gravel', 'lawn'}
FOUR = ((0, -1), (-1, 0), (1, 0), (0, 1))


def in_regions(x, y):
    if JOHTO[0] <= x <= JOHTO[2] and JOHTO[1] <= y <= JOHTO[3]:
        return False
    return any(x0 <= x <= x1 and y0 <= y <= y1 for x0, y0, x1, y1 in REGIONS.values())


def scan(data, B):
    """{(x, y): (ground id, its border items)} of the regions' open ground floor: inside a house
    or under a floor or roof (a tile on the floor above) is left out."""
    out = {}
    covered = set()
    area = None
    tile = None       # [key, ids, depth]
    for ev, t, depth, a, b, _ in pvmap.walk(data):
        if ev == 'open':
            if t == pvmap.TILE_AREA:
                area = struct.unpack_from('<HHB', pvmap.unescape(data[a:b]), 0)
            elif t in (pvmap.TILE, pvmap.HOUSETILE):
                tile = None
                if area[2] == Z - 1:
                    p = pvmap.unescape(data[a:b])
                    covered.add((area[0] + p[0], area[1] + p[1]))
                elif area[2] == Z and t == pvmap.TILE:
                    p = pvmap.unescape(data[a:b])
                    x, y = area[0] + p[0], area[1] + p[1]
                    if in_regions(x, y):
                        _, _, _, _, item = pvmap.parse_tile_props(p, False)
                        tile = [(x, y), [item] if item is not None else [], depth]
            elif t == pvmap.ITEM and tile is not None and depth == tile[2] + 1:
                tile[1].append(struct.unpack_from('<H', pvmap.unescape(data[a:a + 4]), 0)[0])
        elif t in (pvmap.TILE, pvmap.HOUSETILE) and tile is not None:
            ids = tile[1]
            if ids:
                out[tile[0]] = (ids[0], tuple(i for i in ids[1:] if i in B.border_item_ids))
            tile = None
    for k in covered:
        out.pop(k, None)
    return out


def read_tiles(data, keys):
    """{(x, y, Z): RawTile} for the given ground-floor tiles."""
    keys = set(keys)
    out = {}
    area = cur = None
    for ev, t, depth, a, b, _ in pvmap.walk(data):
        if ev == 'open':
            if t == pvmap.TILE_AREA:
                area = struct.unpack_from('<HHB', pvmap.unescape(data[a:b]), 0)
            elif t in (pvmap.TILE, pvmap.HOUSETILE):
                cur = None
                if area[2] == Z:
                    p = pvmap.unescape(data[a:b])
                    k = (area[0] + p[0], area[1] + p[1])
                    if k in keys:
                        _, _, house, flags, item = pvmap.parse_tile_props(p, t == pvmap.HOUSETILE)
                        cur = (k + (Z,), pvmap.RawTile(house, flags, item, b))
        elif t in (pvmap.TILE, pvmap.HOUSETILE) and cur is not None:
            cur[1].children = data[cur[1].children:b - 1]
            out[cur[0]] = cur[1]
            cur = None
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--dry-run', action='store_true')
    ap.add_argument('--report', help='write the changed tiles here, one "x y" a line')
    args = ap.parse_args()
    B = autoborder.Brushes()
    data = open(args.map, 'rb').read()
    ground = scan(data, B)
    print('%d ground tiles read' % len(ground))

    def brush(k):
        g = ground.get(k)
        return B.by_item.get(g[0]) if g else None

    # round the corners of small patches
    grass = B['grass']
    rng = np.random.default_rng(7)
    ids_g, w = zip(*grass.items)
    w = np.array(w, float) / sum(w)
    seen, rounded = set(), set()
    for start, (gid, _) in ground.items():
        b0 = B.by_item.get(gid)
        if start in seen or b0 is None or b0.name not in PATCH_BRUSHES:
            continue
        patch, todo, edge = [], [start], []
        seen.add(start)
        while todo and len(patch) <= PATCH_MAX:
            k = todo.pop()
            patch.append(k)
            for dx, dy in FOUR:
                n = (k[0] + dx, k[1] + dy)
                if brush(n) is b0:
                    if n not in seen:
                        seen.add(n)
                        todo.append(n)
                else:
                    edge.append(brush(n))
        if todo or not edge or sum(1 for e in edge if e is grass) < 0.8 * len(edge):
            continue
        for x, y in patch:
            around = [brush((x + dx, y + dy)) for dx, dy in autoborder.NEIGHBOURS]
            if sum(1 for n in around if n is grass) >= 5 and all(n is not None for n in around):
                rounded.add((x, y))
    for k in rounded:
        ground[k] = (int(rng.choice(ids_g, p=w)), ())
    print('%d patch corners rounded off' % len(rounded))

    near = {(x + dx, y + dy) for x, y in rounded for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
    fixes = {}
    for k, (gid, current) in ground.items():
        center = B.by_item.get(gid)
        if center is None:
            continue
        x, y = k
        nb = [brush((x + dx, y + dy)) for dx, dy in autoborder.NEIGHBOURS]
        if k not in near and all(n is None or n is center for n in nb):
            continue
        border = B.borders_for(center, nb)
        # a border that matches its neighbours stays as it is (hand-placed extras included)
        if k in near and set(border) != set(current):
            fixes[k] = border
        elif k in rounded or (border and (not current or not set(border) <= set(current))):
            fixes[k] = border
    print('%d tiles get borders' % len(fixes))
    if args.report:
        with open(args.report, 'w') as f:
            for x, y in sorted(fixes):
                f.write('%d %d\n' % (x, y))
    if args.dry_run or not fixes:
        return
    base = read_tiles(data, fixes)
    edit = johto_edit.Edit(base)
    for (x, y), border in fixes.items():
        k = (x, y, Z)
        ids = edit.get(k)
        first = ground[(x, y)][0] if (x, y) in rounded else ids[0]
        edit.set(k, [first] + border + [i for i in ids[1:] if i not in B.border_item_ids])
    tiles, remove = edit.tiles()
    pvmap.write_map(data, args.map, tiles, remove)
    print('wrote %s' % args.map)


if __name__ == '__main__':
    main()
