#!/usr/bin/env python3
"""Writes the map marks (the guides' pins on the minimap and the world map, the Pokepedia map's
places) of Johto's, Hoenn's, Sinnoh's and Unova's towns, and puts birds in every taxi stand's stalls.

    scripts/mapper/build_town_marks.py [--map mapper/map/dev.otbm]

Each town with a Pokémon Center gets its Center (the town's temple), its Poké Mart (the Mart NPC
nearest), its fly taxi and its ships (where the taxi and the captains stand): written between the
"generated town marks" lines of the client's game_minimap/pokeverse.lua and the server's
026-guide.lua, which hold Kanto's and the Orange Islands' marks by hand.

The stalls: Vermilion's stand keeps four flying Pokémon in its stalls; every stand copied from it
(Johto's, and build_region_taxis.py's) gets its region's four, added to mapper/map/map-spawn.xml.
"""
import argparse
import glob
import os
import re
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import johto_edit  # noqa: E402
import pvmap  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
SPAWNS = os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml')
CLIENT = os.path.join(ROOT, 'core', 'client-redemption', 'pokeverse-modern', 'modules', 'game_minimap', 'pokeverse.lua')
SERVER = os.path.join(ROOT, 'core', 'server', 'data', 'lib', 'ps', 'systems', '026-guide.lua')
TRAVELS = os.path.join(ROOT, 'core', 'server', 'data', 'npc', 'scripts', 'travels.lua')
NPC = os.path.join(ROOT, 'core', 'server', 'data', 'npc')
MONSTERS = os.path.join(ROOT, 'core', 'server', 'data', 'monster')
REGIONS = [('Johto', 1700, 20, 3048, 1270), ('Unova', 0, 0, 1750, 960), ('Sinnoh', 100, 2250, 2300, 3742),
           ('Hoenn', 48, 773, 2224, 2304)]
BEGIN = '-- generated town marks (scripts/mapper/build_town_marks.py): begin'
END = '-- generated town marks: end'
SHIP_NEAR = 200    # and its ships
NEAR = 110         # how far from a town's temple its Mart, taxi and ships may be

# the stalls: where Vermilion's birds stand in its stand (from its top-left corner), and each region's
STALLS = [(2, 1), (5, 1), (8, 1), (10, 1)]
STAND_NPC = (5, 7)                     # the taxi, from the stand's top-left corner
BIRDS = {
    'Johto': ['Noctowl', 'Xatu', 'Crobat', 'Skarmory'],
    'Hoenn': ['Swellow', 'Altaria', 'Pelipper', 'Tropius'],
    'Sinnoh': ['Staraptor', 'Honchkrow', 'Drifblim', 'Togekiss'],
    'Unova': ['Unfezant', 'Braviary', 'Mandibuzz', 'Swanna'],
}
BIRD_XML = '''<?xml version="1.0"?>
<npc name="%s" nickname="%s" floorchange="0" walkinterval="1000">
	<health now="1500" max="1500"/>
	<look type="%d" head="0" body="0" legs="0" feet="0"/>
</npc>
'''


def region_of(x, y):
    for name, x0, y0, x1, y1 in REGIONS:
        if x0 <= x <= x1 and y0 <= y <= y1:
            return name
    return None


