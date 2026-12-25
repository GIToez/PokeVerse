#!/usr/bin/env python3
"""Caps wild Pokemon levels round the towns of Johto, Hoenn, Sinnoh and Unova, the way Kanto has them.

    scripts/mapper/rebalance_spawns.py [--dry-run]

Kanto (the reference, never changed here) keeps weak commons round its towns, around level 10, and
lets levels climb with distance; strong Pokemon live in their own zones further out. Each town of the
other regions gets a stage of the game (STAGE: 0 for the starting towns, then its gym's place in
the region's order), and every wild Pokemon of that town's zone gets a level cap:

  * within 20 tiles of the town: 25;
  * 21 to 50 tiles: 35 (starting towns and the first gym's) or 40;
  * 51 to 100 tiles: 55 or 65;
  * further out: 100.
These are what 95 in a hundred of Kanto's wild Pokemon stay under at each distance (Kanto's levels
don't rise with its gym order, only with distance from town).

A Pokemon over its cap becomes its most evolved earlier form that fits (Herdier -> Lillipup,
Linoone -> Zigzagoon), at a level under the cap; when even the first form doesn't fit, it keeps
the first form at the cap. Starter families (like Kanto's Charizard ground) and the Battle Zone
and Sunyshore (endgame) are left as they are. Kanto and the Orange Islands are never touched.
Both copies of map-spawn.xml are written. Run again it changes nothing.
"""
import argparse
import collections
import glob
import importlib.util
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
DATA = os.path.join(ROOT, 'core', 'server', 'data')
SPAWN_FILES = [os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml'), os.path.join(DATA, 'world', 'map-spawn.xml')]
REGIONS = ('johto', 'hoenn', 'sinnoh', 'unova')
STAGE = {
    'New Bark': 0, 'Cherrygrove': 0, 'Violet': 1, 'Azalea': 2, 'Goldenrod': 3, 'Ecruteak': 4,
    'Cianwood': 5, 'Olivine': 6, 'Mahogany': 7, 'Blackthorn': 8,
    'Littleroot': 0, 'Oldale': 0, 'Petalburg': 1, 'Rustboro': 1, 'Dewford': 2, 'Slateport': 2,
    'Mauville': 3, 'Verdanturf': 3, 'Fallarbor': 4, 'Lavaridge': 4, 'Fortree': 6, 'Lilycove': 6,
    'Mossdeep': 7, 'Pacifidlog': 7, 'Sootopolis': 8,
    'Twinleaf': 0, 'Sandgem': 0, 'Jubilife': 0, 'Oreburgh': 1, 'Floaroma': 1, 'Eterna': 2,
    'Solaceon': 3, 'Veilstone': 3, 'Pastoria': 4, 'Celestic': 4, 'Valor Lakefront': 4, 'Hearthome': 5,
    'Canalave': 6, 'Snowpoint': 7,
    'Nuvema': 0, 'Accumula': 0, 'Aspertia': 1, 'Floccesy': 1, 'Striaton': 1, 'Virbank': 2, 'Nacrene': 2,
    'Castelia': 3, 'Nimbasa': 4, 'Driftveil': 5, 'Mistralton': 6, 'Lentimas': 6, 'Icirrus': 7,
    'Opelucid': 8, 'Lacunosa': 8, 'Undella': 8, 'Black': 8, 'Humilau': 8,
}
ENDGAME = {'Resort Area', 'Survival Area', 'Fight Area', 'Sunyshore'}
STARTERS = {'Bulbasaur', 'Charmander', 'Squirtle', 'Chikorita', 'Cyndaquil', 'Totodile', 'Treecko', 'Torchic',
            'Mudkip', 'Turtwig', 'Chimchar', 'Piplup', 'Snivy', 'Tepig', 'Oshawott'}
MON = re.compile(r'<monster name="([^"]+)" x="(-?\d+)" y="(-?\d+)"(?: z="(\d+)")?([^>]*?)/>')
SPAWN = re.compile(r'(<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"[^>]*>)(.*?)(</spawn>)', re.S)


def anchors_module():
    spec = importlib.util.spec_from_file_location('mla', os.path.join(ROOT, 'scripts', 'make-legendary-anchors.py'))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def level_ranges():
    files = dict(re.findall(r'<monster name="([^"]+)" file="([^"]+)"',
                            open(os.path.join(DATA, 'monster', 'monsters.xml'), encoding='latin-1').read()))
    cache = {}

    def lv(name):
        if name not in cache:
            path = os.path.join(DATA, 'monster', files.get(name, ''))
            lo = hi = 0
            if name in files and os.path.exists(path):
                text = open(path, encoding='latin-1').read(4000)
                a, b = re.search(r'minLevel="(\d+)"', text), re.search(r'maxLevel="(\d+)"', text)
                lo, hi = int(a.group(1)) if a else 0, int(b.group(1)) if b else 0
            cache[name] = (lo, hi)
        return cache[name]
    return lv, set(files)


def pre_evolutions():
    pre = {}
    config = os.path.join(DATA, 'lib', 'ps', 'config')
    for path in (glob.glob(os.path.join(config, '_pokemon', '*.lua')) + glob.glob(os.path.join(config, 'pokemon*.lua'))
                 + glob.glob(os.path.join(config, 'pokemon', '*.lua'))):
        text = open(path, encoding='latin-1').read()
        for m in re.finditer(r'POKEMON\["([^"]+)"\]\s*=\s*\{', text):
            if m.group(1).startswith(('Test ', 'Angry ')):
                continue
            e = re.search(r'evolutions\s*=\s*\{(.*?)\}\s*,\s*\n', text[m.end():m.end() + 3000], re.S)
            if e:
                for name in re.findall(r'name\s*=\s*"([^"]+)"', e.group(1)):
                    pre.setdefault(name, m.group(1))
    return pre


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    mla = anchors_module()
    zone_of = mla.zone_finder(mla.read_towns())
    lv, known = level_ranges()
    pre = pre_evolutions()

    def family_root(name):
        while name in pre:
            name = pre[name]
        return name

    def fix(name, x, y, z, level):
        shiny = name.startswith('Shiny ')
        species = name[6:] if shiny else name
        zone, dist, region, _ = zone_of(x, y)
        if region not in REGIONS or zone in ENDGAME or zone not in STAGE or family_root(species) in STARTERS:
            return None
        stage = STAGE[zone]
        lo, hi = (level, level) if level else lv(species)
        early = stage <= 1
        if dist <= 20:
            cap = 25
        elif dist <= 50:
            cap = 35 if early else 40
        elif dist <= 100:
            cap = 55 if early else 65
        else:
            cap = 100
        if hi <= cap:
            return None
        form = species
        while lv(form)[0] > cap and form in pre and ('Shiny ' + pre[form] if shiny else pre[form]) in known:
            form = pre[form]
        flo, fhi = lv(form)
        new_level = max(min(fhi, cap - (x * 7 + y * 3) % 5), min(flo, cap), 1)
        return ('Shiny ' + form if shiny else form), new_level

    changes = collections.Counter()

    def rewrite_block(block):
        cx, cy, cz = int(block.group(2)), int(block.group(3)), int(block.group(4))

        def rewrite_mon(m):
            name, x, y = m.group(1), cx + int(m.group(2)), cy + int(m.group(3))
            z = int(m.group(4) or cz)
            rest = m.group(5)
            lm = re.search(r'level="(\d+)"', rest)
            out = fix(name, x, y, z, int(lm.group(1)) if lm else 0)
            if not out:
                return m.group(0)
            new_name, new_level = out
            changes[(name, new_name)] += 1
            rest = re.sub(r'level="\d+"', 'level="%d"' % new_level, rest) if lm else rest.rstrip() + ' level="%d"' % new_level
            zpart = ' z="%s"' % m.group(4) if m.group(4) else ''
            return '<monster name="%s" x="%s" y="%s"%s%s/>' % (new_name, m.group(2), m.group(3), zpart, rest)
        return block.group(1) + MON.sub(rewrite_mon, block.group(5)) + block.group(6)

    src = open(SPAWN_FILES[0], encoding='latin-1').read()
    out = SPAWN.sub(rewrite_block, src)
    print('%d spawns changed' % sum(changes.values()))
    for (a, b), n in changes.most_common(40):
        print('  %s -> %s x%d' % (a, b, n))
    if not args.dry_run:
        for path in SPAWN_FILES:
            open(path, 'w', encoding='latin-1').write(out)


if __name__ == '__main__':
    main()
