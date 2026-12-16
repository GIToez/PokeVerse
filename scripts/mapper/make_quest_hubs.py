#!/usr/bin/env python3
"""Writes core/server/data/lib/ps/config/questHubs.lua and puts the regional professors, their
assistants, seal teachers and Mart clerks on the map (map-spawn.xml): Oak's missions in every
starting town (config/questAliases.lua). Run after build_labs.py.

    scripts/mapper/make_quest_hubs.py [--map mapper/map/dev.otbm] [--spawns mapper/map/map-spawn.xml]

- The professor stands where Oak stands in his lab, the seal teacher where Doroty stands.
- The assistant stands outside, a couple of tiles from the lab's door, off its path.
- The Mart clerk stands on the floor of the nearest Mart (its shopkeeper "Mart" two tiles left and
  down), so the professor's order is picked up there.
- Map marks: the Mart; the assistant; the five nest trees nearest the lab; the nearest water.
- Each is checked: a trainer walks to it from the town's Pokemon Center.
"""
import argparse
import json
import math
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
from walkcheck import Walker  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
DATA = os.path.join(ROOT, 'core', 'server', 'data')
WATER = set(range(4608, 4626)) | {4664, 4665, 4666} | set(range(4820, 4826))
NEST_TREE = 12295
HUBS = {   # region: (lab town, Mart town, professor, clerk, assistant, seal teacher, what an Old Rod hooks first, a nest tree's first drop)
    'johto': ('New Bark', 'Cherrygrove', 'Professor Elm', 'Clerk Hollis', 'Assistant Corwin', 'Mabel', 'Magikarp', 'Caterpie'),
    'hoenn': ('Littleroot', 'Oldale', 'Professor Birch', 'Clerk Dara', 'Assistant Tobin', 'Lucette', 'Lotad', 'Wurmple'),
    'sinnoh': ('Sandgem', 'Sandgem', 'Professor Rowan', 'Clerk Ostin', 'Assistant Pell', 'Nadine', 'Mantyke', 'Starly'),
    'unova': ('Nuvema', 'Accumula', 'Professor Juniper', 'Clerk Wilda', 'Assistant Fenn', 'Coralie', 'Tympole', 'Sewaddle'),
}


