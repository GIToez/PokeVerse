#!/usr/bin/env python3
"""Takes out the building pieces still floating over Hoenn's, Sinnoh's and Unova's towns after
fix_building_strays.py: whole groups on an upper floor with nothing indoors under any of their tiles.

    scripts/mapper/fix_floating_pieces.py [--map mapper/map/dev.otbm] [--dry]

A group is the tiles of one upper floor touching (8 ways); it floats when no tile of it has a house
tile, an indoor floor or a wall anywhere under it down to the ground. These go:
  - a dept store's outside staircase (Celadon's) left beside a building over the grass (Castelia,
    Hearthome ...);
  - a shed's red roof left over the grass or on a house's corner, and a stall's (three tiles), with
    the stall's walls, archway, fittings and lamp on the ground under it: the "floating roofs";
  - small bits of roof, roof edge or ramp (up to ROOF_MAX tiles, every item a roof piece).
Roof terraces (railings round a stone floor) stay: they are a flat roof's, even where its house below
was moved. Johto and Kanto, and Fortree's treetop decks, are left alone.
"""
import argparse
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import autoborder  # noqa: E402
import fix_building_strays as F  # noqa: E402
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
from fix_johto_audit import STRUCT, item_names  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
STAIRS = {21097, 21098, 21200, 21209, 406, 407}        # the staircase and its landing's floor
STAIRS_TOP = {21339, 21340, 777}                    # its top flight and landing (sandstone), a floor up
SHED_ROOF = set(range(9092, 9100))
SHED_GROUND = {9063, 6858, 5771, 6884, 12070, 6857, 6885, 5773, 12068}
ROOF_BITS = SHED_ROOF | {10263} | set(range(1394, 1406))   # roof edges, the ramp bits
ROOF_MAX = 12
LEAVE = F.LEAVE + [(950, 1145, 1040, 1175)]   # Fortree's treetop decks


def groups(tiles, house, names, brushes):
    def outdoors(x, y, z):
        ids = tiles.get((x, y, z))
        b = brushes.by_item.get(ids[0]) if ids else None
        if b is None or b.name in F.SEA or (x, y, z) in house:
            return False
        return b.name in F.NATURAL or b.name in F.STREETS

    def left(k):
        return any(a <= k[0] <= c and b <= k[1] <= d for a, b, c, d in LEAVE)
    upper = {k for k, ids in tiles.items() if k[2] < 7 and ids and not left(k)}
    seen, out = set(), []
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
        if len(comp) > 400:
            continue
        indoor = any(k in house or not outdoors(*k) or any(STRUCT.search(names.get(i, '')) for i in tiles[k][1:])
                     for x, y, z in comp for k in ((x, y, zz) for zz in range(z + 1, 8)) if k in tiles)
        if not indoor:
            out.append(comp)
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--dry', action='store_true')
    args = ap.parse_args()
    data = open(args.map, 'rb').read()
    read = johto_edit.read_boxes(data, F.REGIONS)
    base = {}
    for r in read.values():
        base.update(r)
    tiles = {k: johto_edit.ids_of(t) for k, t in base.items()}
    house = {k for k, t in base.items() if t.house_id}
    names = item_names()
    gone, ground = set(), {}
    for comp in groups(tiles, house, names, autoborder.Brushes()):
        ids = {i for k in comp for i in tiles[k]}
        xs, ys, z = [k[0] for k in comp], [k[1] for k in comp], comp[0][2]
        if ids & {21097, 21098, 21200, 21209} and ids <= STAIRS:
            kind = 'staircase'
        elif ids & SHED_ROOF and all(i in SHED_ROOF or 'roof' in names.get(i, '') or STRUCT.search(names.get(i, ''))
                                     for i in ids):
            kind = 'shed roof'
        elif len(comp) <= ROOF_MAX and all(i in ROOF_BITS or 'roof' in names.get(i, '') or 'ramp' in names.get(i, '')
                                           for i in ids):
            kind = 'roof bit'
        else:
            continue
        gone |= set(comp)
        if kind == 'staircase':
            # its top flight, a floor or two further up
            for k, v in tiles.items():
                if k[2] < z and min(xs) - 2 <= k[0] <= max(xs) + 2 and min(ys) - 2 <= k[1] <= max(ys) + 2 \
                        and set(v) & STAIRS_TOP:
                    gone.add(k)
        print('%-10s %d,%d,%d (%d tiles)' % (kind, min(xs), min(ys), z, len(comp)))
        if kind == 'shed roof' and len(comp) == 3 and ids <= SHED_ROOF:
            # a stall: its walls, archway, fittings and lamp on the ground under the roof
            for x in range(min(xs) - 1, max(xs) + 2):
                for y in range(min(ys) - 1, max(ys) + 2):
                    k = (x, y, 7)
                    if k in tiles and k not in house and any(i in SHED_GROUND for i in tiles[k][1:]):
                        ground[k] = [tiles[k][0]] + [i for i in tiles[k][1:] if i not in SHED_GROUND]
                        print('   ground %s: %s -> %s' % (k, tiles[k], ground[k]))
    print('%d tiles go, %d ground tiles cleared' % (len(gone), len(ground)))
    if args.dry:
        return
    edit = johto_edit.Edit(base)
    for k, ids in ground.items():
        edit.set(k, ids)
    new, _ = edit.tiles()
    pvmap.write_map(data, args.map, new, gone)
    print('wrote', args.map)


if __name__ == '__main__':
    main()
