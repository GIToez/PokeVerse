#!/usr/bin/env python3
"""Takes the stray building pieces out of Hoenn's, Sinnoh's and Unova's towns: roof edges, wall and
railing bits left floating over the grass or the street next to a building.

    scripts/mapper/fix_building_strays.py [--map mapper/map/dev.otbm] [--out <same>] [--dry]

The towns' buildings are Kanto's, copied with their upper floors (build_region_towns.py,
build_hoenn_*.py). Where a copy's upper-floor box took in a strip of the Kanto neighbour's roof or
wall, or cut a piece of the building's own top floor off from the floor under it, the piece was left
standing on its own above open ground: the "red lines" and the short wall and railing stubs beside
buildings.

A piece here is a tile above the ground floor holding a wall, window, railing, roof ... (by item name,
as fix_johto_audit.py's hanging()), with nothing between it and the ground below, and that ground is
outdoors (grass, dirt, sand or a street not walled in, and not a house tile). The pieces are grouped
by touch (8 ways, on their floor). These go:
  - a group that touches no other tile on its floor: it floats on its own;
  - in the Kanto copies, a group one tile wide (or of up to 12 tiles) of Kanto's red roof pieces only, beside a roof that
    stands over its building: a roof edge standing out past the building, the red line beside or
    above it (a shed's roof over the grass, and its edge, stay);
  - the shed Celadon's corner house (in Eterna and Hearthome) took along from its Kanto neighbour,
    standing on the house's top-right corner;
  - in the Kanto copies, a lone wall piece (one with at most three tiles round it on its floor) over
    open ground: a stub of wall left off a building's corner;
  - then, in the Kanto copies, any upper-floor tile (a bit of floor) left alone on its floor over open
    ground once those are gone: it showed as a white square where the roof over it was;
  - a little cluster (up to 6 tiles on its floor, any items) with nothing indoors under it, down to the
    ground: a corner of a neighbour's roof with its wall post; the wall bits on the ground floor under
    it go too.
Other groups that touch a building are the building's own (its side walls and its roofs' top floors,
drawn a tile up-left per floor) and stay. Each kind was checked on renders, before and after.

Johto (fix_johto_audit.py did its own) and Kanto are left alone.
"""
import argparse
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import autoborder  # noqa: E402
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
import walkcheck  # noqa: E402
from fix_johto_audit import NATURAL, SEA, STREETS, STRUCT, item_names  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
DEV = os.path.join(ROOT, 'mapper', 'map')
REGIONS = {'hoenn': (48, 773, 2223, 2304), 'sinnoh': (100, 2250, 2299, 3741), 'unova': (0, 0, 1750, 959)}
LEAVE = [(1700, 20, 3047, 1270),   # Johto
         (3000, 0, 65535, 65535),  # Kanto
         (1020, 1157, 1030, 1167)]  # Fortree's treetop deck: its stairs and railings stand on its own floor
SMALL = 6
NUB = 12                            # a short run of red roof edge, bent round a corner
TILED_ROOF = set(range(925, 945))   # Kanto's red roof (a shed's roof, of another set, keeps its edge)
SHED = [(0, 0, 10328), (0, 1, 10330), (0, 2, 10326), (1, 1, 10329)]
SHED_UP = [(0, 0, 0), (0, 1, 0), (0, 2, 0), (1, 1, 0), (1, 2, 0), (1, 3, 0),
           (1, 3, -1), (2, 3, -1), (1, 4, -1), (2, 4, -1), (1, 5, -1)]
SHED_GROUND = {5773, 6885, 6857, 12068}   # its fittings, archway, wall and lamp
RAILINGS = set(range(1582, 1594))         # a flat roof's railing, which stays
GRASS = 4526                               # under its stone doorstep, as all round it
# Hoenn's towns came from an imported map, its roofs several floors up with their eaves over the
# street: only the floating groups go there, the little clusters are Kanto-copy leftovers (Sinnoh, Unova)
KANTO_COPIES = [(100, 2250, 2299, 3741), (0, 0, 1750, 999)]


