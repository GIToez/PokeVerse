#!/usr/bin/env python3
"""Tidies Lilycove's harbour hall, where the ferry docks (the big dark-red roof on Lilycove's south
shore, a ship moored inside).

    scripts/mapper/fix_lilycove_harbour.py [--map mapper/map/dev.otbm] [--out <same>]

The hall came from the imported Hoenn map. Its east side is the ships' bay door, open on the two
floors over the water; but the roof stopped a tile short of the walls on that side, so the hall's
inside showed in a white and wooden strip between them, and its walls had no windows: from the town
it looked like an unfinished grey box. So:
  - the roof goes on two columns east, its edge meeting the walls;
  - the bay door stays open, the water and the moored ship's rudder in it, the wall's two ends
    finished with their end pieces, and the railing's end and the ship's stern rail that poked
    through the wall at its corners go;
  - the south and east walls get windows, every third tile on the two floors above the water, as
    Lilycove's other buildings have.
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
SOUTH = 1367                 # its south wall
GAP = range(1357, 1366)      # the bay door, on floors 5 and 6 (and the water under it)
RUDDER = (4969, 4970)        # the moored ship's rudder blade (floor 6) and its foot in the water
RUDDER_Y = (1360, 1362)
WATER = 4822
TRIM = {(X, 1356, 6): (1590,),       # the railing's end, a white tick on the wall
        (X - 1, 1365, 6): (4932,)}   # the ship's stern rail, poking out at the wall's foot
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
            edit.set((X, y, z), [RUDDER[0]] if z == 6 and y in RUDDER_Y else [])
        edit.set((X, y, 7), [WATER] + ([RUDDER[1]] if y in RUDDER_Y else []))
    edit.set((X, GAP[0] - 1, 7), [919, 1115])
    edit.set((X, GAP[-1] + 1, 7), [WATER, 1112])
    for z in (5, 6):
        edit.set((X, GAP[-1] + 1, z), [1113])
    for k, drop in TRIM.items():
        edit.set(k, [i for i in johto_edit.ids_of(base.get(k)) if i not in drop])
    for x, (top, inside, bottom) in ROOF.items():
        for y in ROOF_Y:
            edit.set((x, y, ROOF_Z), [top if y == ROOF_Y[0] else bottom if y == ROOF_Y[-1] else inside])
    for z in WINDOW_FLOORS:
        for x in range(1344, X, 3):
            ids = edit.get((x, SOUTH, z))
            if 1112 in ids:
                edit.set((x, SOUTH, z), [5303 if i == 1112 else i for i in ids])
        for y in range(1353, GAP[0] - 1, 3):
            ids = edit.get((X, y, z))
            if 1111 in ids:
                edit.set((X, y, z), [5304 if i == 1111 else i for i in ids])
    new_tiles, remove = edit.tiles()
    out = args.out or args.map
    pvmap.write_map(data, out, new_tiles, remove)
    print('%s: %d tiles of the harbour hall written, %d emptied' % (out, len(new_tiles), len(remove)))


if __name__ == '__main__':
    main()
