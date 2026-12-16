#!/usr/bin/env python3
"""Trainers to battle on the routes and in the caves of Johto, Hoenn, Sinnoh and Unova.

    scripts/mapper/build_region_trainers.py [--map mapper/map/dev.otbm] [--per-spawns 45] [--max 4]
                                            [--regions Johto Hoenn Sinnoh Unova] [--dry-run]

- Every route, outskirts and cave area (the client's area names, game_environment/areas_*.lua) gets
  one trainer for about every PER_SPAWNS wild Pokemon spawning in it, one to MAX of them; towns,
  houses and the sea get none.
- A trainer's team is that area's own Pokemon (the ones that spawn there, the commoner ones more
  often), three at low levels up to six at high ones, at about the area's level (the species'
  level ranges where they spawn). Like Kanto's route trainers: battle again after six hours,
  experience and respect for winning, the Pokemon worth experience.
- A trainer stands on open ground in its area, near where its Pokemon spawn and by a path when one
  is close, off any spawn spot, out of the way (every tile round it walkable) and apart from the
  other trainers and NPCs.
- Writes lib/ps/config/regionTrainers.lua (name: region, area, level, team, storages), an NPC file
  per trainer (script npcbattle_region.lua) and their spawns in map-spawn.xml. A rerun takes out
  the trainers it made before and places them again. Storages: 48000 + 2n (last battle) and
  48001 + 2n (level).
"""
import argparse
import collections
import json
import os
import random
import re
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
from spawn_audit import region_of  # noqa: E402
from walkcheck import Walker  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
DATA = os.path.join(ROOT, 'core', 'server', 'data')
ENV = os.path.join(ROOT, 'core', 'client-redemption', 'pokeverse-modern', 'modules', 'game_environment')
CONFIG = os.path.join(DATA, 'lib', 'ps', 'config', 'regionTrainers.lua')
NPC_DIR = os.path.join(DATA, 'npc')
SCRIPT = 'npcbattle_region.lua'
STORAGE = 48000
STORAGE_END = 49999
REGIONS = ('Johto', 'Hoenn', 'Sinnoh', 'Unova')
NOT_ROUTES = re.compile(r'^(Pokemon Center|Pokemon Mart|House|Gym|Ranger Club)$|\bSea\b|^I\.S\.S\.')
CELL = 16
SEARCH = 6
APART = 12           # from another trainer
FROM_NPC = 4         # from any other NPC
PATHS = {'dirt', 'light dirt', 'earth', 'earth (stone border)', 'dry earth', 'cobblestone', 'dark cobblestone',
         'grassy cobblestone', 'ugly cobblestone', 'pavement', 'gray stone tiles', 'white gravel', 'jungle dirt',
         'small tiled gray stone', 'wooden floor', 'drawbridge'}
LOOKS = list(range(611, 637))
GREETINGS = [
    "Hey, |PLAYERNAME|! Trainers who meet on the road {battle}. Ready?",
    "I've been training out here all day. Want to {battle}, |PLAYERNAME|?",
    "You look strong, |PLAYERNAME|. Let's see in a {battle}!",
    "My Pokemon know every corner of %(area)s. Up for a {battle}?",
    "Hold it, |PLAYERNAME|! Nobody passes without a {battle}!",
    "A trainer! Finally! Let's {battle}, |PLAYERNAME|!",
    "I caught my whole team right here in %(area)s. Care to {battle}?",
    "Hi, |PLAYERNAME|. Fancy a friendly {battle}?",
]
FIRST = """Aaron Abby Adele Aiden Alma Amos Anika Arden Ari Asher Ava Basil Bea Bennett Bianca Blair Bo Bram
Brenna Brody Calla Calvin Cara Carmen Cass Cecil Celia Chase Cleo Cody Cora Dale Dana Dante Darcy Dax Della
Derek Dina Dora Drake Edie Elias Elise Ellis Elsa Emery Enid Ezra Faye Felix Fern Fiona Flynn Freya Gale Gemma
Gideon Gina Glenn Greta Gus Hal Hana Hank Hazel Heath Hilda Holly Hugo Ida Igor Imani Ines Ira Iris Ivan Ivy
Jace Jada Jago Jalen Jana Jasper Jem Joel Joy Jude Juno Kai Kara Keely Kenji Kira Knox Lana Lark Leah Leif
Lena Leon Lila Lina Lior Lise Logan Lola Lorne Lucy Lyle Mabel Mae Malik Mara Marco Maya Mel Milo Mina Mira
Nadia Nell Nico Nina Noah Nora Oda Olin Omar Opal Orla Otis Paige Pax Petra Piper Quin Raya Reed Remy Rhea
Rita Rory Rosa Rowan Ruby Rufus Sage Sami Selma Seth Shea Silas Sofia Sol Stella Tamsin Tara Tate Tess Theo
Tilda Toby Tova Uma Vera Vince Wade Willa Wren Xena Yara Yuri Zane Zara Zeke Zoe""".split()
LAST = """Abbott Acre Alder Ames Ashby Avery Bailey Banks Barlow Baxter Beck Bell Birch Blake Bolt Bowen Boyd
Brandt Brook Burke Byrne Cain Calder Carver Chase Clay Cobb Cole Combs Crane Croft Cross Dale Dalton Dane
Dawes Dean Drake Duke Dunn Dyer Eames Ellery Elm Ember Faber Fair Falk Farrow Fenn Finch Fisk Fleming Ford
Fox Frost Gale Garner Glen Gold Grant Gray Grove Hale Harlow Hart Hayes Heath Hill Holt Hood Hope Hurst Ives
Jarvis Keane Kemp Kerr Knight Lake Lane Lark Lowe Lyle Lynch Marsh Mason Meade Moss North Nye Oak Orr Pace
Page Park Pike Pine Poole Price Quill Rain Rand Reed Reeve Rhodes Rider Rook Rowe Rush Sands Shaw Shore Slate
Snow Stone Storm Swift Thorne Tide Toll Vale Vance Ward Weller West Wilde Winter Wolfe Wren Yates York""".split()


