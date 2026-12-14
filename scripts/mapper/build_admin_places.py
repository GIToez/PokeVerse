#!/usr/bin/env python3
"""Writes the Admin window's teleport list (game_admin/admin_places.lua): every city, route and
landmark of the world map's names (game_minimap's map_labels.lua) and every harbour, with a spot to
land on.

    scripts/mapper/build_admin_places.py [--map mapper/map/dev.otbm]

A city's spot is its town's temple (the map's town list) when one is named like it, a harbour's is
where its captain's passengers arrive; a route's or a landmark's is the open ground nearest its name
on the map (a tile with items, none blocking, no house), so /goto lands on it. Run it again after
build_map_labels.py or a map change.
"""
import argparse
import glob
import os
import re
import struct
import sys
from collections import deque

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import pvmap  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
MODULES = os.path.join(ROOT, 'core', 'client-redemption', 'pokeverse-modern', 'modules')
LABELS = os.path.join(MODULES, 'game_minimap', 'map_labels.lua')
OUT = os.path.join(MODULES, 'game_admin', 'admin_places.lua')
NPC = os.path.join(ROOT, 'core', 'server', 'data', 'npc')
WATER = set(range(4608, 4626)) | {4664, 4665, 4666} | set(range(4820, 4826))
REACH = 80      # how far from a name its spot may be


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    args = ap.parse_args()
    src = open(LABELS, encoding='utf-8').read()
    regions = re.findall(r'\{ id = "(\w+)", name = "([^"]+)"', src)
    labels = [(k, r, n.replace('\\"', '"'), int(x), int(y), int(z)) for k, r, n, x, y, z in re.findall(
        r'\{ kind = "(\w+)", region = "(\w+)", name = "((?:[^"\\]|\\.)*)", position = \{ x = (\d+), y = (\d+), z = (\d+) \}', src)]
    want = {(x, y) for _, _, _, x, y, z in labels if z == 7}

    otb = pvmap.Otb(os.path.join(ROOT, 'core', 'server', 'data', 'items', 'items.otb'))
    data = open(args.map, 'rb').read()
    towns = {}
    ok = np.zeros((3800, 5900), bool)
    area, cur = None, None
    for ev, t, depth, a, b, _ in pvmap.walk(data):
        if ev != 'open':
            if t in (pvmap.TILE, pvmap.HOUSETILE) and cur is not None:
                (x, y), ids, house = cur
                if ids and not house and ids[0] not in WATER and not any(otb.blocks(i) for i in ids):
                    ok[y, x] = True
                cur = None
            continue
        if t == pvmap.TOWN:
            p = pvmap.unescape(data[a:b])
            n = struct.unpack_from('<H', p, 4)[0]
            name = p[6:6 + n].decode('latin-1')
            x, y, z = struct.unpack_from('<HHB', p, 6 + n)
            towns[name.lower()] = (x, y, z)
        elif t == pvmap.TILE_AREA:
            area = struct.unpack_from('<HHB', pvmap.unescape(data[a:b]), 0)
        elif t in (pvmap.TILE, pvmap.HOUSETILE):
            p = pvmap.unescape(data[a:b])
            x, y, z = area[0] + p[0], area[1] + p[1], area[2]
            if z == 7 and y < ok.shape[0] and x < ok.shape[1]:
                _, _, house, _, item = pvmap.parse_tile_props(p, t == pvmap.HOUSETILE)
                cur = ((x, y), [item] if item is not None else [], house)
        elif t == pvmap.ITEM and cur is not None and depth == 4:
            cur[1].append(struct.unpack_from('<H', pvmap.unescape(data[a:a + 4]), 0)[0])

    def nearest(x, y):
        seen, q = {(x, y)}, deque([(x, y)])
        while q:
            cx, cy = q.popleft()
            if ok[cy, cx]:
                return cx, cy
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                n = (cx + dx, cy + dy)
                if n not in seen and abs(n[0] - x) <= REACH and abs(n[1] - y) <= REACH and 0 <= n[0] < ok.shape[1] and 0 <= n[1] < ok.shape[0]:
                    seen.add(n)
                    q.append(n)
        return None

    places, missed = [], []
    for kind, region, name, x, y, z in labels:
        temple = towns.get(name.lower()) or towns.get((name + ' city').lower()) or towns.get((name + ' town').lower())
        if kind == 'city' and temple:
            spot = temple
        elif z == 7:
            p = nearest(x, y)
            spot = p + (7,) if p else None
        else:
            spot = (x, y, z)
        if spot is None:
            missed.append(name)
            continue
        places.append((region, kind, name, spot))
    # the harbours: where each captain's passengers arrive
    seen = set()
    for path in sorted(glob.glob(os.path.join(NPC, 'Captain*.xml'))):
        m = re.search(r'key="travel_destinations" value="([^"]*)"', open(path, encoding='latin-1').read())
        for d in (m.group(1).split(';') if m else []):
            f = d.split(',')
            if len(f) >= 4 and f[0] not in seen and f[0] != 'new island':
                seen.add(f[0])
                x, y, z = map(int, f[1:4])
                # the port's region: its nearest name's
                best = min(labels, key=lambda l: (l[3] - x) ** 2 + (l[4] - y) ** 2)
                places.append((best[1], 'port', f[0].title() + ' harbour', (x, y, z)))

    order = {r: i for i, (r, _) in enumerate(regions)}
    kinds = {'city': 0, 'port': 1, 'route': 2, 'landmark': 3}
    places.sort(key=lambda p: (order.get(p[0], 99), kinds.get(p[1], 9),
                               [int(w) if w.isdigit() else w for w in re.split(r'(\d+)', p[2])]))
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        f.write('-- Generated by scripts/mapper/build_admin_places.py; edit that, not this.\n')
        f.write('-- The Admin window\'s teleports: { region, kind (city, port, route, landmark), name, x, y, z }.\n\n')
        f.write('ADMIN_PLACES = {\n')
        for region, kind, name, (x, y, z) in places:
            f.write('    { "%s", "%s", "%s", %d, %d, %d },\n' % (region, kind, name.replace('"', '\\"'), x, y, z))
        f.write('}\n')
    print('%s: %d places%s' % (OUT, len(places), (', no spot for ' + ', '.join(missed)) if missed else ''))


if __name__ == '__main__':
    main()
