#!/usr/bin/env python3
"""Floors for the new regions' houses whose rooms were left on grass.

    scripts/mapper/fix_house_floors.py [--map mapper/map/dev.otbm] [--dry-run] [--preview DIR]

Some furnished houses copied into Sinnoh's and Unova's towns (the white framework ones with the red
carpet and the kitchen) only brought the floor under their furniture: the rest of each room was the
town's grass, with tufts and grass borders growing on it. Here every room is found from the
furniture in it (a flood fill out to its walls, windows and doors) and each tile of it on grass gets
the room's own floor (the floor most of its tiles already have, wooden flooring if none), with the
grass, its borders and anything growing on it taken off. Furniture stays, and so do the indoor
lawns some buildings have on purpose (a room less than GRASS_SHARE on grass). Kanto is left alone
(x 3200 and east).
"""
import argparse
import os
import re
import struct
import sys
from collections import Counter

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import autoborder  # noqa: E402
import johto_edit  # noqa: E402
import pvmap  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
KANTO_X = 3200
WOOD = 405
MAX_ROOM = 160
FURNITURE = ('carpet', 'couch', 'table', 'stove', 'freezer', 'television', 'bed', 'chair', 'cupboard',
             'drawer', 'wardrobe', 'bookcase', 'clock', 'dustbin', 'sofa', 'armchair', 'oven')
WALLS = ('wall', 'window', 'door', 'archway')
GROWING = ('grass', 'stones', 'mushroom', 'tuft', 'weed', 'moss')
# a room with less of its floor on grass than this has planters on purpose (the gyms' indoor lawns)
GRASS_SHARE = 0.3


def item_names():
    names = {}
    xml = open(os.path.join(ROOT, 'core', 'server', 'data', 'items', 'items.xml'), errors='ignore').read()
    for m in re.finditer(r'<item (?:id="(\d+)"|fromid="(\d+)" toid="(\d+)")[^>]*name="([^"]*)"', xml):
        ids = [int(m.group(1))] if m.group(1) else range(int(m.group(2)), int(m.group(3)) + 1)
        for i in ids:
            names[i] = m.group(4).lower()
    return names


def seeds(data, furniture):
    """Ground-floor-or-above tiles west of Kanto with furniture on them."""
    out = set()
    area = cur = None
    for ev, t, depth, a, b, _ in pvmap.walk(data):
        if ev != 'open':
            continue
        if t == pvmap.TILE_AREA:
            area = struct.unpack_from('<HHB', pvmap.unescape(data[a:b]), 0)
        elif t in (pvmap.TILE, pvmap.HOUSETILE):
            p = pvmap.unescape(data[a:b])
            cur = (area[0] + p[0], area[1] + p[1], area[2])
            if cur[0] >= KANTO_X or cur[2] > 7:
                cur = None
        elif t == pvmap.ITEM and depth == 4 and cur is not None:
            if struct.unpack_from('<H', pvmap.unescape(data[a:a + 4]), 0)[0] in furniture:
                out.add(cur)
    return out


def read_cells(data, cells):
    """{(x, y, z): RawTile} for the tiles in the given 16x16 cells, in one pass."""
    out = {}
    area = cur = None
    for ev, t, depth, a, b, _ in pvmap.walk(data):
        if ev == 'open':
            if t == pvmap.TILE_AREA:
                area = struct.unpack_from('<HHB', pvmap.unescape(data[a:b]), 0)
            elif t in (pvmap.TILE, pvmap.HOUSETILE):
                p = pvmap.unescape(data[a:b])
                x, y = area[0] + p[0], area[1] + p[1]
                cur = None
                if (x // 16, y // 16) in cells:
                    _, _, house, flags, item = pvmap.parse_tile_props(p, t == pvmap.HOUSETILE)
                    cur = pvmap.RawTile(house, flags, item, b)
                    out[(x, y, area[2])] = cur
        elif t in (pvmap.TILE, pvmap.HOUSETILE) and cur is not None:
            cur.children = data[cur.children:b - 1]
            cur = None
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    names = item_names()
    B = autoborder.Brushes()
    grass = {i for i, n in names.items() if 'grass' in n}
    furniture = {i for i, n in names.items() if any(w in n for w in FURNITURE)}
    walls = {i for i, n in names.items() if any(w in n for w in WALLS)}
    growing = {i for i, n in names.items() if any(w in n for w in GROWING)} | B.border_item_ids
    data = open(args.map, 'rb').read()
    found = seeds(data, furniture)
    print('%d tiles with furniture west of Kanto' % len(found))

    # the tiles round the seeds: every 16x16 cell with a seed and the cells next to it
    cells = {(x // 16 + dx, y // 16 + dy) for x, y, z in found for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
    base = read_cells(data, cells)
    edit = johto_edit.Edit(base)

    def walled(k):
        return any(i in walls for i in edit.get(k))

    done = set()
    rooms = tiles = 0
    for s in sorted(found):
        if s in done or s not in base:
            continue
        room, todo, ok = {s}, [s], True
        while todo and ok:
            x, y, z = todo.pop()
            for n in ((x + 1, y, z), (x - 1, y, z), (x, y + 1, z), (x, y - 1, z)):
                if n in room:
                    continue
                if n not in base:
                    ok = False      # open ground with nothing on it: not a room
                    break
                if walled(n):
                    continue
                room.add(n)
                todo.append(n)
                if len(room) > MAX_ROOM:
                    ok = False
                    break
        done |= room
        if not ok:
            continue
        floors = Counter(edit.get(k)[0] for k in room if edit.get(k) and edit.get(k)[0] not in grass)
        bad = [k for k in room if edit.get(k) and (edit.get(k)[0] in grass or
                                                    any(i in growing for i in edit.get(k)[1:]))]
        on_grass = sum(1 for k in room if edit.get(k) and edit.get(k)[0] in grass)
        if on_grass < GRASS_SHARE * len(room):
            continue
        floor = floors.most_common(1)[0][0] if floors else WOOD
        for k in bad:
            ids = edit.get(k)
            g = floor if ids[0] in grass else ids[0]
            edit.set(k, [g] + [i for i in ids[1:] if i not in growing])
        rooms += 1
        tiles += len(bad)
        print('  room at %d,%d,%d: %d tiles, floor %d' % (s[0], s[1], s[2], len(bad), floor))
    print('%d rooms, %d tiles floored' % (rooms, tiles))
    if not args.dry_run:
        new, remove = edit.tiles()
        pvmap.write_map(data, args.map, new, remove)


if __name__ == '__main__':
    main()