def strays(tiles, house, names, brushes):
    fc = walkcheck.floor_changes()
    odd = walkcheck.WATER | set(fc) | {6210, 6211, 6212}

    def nm(i):
        return names.get(i, '')

    def piece(ids):
        return bool(ids) and not any(i in odd for i in ids) and \
            any(STRUCT.search(nm(i)) or 'roof' in nm(i) for i in ids)

    def roof(ids):
        return bool(ids) and all('roof' in nm(i) for i in ids)

    def tiled(ids):
        return bool(ids) and all(i in TILED_ROOF for i in ids)

    def below(x, y, z):
        for zz in range(z + 1, 8):
            if tiles.get((x, y, zz)):
                return zz

    def wall(x, y, z):
        return any(STRUCT.search(nm(i)) for i in (tiles.get((x, y, z)) or [])[1:])

    def outdoors(x, y, z):
        ids = tiles.get((x, y, z))
        br = brushes.by_item.get(ids[0]) if ids else None
        if br is None or br.name in SEA or (x, y, z) in house:
            return False
        return br.name in NATURAL or br.name in STREETS

    flag = set()
    for (x, y, z), ids in tiles.items():
        if z >= 7 or any(a <= x <= c and b <= y <= d for a, b, c, d in LEAVE) or not piece(ids):
            continue
        g = below(x, y, z)
        if g is None or (g == z + 1 and wall(x, y, g)):
            continue
        if outdoors(x, y, g):
            flag.add((x, y, z))
    def copied(k):
        return any(a <= k[0] <= c and b <= k[1] <= d for a, b, c, d in KANTO_COPIES)

    gone, seen = set(), set()
    for s in sorted(flag):
        if s in seen:
            continue
        run, todo, attached = [s], [s], False
        seen.add(s)
        while todo:
            x, y, z = todo.pop()
            for dx in (-1, 0, 1):
                for dy in (-1, 0, 1):
                    q = (x + dx, y + dy, z)
                    if q in flag:
                        if q not in seen:
                            seen.add(q)
                            run.append(q)
                            todo.append(q)
                    elif tiles.get(q):
                        attached = True
        xs, ys = [p[0] for p in run], [p[1] for p in run]
        thin = min(max(xs) - min(xs), max(ys) - min(ys)) == 0
        if not attached or ((thin or len(run) <= NUB) and copied(s) and all(
                tiled(tiles[p]) for p in run) and not any(
                q in flag and q not in run and roof(tiles.get(q) or [])
                for x, y, z in run for q in ((x + dx, y + dy, z) for dx in (-1, 0, 1) for dy in (-1, 0, 1)))):
            gone |= set(run)

    # little clusters on an upper floor with nothing indoors under them
    def left(k):
        return any(a <= k[0] <= c and b <= k[1] <= d for a, b, c, d in LEAVE)

    upper = {k for k, ids in tiles.items() if k[2] < 7 and ids and k not in gone and not left(k) and copied(k)}
    walls = {}
    seen = set()
    for s in sorted(upper):
        if s in seen:
            continue
        comp, todo = [s], [s]
        seen.add(s)
        while todo:
            x, y, z = todo.pop()
            for dx in (-1, 0, 1):
                for dy in (-1, 0, 1):
                    q = (x + dx, y + dy, z)
                    if q in upper and q not in seen:
                        seen.add(q)
                        comp.append(q)
                        todo.append(q)
        if len(comp) > SMALL or not any(piece(tiles[p]) for p in comp):
            continue
        ok, posts = True, []
        for x, y, z in comp:
            for zz in range(z + 1, 8):
                ids = tiles.get((x, y, zz))
                if not ids:
                    continue
                if (x, y, zz) in house or (zz == 7 and not outdoors(x, y, 7)):
                    ok = False
                elif zz == 7 and wall(x, y, 7):
                    posts.append((x, y, 7))
        if ok:
            gone |= set(comp)
            for p in posts:
                walls[p] = [tiles[p][0]] + [i for i in tiles[p][1:] if not STRUCT.search(nm(i))]
    # the shed Celadon's corner house took along from its Kanto neighbour: its roof stands on the house's
    # top-right corner, its archway and lamp on the grass beside (Eterna, Hearthome)
    for (x, y, z), ids in tiles.items():
        if ids == [SHED[0][2]] and copied((x, y, z)) and all(tiles.get((x + dx, y + dy, z)) == [i] for dx, dy, i in SHED) \
                and (x - 1, y + 1, z) in house:
            for dx, dy, dz in SHED_UP:
                if tiles.get((x + dx, y + dy, z + dz)):
                    gone.add((x + dx, y + dy, z + dz))
            for dy in range(3):
                k = (x, y + dy, z + 1)
                if k in tiles and any(i in SHED_GROUND for i in tiles[k]):
                    walls[k] = [GRASS] if dy == 0 else [i for i in tiles[k] if i not in SHED_GROUND]
    # wall stubs: a lone wall piece (not a roof's railing) off a building's corner, over open ground
    for k in sorted(upper - gone):
        x, y, z = k
        ids = tiles[k]
        if not all(STRUCT.search(nm(i)) for i in ids) or any(i in RAILINGS for i in ids):
            continue
        if sum(1 for dx in (-1, 0, 1) for dy in (-1, 0, 1) if (dx or dy) and tiles.get((x + dx, y + dy, z))
               and (x + dx, y + dy, z) not in gone) > 3:
            continue
        g = below(x, y, z)
        if g is not None and outdoors(x, y, g) and not (g == z + 1 and wall(x, y, g)):
            gone.add(k)
    for k in sorted(upper - gone):
        x, y, z = k
        g = below(x, y, z)
        if g is not None and outdoors(x, y, g) and (x, y, g) not in house and not any(
                tiles.get((x + dx, y + dy, z)) and (x + dx, y + dy, z) not in gone
                for dx in (-1, 0, 1) for dy in (-1, 0, 1) if dx or dy) and any(
                (x + dx, y + dy, z) in gone for dx in (-1, 0, 1) for dy in (-1, 0, 1)):
            gone.add(k)
    return gone, walls


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(DEV, 'dev.otbm'))
    ap.add_argument('--out')
    ap.add_argument('--dry', action='store_true', help='list what would go, write nothing')
    args = ap.parse_args()
    data = open(args.map, 'rb').read()
    read = johto_edit.read_boxes(data, REGIONS)
    base = {}
    for r in read.values():
        base.update(r)
    tiles = {k: johto_edit.ids_of(t) for k, t in base.items()}
    house = {k for k, t in base.items() if t.house_id}
    gone, posts = strays(tiles, house, item_names(), autoborder.Brushes())
    for name, (x0, y0, x1, y1) in REGIONS.items():
        print('%s: %d pieces' % (name, sum(1 for k in gone if x0 <= k[0] <= x1 and y0 <= k[1] <= y1)))
    if args.dry:
        for k in sorted(gone):
            print(k, tiles[k])
        for k in sorted(posts):
            print(k, tiles[k], '->', posts[k])
        return
    edit = johto_edit.Edit(base)
    for k in gone:
        edit.set(k, [])
    for k, ids in posts.items():
        edit.set(k, ids)
    new_tiles, remove = edit.tiles()
    out = args.out or args.map
    cut = pvmap.write_map(data, out, new_tiles, remove)
    print('%s: %d stray pieces out, %d wall posts under them; %d written, %d removed (%d replaced)' % (out, len(gone), len(posts), len(new_tiles), len(remove), cut))


if __name__ == '__main__':
    main()