def lua_pos(p):
    return '{ x = %d, y = %d, z = %d }' % p


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--spawns', default=os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml'))
    args = ap.parse_args()
    otb = pvmap.Otb(os.path.join(DATA, 'items', 'items.otb'))
    data = open(args.map, 'rb').read()
    labs = json.load(open(os.path.join(ROOT, 'build', 'labs.json')))
    spawns = open(args.spawns, encoding='latin-1').read()
    marts = {}
    for m in re.finditer(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"[^>]*>(.*?)</spawn>', spawns, re.S):
        cx, cy = int(m.group(1)), int(m.group(2))
        for n in re.finditer(r'<npc name="Mart" x="(-?\d+)" y="(-?\d+)" z="(\d+)"', m.group(4)):
            marts.setdefault('all', []).append((cx + int(n.group(1)), cy + int(n.group(2)), int(n.group(3))))
    import struct
    towns = {}
    for ev, kind, depth, a, b, *_ in pvmap.walk(data):
        if ev == 'open' and kind == pvmap.TOWN:
            p = pvmap.unescape(data[a:b])
            n = struct.unpack_from('<H', p, 4)[0]
            towns[p[6:6 + n].decode('latin-1')] = struct.unpack_from('<HHB', p, 6 + n)
    out = ['-- Written by scripts/mapper/make_quest_hubs.py from the map (the labs build_labs.py copied, the',
           '-- Marts, nest trees and water near them). Don\'t edit: run it again. Used by config/questAliases.lua.', '']
    add = []
    for region, (town, mart_town, prof, clerk, assistant, seal, rod, nest) in HUBS.items():
        lab = labs[town]
        tx, ty, tz = towns[town]
        mx, my, _ = towns[mart_town]
        mart = min(marts['all'], key=lambda p: math.hypot(p[0] - mx, p[1] - my))
        box = (min(tx, mx) - 90, min(ty, my) - 90, max(tx, mx) + 90, max(ty, my) + 90)
        raw = johto_edit.read_boxes(data, {'a': box})['a']
        t = {k: johto_edit.ids_of(v) for k, v in raw.items()}
        w = Walker(t, otb)
        start = min((k for k in t if k[2] == 7 and w.standable(k)), key=lambda k: (k[0] - tx) ** 2 + (k[1] - ty) ** 2)
        seen = w.reach(start, box)
        professor = tuple(lab['professor_pos'])
        # (Doroty wanders: her spawn spot may be a desk's; the nearest floor a trainer reaches)
        sp = tuple(lab['seal_pos'])
        seal_pos = min((k for k in seen if k[2] == 7 and abs(k[0] - sp[0]) <= 4 and abs(k[1] - sp[1]) <= 4
                        and t.get((k[0], k[1], 6))), key=lambda k: abs(k[0] - sp[0]) + abs(k[1] - sp[1]))
        door = tuple(lab['door_outside'])
        clerk_pos = (mart[0] - 2, mart[1] + 2, mart[2])
        lab_box = [p[0] for p in [professor]]
        # the assistant: open grass two to four tiles from the door, off the path, not in front of it
        cands = [(door[0] + dx, door[1] + dy, 7) for dx in range(-4, 5) for dy in range(-4, 5)
                 if 2 <= max(abs(dx), abs(dy)) <= 4]
        cands = [k for k in cands if k in seen and w.standable(k) and raw[k].house_id == 0
                 and not t.get((k[0], k[1], 6)) and t[k][0] not in (103,)]
        assistant_pos = min(cands, key=lambda k: (abs(k[0] - door[0]) + abs(k[1] - door[1]), k[1], k[0]))
        for name, pos in ((prof, professor), (seal, seal_pos), (clerk, clerk_pos), (assistant, assistant_pos)):
            ok = pos in seen and w.standable(pos)
            print('%-7s %-18s %s %s' % (region, name, pos, 'ok' if ok else 'NOT REACHED'))
            assert ok, name
            add.append((pos, [('npc', name, 0, 0)]))
        trees = sorted((k for k in t if k[2] == 7 and NEST_TREE in t[k] and
                        any((k[0] + a, k[1] + b, 7) in seen for a, b in ((0, 1), (0, -1), (1, 0), (-1, 0)))),
                       key=lambda k: math.hypot(k[0] - door[0], k[1] - door[1]))[:5]
        # (a rod reaches a few tiles: water within 3 tiles of ground a trainer walks on)
        water = min((k for k in t if k[2] == 7 and t[k] and t[k][0] in WATER and
                     any((k[0] + a, k[1] + b, 7) in seen for a in range(-3, 4) for b in range(-3, 4))),
                    key=lambda k: math.hypot(k[0] - door[0], k[1] - door[1]))
        print('        nest trees %s, water %s (%d tiles)' % (trees, water, math.hypot(water[0] - door[0], water[1] - door[1])))
        lab_name = '%s Lab' % prof.split()[-1]
        words = [
            ('Pallet PokeMart', '%s PokeMart' % mart_town),
            ("Oak's pupil", "%s's pupil" % prof),
            ('my assistant, Jofrey. He is just outside the lab, by the pond to the east',
             'my assistant, %s. He is just outside the lab' % assistant.split()[-1]),
            ('inside the Oak Lab', 'inside the %s' % lab_name),
            ('go east, you will find some Nest Trees', 'look around the lab, you will find some Nest Trees (I marked them on your map)'),
            ('hook 5 Magikarp', 'hook 5 %s' % rod),
            ('Jofrey', assistant.split()[-1]),
            ('Doroty', seal),
            ('Patton', clerk),
        ]
        out.append('QUEST_HUBS.%s = {' % region)
        out.append('    marks = {')
        out.append('        order = { { pos = %s, text = "%s PokeMart" } },' % (lua_pos(clerk_pos), mart_town))
        out.append('        assistant = { { pos = %s, text = "%s" } },' % (lua_pos(assistant_pos), assistant))
        out.append('        nest = { %s },' % ', '.join('{ pos = %s, text = "Nest Tree" }' % lua_pos(k) for k in trees))
        out.append('        water = { { pos = %s, text = "Water to fish in" } },' % lua_pos(water))
        out.append('    },')
        out.append('    -- %s: its Old Rod hooks %s first, its nest trees drop %s first' % (region, rod, nest))
        out.append('    words = {')
        for a, b in words:
            out.append('        { "%s", "%s" },' % (a.replace('"', '\\"'), b.replace('"', '\\"')))
        out.append('    },')
        out.append('}')
        out.append('')
    open(os.path.join(DATA, 'lib', 'ps', 'config', 'questHubs.lua'), 'w').write('\n'.join(out))
    # the NPCs on the map (any of them already there are moved)
    names = {n for _, row in add for _, n, _, _ in row}
    src = open(args.spawns, encoding='latin-1').read()
    def drop(x, y, z, body):
        return any('name="%s"' % n in body for n in names) and body.count('<npc') == 1
    open(args.spawns, 'w', encoding='latin-1').write(johto_edit.edit_spawns(src, drop, add))
    print('wrote questHubs.lua and %d NPCs' % len(add))


if __name__ == '__main__':
    main()
