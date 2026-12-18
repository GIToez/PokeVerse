#!/usr/bin/env python3
"""Takes up the Ranger Club booths that stand beside a Hoenn town's Pokemon Center, so that
build_ranger_shacks.py can put each one on the town's outskirts, as in Johto, Sinnoh and Unova.

    scripts/mapper/move_hoenn_ranger_booths.py [--map mapper/map/dev.otbm] [--dry-run]
    scripts/mapper/build_ranger_shacks.py --only <the towns it lists>

The Hoenn towns were laid out from Kanto's, and kept the booth (and its "Ranger Club" NPC) a few
steps from the Pokemon Center, crowding its door. Here, for every Hoenn "Ranger Club" within NEAR
tiles of its town's temple: the booth's floor goes back to the ground its walls stood on, its walls, counter
and roof come off, and its NPC comes out of map-spawn.xml. Kanto's booths aren't touched.
"""
import argparse
import collections
import os
import re
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import johto_edit  # noqa: E402
import pvmap  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
NPC = 'Ranger Club'
NEAR = 20
HOENN = (48, 773, 2224, 2304)
SKIP = {'Pacifidlog', 'Fortree'}   # a boardwalk and a treetop village: no grass on their outskirts for it
GRASS = 4526
ITEMS_XML = os.path.join(ROOT, 'core', 'server', 'data', 'items', 'items.xml')
PIECE = re.compile(r'wall|window|door|counter|railing|fence|pillar|column|roof|archway|fittings|nothing special|sign|lamp|bench')


def towns_of(data):
    out = {}
    for ev, t, depth, a, b, _ in pvmap.walk(data):
        if ev == 'open' and t == pvmap.TOWN:
            p = pvmap.unescape(data[a:b])
            n = struct.unpack_from('<H', p, 4)[0]
            out[p[6:6 + n].decode('latin-1')] = struct.unpack_from('<HHB', p, 6 + n)
    return out


def rangers(spawns):
    for m in re.finditer(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"[^>]*>(.*?)</spawn>', spawns, re.S):
        for n in re.finditer(r'<npc name="%s" x="(-?\d+)" y="(-?\d+)" z="(\d+)"' % NPC, m.group(4)):
            yield (int(m.group(1)) + int(n.group(1)), int(m.group(2)) + int(n.group(2)), int(n.group(3)))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--spawns', default=os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml'))
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    xml = open(ITEMS_XML, encoding='latin-1').read()
    names = {}
    for m in re.finditer(r'<item (?:id="(\d+)"|fromid="(\d+)" toid="(\d+)")[^>]*name="([^"]*)"', xml):
        for i in range(int(m.group(1) or m.group(2)), int(m.group(1) or m.group(3)) + 1):
            names[i] = m.group(4).lower()
    data = open(args.map, 'rb').read()
    spawns = open(args.spawns, encoding='latin-1').read()
    towns = towns_of(data)
    moving = {}
    for r in rangers(spawns):
        if not (HOENN[0] <= r[0] <= HOENN[2] and HOENN[1] <= r[1] <= HOENN[3]):
            continue
        town, t = min(towns.items(), key=lambda kv: max(abs(kv[1][0] - r[0]), abs(kv[1][1] - r[1])))
        if max(abs(t[0] - r[0]), abs(t[1] - r[1])) <= NEAR and town not in SKIP:
            moving[town] = r
    boxes = {n: (r[0] - 6, r[1] - 6, r[0] + 6, r[1] + 6) for n, r in moving.items()}
    read = johto_edit.read_boxes(data, boxes)
    edit = johto_edit.Edit({k: v for b in read.values() for k, v in b.items()})
    for town, (rx, ry, rz) in sorted(moving.items()):
        tiles = read[town]
        ids = {k: johto_edit.ids_of(v) for k, v in tiles.items()}
        floor_id = ids[(rx, ry, rz)][0]
        floor, todo = {(rx, ry)}, [(rx, ry)]
        while todo and len(floor) < 30:
            x, y = todo.pop()
            for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if q not in floor and (ids.get((q[0], q[1], rz)) or [None])[0] == floor_id:
                    floor.add(q)
                    todo.append(q)
        fx0, fx1 = min(p[0] for p in floor), max(p[0] for p in floor)
        fy0, fy1 = min(p[1] for p in floor), max(p[1] for p in floor)
        changed = 0
        # the floor: back to the ground its walls stand on
        round_ = collections.Counter(ids[(x, y, rz)][0] for x in range(fx0 - 1, fx1 + 2) for y in range(fy0 - 1, fy1 + 2)
                                     if max(x - fx1, fx0 - x, y - fy1, fy0 - y) == 1 and ids.get((x, y, rz)))
        ground = round_.most_common(1)[0][0] if round_ else GRASS
        for (x, y) in floor:
            edit.set((x, y, rz), [ground])
            changed += 1
        for x in range(fx0 - 1, fx1 + 2):          # the walls round it: their pieces come off
            for y in range(fy0 - 1, fy1 + 2):
                k = (x, y, rz)
                if (x, y) in floor or k not in ids:
                    continue
                keep = [i for n, i in enumerate(edit.get(k)) if n == 0 or not PIECE.search(names.get(i, ''))]
                if keep != edit.get(k):
                    edit.set(k, keep)
                    changed += 1
        for x in range(fx0 - 1, fx1 + 1):          # the roof, a floor up and drawn a tile west
            for y in range(fy0, fy1 + 1):
                k = (x, y, rz - 1)
                if ids.get(k):
                    edit.set(k, [])
                    changed += 1
        print('%-12s booth at %d,%d,%d (%dx%d floor): %d tiles' % (
            town, fx0, fy0, rz, fx1 - fx0 + 1, fy1 - fy0 + 1, changed))
    print('towns to rebuild:', ' '.join('"%s"' % t for t in sorted(moving)))
    if args.dry_run:
        return
    new, remove = edit.tiles()
    pvmap.write_map(data, args.map, new, remove)
    gone = set(moving.values())

    def drop(x, y, z, body):
        return any((x + int(n[0]), y + int(n[1]), int(n[2])) in gone
                   for n in re.findall(r'<npc name="%s" x="(-?\d+)" y="(-?\d+)" z="(\d+)"' % NPC, body))
    open(args.spawns, 'w', encoding='latin-1').write(johto_edit.edit_spawns(spawns, drop, []))
    print('wrote', args.map, 'and', args.spawns)


if __name__ == '__main__':
    main()
