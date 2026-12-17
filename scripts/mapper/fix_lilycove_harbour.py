#!/usr/bin/env python3
"""Closes the east side of Lilycove's harbour hall.

    scripts/mapper/fix_lilycove_harbour.py [--map mapper/map/dev.otbm] [--out <same>]

The hall (the big dark-red roof on Lilycove's south shore, a ship docked inside) came from the
imported Hoenn map with a gap in its east wall on its two lower floors, for the ship's stern: from the
town the hall looked unfinished, the ship's hull and rudder hanging out of its side under the roof's
edge. The ship never sails, so the wall is closed (white stone wall, as the rest of that side) and
the rudder, which stood outside it, goes.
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


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--out')
    args = ap.parse_args()
    data = open(args.map, 'rb').read()
    base = johto_edit.read_boxes(data, {'hall': (X, GAP[0], X, GAP[-1])})['hall']
    edit = johto_edit.Edit(base)
    for y in GAP:
        for z in (5, 6):
            ids = johto_edit.ids_of(base.get((X, y, z)))
            if WALL not in ids:
                edit.set((X, y, z), [i for i in ids if i not in RUDDER] + [WALL] if ids else [WALL])
        ids = johto_edit.ids_of(base.get((X, y, 7)))
        if any(i in RUDDER for i in ids):
            edit.set((X, y, 7), [i for i in ids if i not in RUDDER])
    new_tiles, remove = edit.tiles()
    out = args.out or args.map
    pvmap.write_map(data, out, new_tiles, remove)
    print('%s: %d tiles of the harbour hall\'s east side' % (out, len(new_tiles)))


if __name__ == '__main__':
    main()
