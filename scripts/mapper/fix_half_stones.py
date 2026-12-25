#!/usr/bin/env python3
"""Replaces lone pieces of multi-tile stones (half or quarter stones) with a whole small stone.

RME's snowy rocks (and dead trees) come as 2-tile or 4-tile composites drawn one piece per tile.
A piece without the rest of its composite next to it shows as a stone cut in half. This finds
each piece whose composite isn't complete around it and swaps it for one of the brush's own
single-tile items (a small snowy stone), or removes it when the brush has none.

    scripts/mapper/fix_half_stones.py [--map mapper/map/dev.otbm] --region unova sinnoh hoenn
        [--box x0 y0 x1 y1] [--dry-run]
"""
import argparse
import collections
import os
import sys
import xml.etree.ElementTree as ET

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
import restyle_terrain as RS  # noqa: E402

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
DOODADS = os.path.join(ROOT, 'mapper', 'RME', 'data', '854', 'doodads.xml')
BRUSHES = ('snowy rocks', 'dead trees')


def composites():
    """{piece item: [(cells {offset: item}, own offset)]} and {piece item: single items of its brush}."""
    pieces, singles = collections.defaultdict(list), {}
    for brush in ET.parse(DOODADS).getroot().iter('brush'):
        if brush.get('name') not in BRUSHES:
            continue
        own = [int(i.get('id')) for i in brush.findall('item')]
        for comp in brush.iter('composite'):
            cells = {}
            for t in comp.iter('tile'):
                ids = [int(i.get('id')) for i in t.iter('item')]
                if len(ids) == 1:
                    cells[(int(t.get('x')), int(t.get('y')))] = ids[0]
            if len(cells) < 2:
                continue
            for off, item in cells.items():
                pieces[item].append((cells, off))
                singles[item] = own
    return pieces, singles


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--region', choices=sorted(RS.REGIONS), nargs='*', default=[])
    ap.add_argument('--box', type=int, nargs=4)
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    pieces, singles = composites()
    data = open(args.map, 'rb').read()
    index = pvmap.area_index(data)
    boxes = [tuple(args.box)] if args.box else [RS.REGIONS[r] for r in args.region]
    changes = {}
    for x0, y0, x1, y1 in boxes:
        tiles = pvmap.read_areas(data, index, x0 - 2, y0 - 2, x1 + 2, y1 + 2, range(0, 16))
        for (x, y, z), ids in tiles.items():
            if not (x0 <= x <= x1 and y0 <= y <= y1):
                continue
            if any(a <= x <= c and b <= y <= d for a, b, c, d in RS.NEVER):
                continue
            new = list(ids)
            for item in ids[1:]:
                if item not in pieces:
                    continue
                whole = any(all(want in tiles.get((x - ox + cx, y - oy + cy, z), ())
                                for (cx, cy), want in cells.items())
                            for cells, (ox, oy) in pieces[item])
                if whole:
                    continue
                own = singles[item]
                pos = new.index(item)
                if own:
                    new[pos] = own[(x * 7 + y * 13) % len(own)]
                else:
                    del new[pos]
            if new != ids:
                changes[(x, y, z)] = new
        print('%s: %d tiles change so far' % ((x0, y0, x1, y1), len(changes)), flush=True)
    if args.dry_run or not changes:
        return changes
    base = pvmap.read_areas_raw(data, index, set(changes))
    edit = johto_edit.Edit(base)
    for k, ids in changes.items():
        edit.set(k, ids)
    new_tiles, remove = edit.tiles()
    pvmap.write_map(data, args.map, new_tiles, remove)
    print('wrote %d tiles to %s' % (len(changes), args.map))
    return changes


if __name__ == '__main__':
    main()