def load_areas(region):
    s = open(os.path.join(ENV, 'areas_%s.lua' % region.lower()), encoding='utf-8').read()
    for m in re.finditer(r'\{\s*(\d+),\s*(\d+),\s*(\d+),\s*(\d+),\s*(\d+),\s*(\d+),\s*"([^"]*)"', s):
        yield tuple(map(int, m.groups()[:6])) + (m.group(7),)


class Areas:
    """The client's area names: the first rectangle holding a spot names it (sounds_pokeverse.lua)."""

    def __init__(self, regions):
        self.cells = collections.defaultdict(list)
        n = 0
        for region in regions:
            for a in load_areas(region):
                n += 1
                for cx in range(a[0] // 32, a[3] // 32 + 1):
                    for cy in range(a[1] // 32, a[4] // 32 + 1):
                        self.cells[(cx, cy)].append((n, a))

    def at(self, x, y, z):
        best = None
        for n, a in self.cells.get((x // 32, y // 32), ()):
            if a[0] <= x <= a[3] and a[1] <= y <= a[4] and a[2] <= z <= a[5] and (best is None or n < best[0]):
                best = (n, a)
        return best[1][6] if best else None


def monster_levels():
    xml = open(os.path.join(DATA, 'monster', 'monsters.xml'), encoding='latin-1').read()
    out = {}
    for name, path in re.findall(r'<monster name="([^"]+)" file="([^"]+)"', xml):
        try:
            s = open(os.path.join(DATA, 'monster', path), encoding='latin-1').read(600)
        except OSError:
            continue
        lo = re.search(r'minLevel="(\d+)"', s)
        hi = re.search(r'maxLevel="(\d+)"', s)
        if lo and hi:
            out[name] = (int(lo.group(1)), int(hi.group(1)))
    return out


def read_cells(data, cells):
    """{(x, y, z): RawTile} for the tiles in the CELL x CELL squares `cells` holds."""
    out = {}
    area = cur = None
    for ev, t, depth, a, b, _ in pvmap.walk(data):
        if ev == 'open':
            if t == pvmap.TILE_AREA:
                area = struct.unpack_from('<HHB', pvmap.unescape(data[a:b]), 0)
            elif t in (pvmap.TILE, pvmap.HOUSETILE):
                p = pvmap.unescape(data[a:b])
                x, y, z = area[0] + p[0], area[1] + p[1], area[2]
                cur = None
                if (x // CELL, y // CELL) in cells:
                    _, _, house, flags, item = pvmap.parse_tile_props(p, t == pvmap.HOUSETILE)
                    cur = pvmap.RawTile(house, flags, item, b)
                    out[(x, y, z)] = cur
        elif t in (pvmap.TILE, pvmap.HOUSETILE) and cur is not None:
            cur.children = data[cur.children:b - 1]
            cur = None
    return out


def spread(points, k, rng):
    """k of `points` spread out: each next one the farthest from those taken."""
    if not points:
        return []
    taken = [points[rng.randrange(len(points))]]
    far = {p: (p[0] - taken[0][0]) ** 2 + (p[1] - taken[0][1]) ** 2 for p in points}
    while len(taken) < min(k, len(points)):
        p = max(far, key=far.get)
        taken.append(p)
        for q in far:
            far[q] = min(far[q], (q[0] - p[0]) ** 2 + (q[1] - p[1]) ** 2)
    return taken


def team_size(level):
    return 3 if level < 15 else 4 if level < 30 else 5 if level < 50 else 6


def lua(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--spawns', default=os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml'))
    ap.add_argument('--regions', nargs='*', default=list(REGIONS))
    ap.add_argument('--per-spawns', type=int, default=45)
    ap.add_argument('--max', type=int, default=4)
    ap.add_argument('--seed', type=int, default=7)
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    rng = random.Random(args.seed)

    old = {}
    if os.path.exists(CONFIG):
        for name in re.findall(r'^\s*\[("(?:[^"\\]|\\.)*")\] = \{', open(CONFIG, encoding='utf-8').read(), re.M):
            old[json.loads(name)] = True
    spawns = open(args.spawns, encoding='latin-1').read()
    spawns = johto_edit.edit_spawns(spawns, lambda x, y, z, body: re.search(
        r'<npc name="([^"]+)"', body) is not None and re.search(r'<npc name="([^"]+)"', body).group(1) in old
        and body.count('<npc ') == 1 and '<monster' not in body, [])

    levels = monster_levels()
    areas = Areas(args.regions)
    wild = collections.defaultdict(list)      # (region, area) -> [(x, y, z, species, level)]
    npc_at = []
    taken_spots = set()
    for m in re.finditer(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"[^>]*>(.*?)</spawn>', spawns, re.S):
        cx, cy = int(m.group(1)), int(m.group(2))
        for n in re.finditer(r'<(monster|npc) name="([^"]*)" x="(-?\d+)" y="(-?\d+)" z="(\d+)"[^>]*?level="(\d+)"',
                             m.group(4)):
            x, y, z = cx + int(n.group(3)), cy + int(n.group(4)), int(n.group(5))
            taken_spots.add((x, y, z))
            if n.group(1) == 'npc':
                npc_at.append((x, y, z))
                continue
            region = region_of(x, y)
            if region not in args.regions or n.group(2) not in levels:
                continue
            name = areas.at(x, y, z)
            if not name or NOT_ROUTES.search(name):
                continue
            lo, hi = levels[n.group(2)]
            lvl = int(n.group(6)) or (lo + hi) / 2
            wild[(region, name)].append((x, y, z, n.group(2), lvl))

    data = open(args.map, 'rb').read()
    towns = set()
    for ev, kind, depth, a, b, *r in pvmap.walk(data):
        if ev == 'open' and kind == pvmap.TOWN:
            p = pvmap.unescape(data[a:b])
            k = struct.unpack_from('<H', p, 4)[0]
            towns.add(p[6:6 + k].decode('latin-1'))
    plan = []        # (region, area, want, seeds, entries)
    for (region, name), entries in sorted(wild.items()):
        if name in towns:
            continue
        want = max(1, min(args.max, round(len(entries) / args.per_spawns)))
        seeds = spread(sorted({(e[0], e[1], e[2]) for e in entries}), want * 4, rng)
        plan.append((region, name, want, seeds, entries))
    cells = {((s[0] + dx) // CELL, (s[1] + dy) // CELL) for p in plan for s in p[3]
             for dx in (-SEARCH - 2, 0, SEARCH + 2) for dy in (-SEARCH - 2, 0, SEARCH + 2)}
    print('reading %d map squares for %d areas...' % (len(cells), len(plan)))
    tiles = read_cells(data, cells)
    ids = {k: johto_edit.ids_of(v) for k, v in tiles.items()}
    otb = pvmap.Otb(os.path.join(DATA, 'items', 'items.otb'))
    walker = Walker(ids, otb)
    import autoborder
    brushes = autoborder.Brushes()

    def ground(p):
        b = brushes.by_item.get(ids[p][0]) if p in ids and ids[p] else None
        return b.name if b else None

    def ok(p, name):
        x, y, z = p
        if p in taken_spots or not walker.standable(p) or tiles[p].house_id or walker.changes(p):
            return False
        if z == 7 and any((x, y, zz) in ids for zz in range(4, 7)):
            return False       # under a roof or a bridge
        around = [(x + a, y + b, z) for a in (-1, 0, 1) for b in (-1, 0, 1) if a or b]
        if not all(walker.standable(q) and not walker.changes(q) for q in around):
            return False
        return areas.at(x, y, z) == name

    existing = set(n[:-4] for n in os.listdir(NPC_DIR) if n.endswith('.xml')) - set(old)
    names = [f + ' ' + l for f in FIRST for l in LAST if f != l]
    rng.shuffle(names)
    names = [n for n in names if n not in existing]
    trainers, placed = [], []
    for region, name, want, seeds, entries in plan:
        got = 0
        counts = collections.Counter(e[3] for e in entries)
        level = round(sum(e[4] for e in entries) / len(entries))
        for seed in seeds:
            if got >= want:
                break
            best = None
            sx, sy, sz = seed
            for dx in range(-SEARCH, SEARCH + 1):
                for dy in range(-SEARCH, SEARCH + 1):
                    p = (sx + dx, sy + dy, sz)
                    if p not in ids or not ok(p, name):
                        continue
                    if any(abs(q[0] - p[0]) < APART and abs(q[1] - p[1]) < APART and q[2] == p[2] for q in placed):
                        continue
                    if any(abs(q[0] - p[0]) <= FROM_NPC and abs(q[1] - p[1]) <= FROM_NPC and q[2] == p[2] for q in npc_at):
                        continue
                    path = any(ground((p[0] + a, p[1] + b, sz)) in PATHS for a in range(-2, 3) for b in range(-2, 3))
                    score = abs(dx) + abs(dy) - (4 if path else 0) + (3 if ground(p) in PATHS else 0)
                    if best is None or score < best[0]:
                        best = (score, p)
            if not best:
                continue
            p = best[1]
            placed.append(p)
            got += 1
            size = team_size(level)
            pool = list(counts)
            team = []
            while len(team) < size:
                choices = [s for s in pool if team.count(s) < (1 if len(pool) >= size else 2)] or pool
                team.append(rng.choices(choices, weights=[counts[s] for s in choices])[0])
            trainers.append({'name': names.pop(), 'region': region, 'area': name, 'pos': p, 'level': max(5, min(100, level)),
                             'team': team, 'look': rng.choice(LOOKS), 'colors': [rng.randrange(0, 133) for _ in range(4)],
                             'greet': rng.choice(GREETINGS) % {'area': name}})
        if got < want:
            print('%-8s %-32s %d of %d placed' % (region, name, got, want))
    if STORAGE + 2 * len(trainers) - 1 > STORAGE_END:
        sys.exit('too many trainers for the storages %d-%d' % (STORAGE, STORAGE_END))
    by = collections.Counter(t['region'] for t in trainers)
    print('trainers:', dict(by), 'total', len(trainers))
    os.makedirs(os.path.join(ROOT, 'build'), exist_ok=True)
    json.dump(trainers, open(os.path.join(ROOT, 'build', 'region-trainers.json'), 'w'), indent=1)
    if args.dry_run:
        return

    for name in old:
        path = os.path.join(NPC_DIR, name + '.xml')
        if os.path.exists(path) and SCRIPT in open(path, encoding='utf-8').read():
            os.remove(path)
    lines = ['-- Generated by scripts/mapper/build_region_trainers.py; edit that, not this.',
             '-- The route and cave trainers of Johto, Hoenn, Sinnoh and Unova (npc/scripts/npcbattle_region.lua):',
             '-- each one\'s region and area, level, team (the area\'s own Pokemon) and its two storages, the last',
             '-- battle and the level (48000 + 2n and 48001 + 2n).',
             'RegionTrainers = {']
    for n, t in enumerate(trainers):
        lines.append('    [%s] = { region = %s, area = %s, level = %d, storage = %d, team = { %s } },' % (
            lua(t['name']), lua(t['region'].lower()), lua(t['area']), t['level'], STORAGE + 2 * n,
            ', '.join(lua(s) for s in t['team'])))
    lines.append('}')
    open(CONFIG, 'w', encoding='utf-8').write('\n'.join(lines) + '\n')
    for t in trainers:
        c = t['colors']
        open(os.path.join(NPC_DIR, t['name'] + '.xml'), 'w', encoding='utf-8').write(
            '<?xml version="1.0" encoding="UTF-8"?>\n'
            '<npc name="%s" script="%s" walkinterval="0" floorchange="0">\n'
            '\t<health now="100" max="100"/>\n'
            '\t<look type="%d" head="%d" body="%d" legs="%d" feet="%d" addons="0"/>\n'
            '\t<parameters>\n'
            '\t\t<parameter key="message_greet" value="%s"/>\n'
            '\t\t<parameter key="idletime" value="30" />\n'
            '\t</parameters>\n'
            '</npc>\n' % (t['name'], SCRIPT, t['look'], c[0], c[1], c[2], c[3], t['greet']))
    add = [(t['pos'], [('npc', t['name'], 0, 0)]) for t in trainers]
    open(args.spawns, 'w', encoding='latin-1').write(johto_edit.edit_spawns(spawns, lambda *a: False, add))
    print('wrote', CONFIG, 'and', len(trainers), 'NPC files')


if __name__ == '__main__':
    main()
