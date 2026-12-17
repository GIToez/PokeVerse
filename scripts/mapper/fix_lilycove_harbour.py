#!/usr/bin/env python3
"""Closes the east side of Lilycove's harbour hall.

    scripts/mapper/fix_lilycove_harbour.py [--map mapper/map/dev.otbm] [--out <same>]

The hall (the big dark-red roof on Lilycove's south shore, a ship docked inside) came from the
imported Hoenn map with a gap in its east wall on its two lower floors, for the ship's stern: from the
town the hall looked unfinished, the ship's hull and rudder hanging out of its side under the roof's
edge. The ship never sails, so the wall is closed (white stone wall, as the rest of that side) and
the rudder, which stood outside it, goes. The wall's foot in the water (floor 7) runs on down that
side as it does along the south side, and the roof, which stopped a tile short of the walls on that
side, goes on two columns further so its edge meets them. Its south and east sides get windows,
every third tile on the two floors above the water, as Lilycove's other buildings have.
"""
import argparse
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import johto_edit  # noqa: E402
import pvmap  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
X = 1368                     # the hall's east wall
GAP = range(1357, 1366)      # where it was open, on floors 5 and 6
WALL = 1111                  # white stone wall (east side)
RUDDER = (4969, 4970)
FOOT = [919, 1111]           # the wall's foot in the water, as along the south side
TRIM = {(X, 1356, 6): (1590,),       # the railing's end, a white tick on the wall
        (X - 1, 1365, 6): (4932,)}   # the ship's stern rail, poking out at the wall's foot
SOUTH = 1367
WINDOW_FLOORS = (5, 6)
ROOF_Z, ROOF_Y = 3, range(1351, 1369)
ROOF = {1369: (9550, 9536, 9553), 1370: (9551, 9556, 9554)}   # (top edge, inside, bottom edge) per column


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--out')
    args = ap.parse_args()
    data = open(args.map, 'rb').read()
    base = johto_edit.read_boxes(data, {'hall': (1340, ROOF_Y[0], X + 2, ROOF_Y[-1])})['hall']
    edit = johto_edit.Edit(base)
    for y in GAP:
        for z in (5, 6):
            ids = johto_edit.ids_of(base.get((X, y, z)))
            if WALL not in ids:
                edit.set((X, y, z), [i for i in ids if i not in RUDDER] + [WALL] if ids else [WALL])
        edit.set((X, y, 7), FOOT)
    edit.set((X, GAP[-1] + 1, 7), FOOT)
    edit.set((X, GAP[0] - 1, 7), FOOT)                 # where the old foot's corner stood
    for k, drop in TRIM.items():                       # bits that showed through the wall
        edit.set(k, [i for i in johto_edit.ids_of(base.get(k)) if i not in drop])
    for z in (5, 6):                                   # the wall's last tile, a plain wall like the rest
        edit.set((X, GAP[-1] + 1, z), [WALL])
    for x, (top, inside, bottom) in ROOF.items():
        for y in ROOF_Y:
            edit.set((x, y, ROOF_Z), [top if y == ROOF_Y[0] else bottom if y == ROOF_Y[-1] else inside])
    # windows along its south and east sides (it had none: a plain grey box from the town)
    for z in WINDOW_FLOORS:
        for x in range(1344, X, 3):
            k = (x, SOUTH, z)
            ids = edit.get(k) if hasattr(edit, 'get') else johto_edit.ids_of(base.get(k))
            if 1112 in ids:
                edit.set(k, [5303 if i == 1112 else i for i in ids])
        for y in range(1353, SOUTH - 1, 3):
            k = (X, y, z)
            ids = edit.get(k) if hasattr(edit, 'get') else johto_edit.ids_of(base.get(k))
            if 1111 in ids:
                edit.set(k, [5304 if i == 1111 else i for i in ids])
    new_tiles, remove = edit.tiles()
    out = args.out or args.map
    pvmap.write_map(data, out, new_tiles, remove)
    print('%s: %d tiles of the harbour hall\'s east side' % (out, len(new_tiles)))


if __name__ == '__main__':
    main()
