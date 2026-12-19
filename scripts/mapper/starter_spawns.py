#!/usr/bin/env python3
"""Gentle wild Pokemon round the new regions' starting towns, as round Pallet.

    scripts/mapper/starter_spawns.py [--spawns mapper/map/map-spawn.xml] [--dry-run]

A new trainer starts at level 5 with a level 5 Pokemon. Round Pallet every wild Pokemon is one of
the gentle kinds (Caterpie, Oddish, Pidgey: pacific in their monster files, they only fight back);
round New Bark, Littleroot, Twinleaf and Nuvema the spawns kept their species' own levels (Patrat
5 to 15, Herdier more) and most of them attack on sight. Here, for the wild spawns on the surface
within REACH tiles of those towns:
  * an evolved Pokemon becomes its first stage (Herdier -> Lillipup, Staravia -> Starly ...)
  * the level is fixed low: 2 to 5 by the town, up to 4 to 8 at the edge of REACH
The common early kinds of Hoenn, Sinnoh and Unova are made gentle in their monster files (GENTLE),
as Kanto's and Johto's are. Spawns underground (sewers, caves: below the surface floor) stay as they
are. Run again after build_region_spawns.py.
"""
import argparse
import math
import os
import random
import re

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
LABELS = os.path.join(ROOT, 'core', 'client-redemption', 'pokeverse-modern', 'modules', 'game_minimap', 'map_labels.lua')
MONSTERS = os.path.join(ROOT, 'core', 'server', 'data', 'monster', 'Pokemons')
TOWNS = ('New Bark', 'Littleroot', 'Twinleaf', 'Nuvema')
REACH = 70
SURFACE = 7
# first stages for the evolved Pokemon that spawn round the starting towns
FIRST_STAGE = {
    'Herdier': 'Lillipup', 'Stoutland': 'Lillipup', 'Watchog': 'Patrat', 'Liepard': 'Purrloin',
    'Tranquill': 'Pidove', 'Unfezant': 'Pidove', 'Swadloon': 'Sewaddle', 'Leavanny': 'Sewaddle',
    'Staravia': 'Starly', 'Staraptor': 'Starly', 'Bibarel': 'Bidoof', 'Kricketune': 'Kricketot',
    'Luxio': 'Shinx', 'Luxray': 'Shinx', 'Linoone': 'Zigzagoon', 'Mightyena': 'Poochyena',
    'Lombre': 'Lotad', 'Ludicolo': 'Lotad', 'Nuzleaf': 'Seedot', 'Shiftry': 'Seedot',
    'Furret': 'Sentret', 'Noctowl': 'Hoothoot', 'Raticate': 'Rattata', 'Pidgeotto': 'Pidgey',
    'Pidgeot': 'Pidgey', 'Dodrio': 'Doduo', 'Graveler': 'Geodude', 'Golem': 'Geodude',
    'Wigglytuff': 'Jigglypuff', 'Nidorina': 'Nidorana', 'Nidoqueen': 'Nidorana', 'Nidorino': 'Nidorano',
    'Nidoking': 'Nidorano', 'Beautifly': 'Wurmple', 'Dustox': 'Wurmple', 'Cascoon': 'Wurmple',
    'Silcoon': 'Wurmple', 'Flaaffy': 'Mareep', 'Ampharos': 'Mareep', 'Ledian': 'Ledyba',
    'Ariados': 'Spinarak', 'Butterfree': 'Caterpie', 'Metapod': 'Caterpie',
}
# early kinds of the new regions that only fight back, like Kanto's Pidgey and Caterpie
GENTLE = ('Zigzagoon', 'Lotad', 'Seedot', 'Starly', 'Bidoof', 'Kricketot', 'Burmy', 'Patrat', 'Lillipup',
          'Pidove', 'Sewaddle')


def town_centres():
    s = open(LABELS, encoding='utf-8').read()
    out = {}
    for m in re.finditer(r'kind = "city", region = "\w+", name = "([^"]+)", position = \{ x = (\d+), y = (\d+)', s):
        name = re.sub(r' (Town|City)$', '', m.group(1))
        if name in TOWNS:
            out[name] = (int(m.group(2)), int(m.group(3)))
    missing = set(TOWNS) - set(out)
    if missing:
        raise SystemExit('no map label for %s' % ', '.join(sorted(missing)))
    return out


def make_gentle(dry):
    changed = []
    for name in GENTLE:
        path = os.path.join(MONSTERS, name.lower() + '.xml')
        s = open(path, encoding='utf-8').read()
        t = s.replace('<flag pacific="0"/>', '<flag pacific="1"/>')
        if t != s:
            changed.append(name)
            if not dry:
                open(path, 'w', encoding='utf-8').write(t)
    return changed


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--spawns', default=os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml'))
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    centres = town_centres()
    known = {f[:-4].lower() for f in os.listdir(MONSTERS) if f.endswith('.xml')}
    text = open(args.spawns, encoding='utf-8').read()
    rng = random.Random(5)
    counts = {t: 0 for t in TOWNS}

    def spawn(m):
        cx, cy = int(m.group(1)), int(m.group(2))
        near = [(math.hypot(cx - x, cy - y), t) for t, (x, y) in centres.items()]
        dist, town = min(near)
        if dist > REACH:
            return m.group(0)

        def monster(mm):
            name, z = mm.group(1), int(mm.group(2))
            if z > SURFACE or name.lower() not in known:
                return mm.group(0)
            counts[town] += 1
            new = FIRST_STAGE.get(name, name)
            low = 2 + round(2 * dist / REACH)
            level = rng.randint(low, low + 3)
            out = mm.group(0).replace('name="%s"' % name, 'name="%s"' % new)
            return re.sub(r'level="\d+"', 'level="%d"' % level, out)
        return re.sub(r'<monster name="([^"]+)" x="-?\d+" y="-?\d+" z="(\d+)"[^>]*/>', monster, m.group(0))

    new = re.sub(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="\d+"[^>]*>.*?</spawn>', spawn, text, flags=re.S)
    for t in TOWNS:
        print('%-10s %3d wild spawns made gentle' % (t, counts[t]))
    print('gentle kinds:', ', '.join(make_gentle(args.dry_run)) or 'none new')
    if not args.dry_run:
        open(args.spawns, 'w', encoding='utf-8').write(new)


if __name__ == '__main__':
    main()