def look_type(name):
    index = open(os.path.join(MONSTERS, 'monsters.xml'), encoding='latin-1').read()
    f = re.search(r'name="%s" file="([^"]+)"' % name, index).group(1)
    return int(re.search(r'<look type="(\d+)"', open(os.path.join(MONSTERS, f), encoding='latin-1').read()).group(1))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    args = ap.parse_args()
    data = open(args.map, 'rb').read()
    towns = {}
    for ev, t, depth, a, b, _ in pvmap.walk(data):
        if ev == 'open' and t == pvmap.TOWN:
            p = pvmap.unescape(data[a:b])
            n = struct.unpack_from('<H', p, 4)[0]
            x, y, z = struct.unpack_from('<HHB', p, 6 + n)
            if region_of(x, y) and z:
                towns[p[6:6 + n].decode('latin-1')] = (x, y, z)
    spawns = open(SPAWNS, encoding='latin-1').read()
    npcs = []
    for m in johto_edit.SPAWN_BLOCK.finditer(spawns):
        cx, cy = int(m.group(1)), int(m.group(2))
        for e in re.finditer(r'<npc name="([^"]+)" x="(-?\d+)" y="(-?\d+)" z="(\d+)"', m.group(4)):
            npcs.append((e.group(1), cx + int(e.group(2)), cy + int(e.group(3)), int(e.group(4))))
    taxis = set(re.findall(r'^    \["([^"]+)"\] = \{ -- taxi ', open(TRAVELS, encoding='latin-1').read(), re.M))
    captains = {os.path.basename(p)[:-4] for p in glob.glob(os.path.join(NPC, 'Captain *.xml'))}

    def nearest_town(x, y, near=NEAR):
        best = min(towns, key=lambda t: (towns[t][0] - x) ** 2 + (towns[t][1] - y) ** 2)
        tx, ty, _ = towns[best]
        return best if (tx - x) ** 2 + (ty - y) ** 2 <= near ** 2 else None

    marks = {t: [((x, y, z), 'MAPMARK_TEMPLE', 'Pokemon Center')] for t, (x, y, z) in towns.items()}
    mart = {}
    for name, x, y, z in npcs:
        if not region_of(x, y):
            continue
        # a harbour can stand well out of its town (Slateport's beach dock, Lilycove's)
        town = nearest_town(x, y, SHIP_NEAR if name in captains else NEAR)
        if town is None:
            continue
        if name == 'Mart':
            tx, ty, _ = towns[town]
            d = (tx - x) ** 2 + (ty - y) ** 2
            if town not in mart or d < mart[town][0]:
                mart[town] = (d, (x, y, z))
        elif name in taxis:
            marks[town].append(((x, y, z), 'MAPMARK_STAR', 'Travel Fly'))
        elif name in captains:
            marks[town].append(((x, y, z), 'MAPMARK_FLAG', 'Travel Ship'))
    for town, (_, pos) in mart.items():
        marks[town].insert(1, (pos, 'MAPMARK_DOLLAR', 'Poke Mart'))

    lines = [BEGIN, '-- the Pokemon Center, Poke Mart, fly taxi and ships of the towns of Johto, Hoenn, Sinnoh and Unova']
    for region, *_ in REGIONS:
        for town in sorted(t for t in marks if region_of(*towns[t][:2]) == region):
            lines.append('GUIDES["%s"] = { -- %s' % (town, region))
            for (x, y, z), kind, text in marks[town]:
                lines.append('    {position = {x = %d, y = %d, z = %d}, type = %s, description = "%s"},' % (x, y, z, kind, text))
            lines.append('}')
    lines.append(END)
    block = '\n'.join(lines) + '\n'
    for path, anchor in ((CLIENT, '\n-- the guide marks\' icons'), (SERVER, '\n--[[ These island haven\'t ship')):
        src = open(path, encoding='utf-8', newline='').read()
        crlf = '\r\n' in src
        src = src.replace('\r\n', '\n')
        if BEGIN in src:
            src = src[:src.index(BEGIN)] + block + src[src.index(END) + len(END) + 1:]
        else:
            i = src.index(anchor)
            src = src[:i] + '\n' + block + src[i:]
        open(path, 'w', encoding='utf-8', newline='').write(src.replace('\n', '\r\n') if crlf else src)
    print('marks for %d towns (%d taxis, %d ships)' % (
        len(marks), sum(k == 'MAPMARK_STAR' for v in marks.values() for _, k, _ in v),
        sum(k == 'MAPMARK_FLAG' for v in marks.values() for _, k, _ in v)))

    # the stalls: a stand is where a taxi stands; its corner is the taxi's spot less STAND_NPC
    have = {(x, y, z) for _, x, y, z in npcs}
    add = []
    for name, x, y, z in npcs:
        region = region_of(x, y)
        if name not in taxis or region is None:
            continue
        ox, oy = x - STAND_NPC[0], y - STAND_NPC[1]
        for (dx, dy), bird in zip(STALLS, BIRDS[region]):
            pos = (ox + dx, oy + dy, z)
            if pos not in have:
                add.append((pos, [('npc', 'NPC ' + bird, 0, 0)]))
    for bird in {b for v in BIRDS.values() for b in v}:
        path = os.path.join(NPC, 'NPC %s.xml' % bird)
        if not os.path.exists(path):
            open(path, 'w', encoding='utf-8', newline='').write(BIRD_XML % (bird, bird, look_type(bird)))
    if add:
        open(SPAWNS, 'w', encoding='latin-1', newline='').write(johto_edit.edit_spawns(spawns, lambda *a: False, add))
    print('%d birds put in the stalls' % len(add))


if __name__ == '__main__':
    main()
