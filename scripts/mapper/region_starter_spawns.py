#!/usr/bin/env python3
"""Sinnoh's and Unova's starters in the wild, the way Johto's and Hoenn's are.

    scripts/mapper/region_starter_spawns.py [--dry-run]

The regional starts (#441) put 36 spawns of each first stage in one spot, and no Servine, Grotle or
the like anywhere; Snivy ended up on the snowy slopes by Driftveil and Mistralton and Oshawott on
the snowfield by Icirrus. Johto's and Hoenn's starter grounds (build_region_spawns.py, STARTERS)
have the whole family, by stage 55, 32 and 13 in a hundred. Here:
  * Snivy moves to Pinwheel Forest and Oshawott to the banks of Route 11 (the river route); the
    spawns they leave go back to the Pokemon round them on the same floor of the same area;
  * every Sinnoh and Unova starter ground gets the family: of its starter spawns, 55 in a hundred
    stay the first stage, 32 become the second and 13 the third.
Both copies of map-spawn.xml (mapper/map and core/server/data/world) are written. Run again it
changes nothing (the moved starters are already gone from their old spots).
"""
import argparse
import collections
import os
import random
import re

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
SPAWN_FILES = [os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml'),
               os.path.join(ROOT, 'core', 'server', 'data', 'world', 'map-spawn.xml')]
AREA_FILES = [os.path.join(ROOT, 'core', 'client-redemption', 'pokeverse-modern', 'modules', 'game_environment',
                           'areas_%s.lua' % r) for r in ('unova', 'sinnoh')]
FAMILIES = {
    'Snivy': ('Snivy', 'Servine', 'Serperior'), 'Tepig': ('Tepig', 'Pignite', 'Emboar'),
    'Oshawott': ('Oshawott', 'Dewott', 'Samurott'), 'Turtwig': ('Turtwig', 'Grotle', 'Torterra'),
    'Chimchar': ('Chimchar', 'Monferno', 'Infernape'), 'Piplup': ('Piplup', 'Prinplup', 'Empoleon'),
}
MOVE = {'Snivy': 'Pinwheel Forest', 'Oshawott': 'Route 11'}
SPOTS = 36
STAGES = (55, 32, 13)
MON = re.compile(r'(<monster name=")([^"]+)(" x="(-?\d+)" y="(-?\d+)" z="(\d+)"[^>]*/>)')
SPAWN = re.compile(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"[^>]*>(.*?)</spawn>', re.S)


def load_areas():
    out = []
    for path in AREA_FILES:
        for m in re.finditer(r'\{ (\d+), (\d+), (\d+), (\d+), (\d+), (\d+), "([^"]+)"', open(path).read()):
            out.append((tuple(int(v) for v in m.groups()[:6]), m.group(7)))
    return out


def area_of(areas, x, y, z):
    for (x0, y0, z0, x1, y1, z1), name in areas:
        if x0 <= x <= x1 and y0 <= y <= y1 and z0 <= z <= z1:
            return name
    return None


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    rng = random.Random(41)
    areas = load_areas()
    s = open(SPAWN_FILES[0], encoding='utf-8').read()
    family_of = {n: first for first, fam in FAMILIES.items() for n in fam}

    # every wild monster line: (start offset of the name, name, x, y, z, area)
    mons = []
    for sp in SPAWN.finditer(s):
        cx, cy, cz = int(sp.group(1)), int(sp.group(2)), int(sp.group(3))
        for m in MON.finditer(sp.group(4)):
            x, y = cx + int(m.group(4)), cy + int(m.group(5))
            z = int(m.group(6))
            start = sp.start(4) + m.start(2)
            mons.append([start, m.group(2), x, y, z, area_of(areas, x, y, z)])
    new = {}   # start -> new name

    def name_at(mm):
        return new.get(mm[0], mm[1])

    for first, target in MOVE.items():
        fam = FAMILIES[first]
        old = [mm for mm in mons if mm[1] in fam and mm[5] != target]
        if not old:
            continue
        # the spots it leaves: a Pokemon of the same area and floor
        for mm in old:
            pool = [o[1] for o in mons if o[5] == mm[5] and o[4] == mm[4] and o[1] not in family_of]
            pool = pool or [o[1] for o in mons if o[5] == mm[5] and o[1] not in family_of]
            new[mm[0]] = rng.choice(pool)
        # its new ground: SPOTS of the target area's spawns, spread over it
        cand = [mm for mm in mons if mm[5] == target and mm[1] not in family_of]
        cand.sort(key=lambda mm: (mm[4], mm[2] // 6, mm[3] // 6))
        step = max(1, len(cand) // SPOTS)
        for mm in cand[::step][:SPOTS]:
            new[mm[0]] = first
        print('%s: %d spawns moved to %s' % (first, len(old), target))

    # the families, by stage
    for first, fam in FAMILIES.items():
        spots = [mm for mm in mons if name_at(mm) in fam]
        rng.shuffle(spots)
        n2 = round(len(spots) * STAGES[1] / 100)
        n3 = round(len(spots) * STAGES[2] / 100)
        have2 = [mm for mm in spots if name_at(mm) == fam[1]]
        have3 = [mm for mm in spots if name_at(mm) == fam[2]]
        firsts = [mm for mm in spots if name_at(mm) == fam[0]]
        for mm in firsts[:max(0, n3 - len(have3))]:
            new[mm[0]] = fam[2]
        firsts = [mm for mm in spots if name_at(mm) == fam[0]]
        for mm in firsts[:max(0, n2 - len(have2))]:
            new[mm[0]] = fam[1]
        c = collections.Counter(name_at(mm) for mm in mons if name_at(mm) in fam)
        print(first, dict(c))

    changes = {k: v for k, v in new.items()}
    print('%d spawns change' % len(changes))
    if args.dry_run:
        return
    out, last = [], 0
    for start in sorted(changes):
        name = next(mm[1] for mm in mons if mm[0] == start)
        out.append(s[last:start])
        out.append(changes[start])
        last = start + len(name)
    out.append(s[last:])
    text = ''.join(out)
    for path in SPAWN_FILES:
        open(path, 'w', encoding='utf-8').write(text)
        print('wrote', os.path.relpath(path, ROOT))


if __name__ == '__main__':
    main()
