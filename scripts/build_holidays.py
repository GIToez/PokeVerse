#!/usr/bin/env python3
"""Lays out every town's holiday decorations, and puts the city-wide holiday raids in every town.

    scripts/build_holidays.py [--map mapper/map/dev.otbm] [--dry] [--only Violet,Jubilife]

Decorations (lib/ps/config/decorationLayouts.lua, used by lib/ps/systems/080-decorations.lua):
each town gets a layout of places by role, and each decoration set fills the roles with its own
props (Decorations.SETS[...].roles), so one layout serves Christmas, Halloween and every season:

- house: a prop by each house's front door (map-house.xml's entries), a step out and to one side.
- door: the public buildings near the temple (the Pokemon Center, the Mart, the Gym, ...; a
  two-tile doorway under a roof with a wall on each side, houses have one-tile doors): a prop
  each side of the doorway, on the street, a wall prop (a wreath, a tapestry) on the wall beside
  it, and wall props (garlands) along the rest of its front. The doorway and the two tiles in front of it stay clear.
- center: the town's square, the most open ground near the temple (6x6 tiles walkable and under the
  sky, 4x4 in a cramped town), with the centrepiece (the Christmas tree) in the middle and a prop on
  each corner around it.
Towns too cramped for either (an island hut, a boardwalk) keep the automatic spots
(Decorations.spotsFor). Hand-placed props (/deco) still win over both.

Raids (data/raids/events): the Christmas and Halloween raids that cover "every city" (the stolen
presents, the Rocket Bots, the runaway Stantler, the haunted Gastly and the treat pots) were
written for Kanto's nine cities. This adds a section for each town of Johto, Hoenn, Sinnoh and
Unova between the markers below, rewritten when run again; Kanto's sections stay where they are.
Every town's section is then made as hard as its place on a trainer's journey (EARLY, LATE): no
monsters in the starting towns, the weaker Christmas monsters in the middle ones.
Monster areas and loose items keep off the decorations, the doorways and Santa's tile
(ChristmasEvent.getSantaSpot).

A spot is checked from the map the way the game checks it: a ground with nothing solid, no stairs
or water, not a house, nothing loose on it (borders are fine) and, for floor props, nothing
overhead.
"""
import argparse
import os
import re
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts', 'mapper'))
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
import walkcheck  # noqa: E402

RAIDS = os.path.join(ROOT, 'core', 'server', 'data', 'raids', 'events')
LAYOUTS = os.path.join(ROOT, 'core', 'server', 'data', 'lib', 'ps', 'config', 'decorationLayouts.lua')
BEGIN = '\t<!-- every town of Johto, Hoenn, Sinnoh and Unova: scripts/build_holidays.py writes this part -->\n'
END = '\t<!-- end of the part scripts/build_holidays.py writes -->\n'
# lib/ps/systems/079-weather.lua Weather.REGIONS, in its order (Johto's box overlaps Hoenn's sea)
REGIONS = [('johto', 1700, 20, 3048, 1270), ('orange', 2641, 1311, 4647, 3486), ('unova', 0, 0, 1750, 960),
           ('sinnoh', 100, 2250, 2300, 3742), ('hoenn', 48, 773, 2224, 2304)]
NEW = {'johto', 'hoenn', 'sinnoh', 'unova'}
NO_DECORATIONS = {'Tutorial'}   # Weather.ZONE_RULES none
REACH = 24          # tiles from the temple a layout looks
DOORS = 4           # public buildings decorated per town, nearest the temple first
ALWAYS_ON_TOP = 1 << 13
HORIZONTAL = 1 << 18  # items.otb: a wall with a hook on its south face
HANGABLE = 1 << 16    # items.otb: a thing that hangs on a hook
DECO = dict(per_town=6, min_distance=2, max_distance=16, clearance=2, spacing=3)  # Decorations.CONFIG


def door_ids():
    xml = open(os.path.join(ROOT, 'core', 'server', 'data', 'items', 'items.xml'), encoding='latin-1').read()
    ids = set()
    for m in re.finditer(r'<item (?:id="(\d+)"|fromid="(\d+)" toid="(\d+)")[^>]*name="([^"]*)"', xml):
        if 'door' in m.group(4).lower():
            ids |= set(range(int(m.group(1) or m.group(2)), int(m.group(1) or m.group(3)) + 1))
    return ids


DOOR_IDS = door_ids()


def sliding_ids():
    """the automatic doors' panels (lib/ps/events/movements/activationTile.lua turns them into each other)"""
    path = os.path.join(ROOT, 'core', 'server', 'data', 'lib', 'ps', 'events', 'movements', 'activationTile.lua')
    text = open(path, encoding='latin-1').read()
    return {int(i) for i in re.findall(r'(?:fromId|toId)\s*=\s*(\d+)', text)}


SLIDING = sliding_ids()


def region_of(x, y):
    for name, x0, y0, x1, y1 in REGIONS:
        if x0 <= x <= x1 and y0 <= y <= y1:
            return name
    return 'kanto'


def slug(name):
    return re.sub(r'[^a-z0-9]', '', name.lower())


def towns_of(data):
    out = []
    for ev, t, depth, a, b, _ in pvmap.walk(data):
        if ev == 'open' and t == pvmap.TOWN:
            p = pvmap.unescape(data[a:b])
            tid = struct.unpack_from('<I', p, 0)[0]
            n = struct.unpack_from('<H', p, 4)[0]
            name = p[6:6 + n].decode('latin-1')
            x, y, z = struct.unpack_from('<HHB', p, 6 + n)
            out.append((tid, name, (x, y, z)))
    return out


def near(a, b, d):
    return max(abs(a[0] - b[0]), abs(a[1] - b[1])) <= d


class Spots:
    def __init__(self, tiles, otb, fc):
        self.raw = tiles
        self.ids = {k: johto_edit.ids_of(t) for k, t in tiles.items()}
        self.otb, self.fc = otb, fc
        self.cache = {}

    def flags(self, i):
        return self.otb.items.get(i, (0, 0, 0))[2]

    def walkable(self, x, y, z):
        k = (x, y, z)
        if k not in self.cache:
            ids, tile = self.ids.get(k), self.raw.get(k)
            # the ground is stored inline or as the first item (group 1 in items.otb)
            self.cache[k] = bool(ids) and self.otb.items.get(ids[0], (0, 0, 0))[1] == 1 and not tile.house_id and not any(
                self.otb.blocks(i) or i in self.fc or i in walkcheck.WATER for i in ids)
        return self.cache[k]

    def outdoors(self, x, y, z):
        for zz in range(z - 1, -1, -1):
            for sx, sy in ([(x, y), (x + 1, y + 1)] if zz == z - 1 else [(x, y)]):
                if self.ids.get((sx, sy, zz)):
                    return False
        return True

    def bare(self, x, y, z):
        """nothing loose on the ground: only always-on-top things (borders) besides it"""
        return all(self.flags(i) & ALWAYS_ON_TOP for i in (self.ids.get((x, y, z)) or [])[1:])

    def door(self, x, y, z):
        return any(i in DOOR_IDS for i in self.ids.get((x, y, z), []))

    def wall(self, x, y, z):
        """a wall facing the street (a hook on its south face), or an automatic door's panel"""
        return any(self.flags(i) & HORIZONTAL or i in SLIDING for i in self.ids.get((x, y, z), []))

    def hook(self, x, y, z):
        """a wall with a hook and nothing hanging on it yet: a hanging thing (a wreath) has the flag too.
        Not an automatic door's panel either: it slides (turns into another item) when someone comes."""
        ids = self.ids.get((x, y, z), [])
        if any(self.flags(i) & HANGABLE or i in SLIDING for i in ids):
            return False
        return any(self.flags(i) & HORIZONTAL for i in ids)

    def open(self, x, y, z):
        return self.walkable(x, y, z) and self.outdoors(x, y, z)

    def spot(self, x, y, z, clearance):
        if not (self.walkable(x, y, z) and self.bare(x, y, z) and self.outdoors(x, y, z)):
            return False
        return all(self.walkable(x + dx, y + dy, z) for dx in range(-clearance, clearance + 1)
                   for dy in range(-clearance, clearance + 1) if dx or dy)

    def pick(self, center, count, near_, far, clearance, spacing, taken=(), avoid=()):
        """`taken`: spots these keep `spacing` from too; `avoid`: spots these are not on or next to"""
        cx, cy, z = center
        cand = []
        for dx in range(-far, far + 1):
            for dy in range(-far, far + 1):
                d = max(abs(dx), abs(dy))
                if d >= near_:
                    cand.append((d * 1000 + (dx * 7919 + dy * 104729) % 997, cx + dx, cy + dy))
        cand.sort()
        out = []
        for _, x, y in cand:
            if len(out) >= count:
                break
            if any(max(abs(x - a), abs(y - b)) < spacing for a, b, _ in list(out) + list(taken)) or \
                    any(max(abs(x - a), abs(y - b)) <= 1 for a, b, _ in avoid):
                continue
            if self.spot(x, y, z, clearance):
                out.append((x, y, z))
        return out


# --------------------------------------------------------------------------------------------------
# Layouts
# --------------------------------------------------------------------------------------------------

def find_doors(s, pos):
    """Public buildings' doorways near the temple, nearest first: [(x, y)] of the doorway's west tile"""
    z = pos[2]
    found = []
    for x in range(pos[0] - REACH, pos[0] + REACH + 1):
        for y in range(pos[1] - REACH, pos[1] + REACH + 1):
            def doorway(a):
                return s.walkable(a, y, z) and not s.outdoors(a, y, z) and s.open(a, y + 1, z)
            if doorway(x) and doorway(x + 1) and not doorway(x - 1) and not doorway(x + 2) \
                    and s.wall(x - 1, y, z) and s.wall(x + 2, y, z):
                found.append((max(abs(x - pos[0]), abs(y - pos[1])), x, y))
    found.sort()
    return [(x, y) for _, x, y in found]


def layout_for(s, pos, entries=()):
    z = pos[2]
    doors, clear = [], []
    for x, y in find_doors(s, pos)[:DOORS]:
        door = {'walls': [], 'floor': [], 'facade': []}
        for wx, step in ((x - 1, -1), (x + 2, 1)):
            # beside the doorway, or past the door's sliding panel
            wall = next((wx + k * step for k in (0, 1) if s.hook(wx + k * step, y, z)), None)
            if wall is not None:
                door['walls'].append((wall, y, z))
        # the rest of the front: every other hook along the wall, out from the door, while it lasts
        for step in (-1, 1):
            wx = x - 1 if step < 0 else x + 2
            while s.hook(wx + step, y, z) and len(door['facade']) < 8:
                if s.hook(wx + 2 * step, y, z) and not any(abs(wx + 2 * step - w[0]) <= 1 for w in door['walls']):
                    door['facade'].append((wx + 2 * step, y, z))
                wx += 2 * step
        # the doorway and two tiles in front of it stay clear
        clear += [(x, y, z), (x + 1, y, z), (x, y + 1, z), (x + 1, y + 1, z), (x, y + 2, z), (x + 1, y + 2, z)]
        for fx in (x - 1, x + 2):
            if s.walkable(fx, y + 1, z) and s.bare(fx, y + 1, z) and s.outdoors(fx, y + 1, z):
                door['floor'].append((fx, y + 1, z))
        if len(door['floor']) == 1:   # one side only would look lopsided
            door['floor'] = []
        doors.append(door)
    used = [p for d in doors for p in d['floor']]

    # the houses' front doors (map-house.xml's entries): the step outside each stays clear
    fronts = []
    for hx, hy, hz in entries:
        if hz != z or max(abs(hx - pos[0]), abs(hy - pos[1])) > REACH + 8:
            continue
        # the door is next to the entry: the street side is the entry, or the tile past the door
        for dx, dy in ((0, -1), (0, 1), (-1, 0), (1, 0)):
            if s.door(hx + dx, hy + dy, z):
                if s.open(hx, hy, z):
                    fronts.append(((hx, hy), (-dx, -dy)))
                elif s.open(hx + 2 * dx, hy + 2 * dy, z):
                    fronts.append(((hx + 2 * dx, hy + 2 * dy), (dx, dy)))
                break
    for out, step in fronts:
        clear += [(out[0], out[1], z), (out[0] + step[0], out[1] + step[1], z)]

    # the square: the most open ground near the temple, not in front of a door or on the temple tile.
    # The big centrepieces (a decorated tree, a statue) stand on two tiles by two, drawn up and left of
    # their tile, so the ring's corners go 3 tiles up-left and 2 down-right of it: a tile's gap all round.
    def box_open(c, lo, hi):
        return all(s.open(c[0] + a, c[1] + b, z) for a in range(lo, hi + 1) for b in range(lo, hi + 1))
    best = None
    for dx in range(-REACH + 4, REACH - 3):
        for dy in range(-REACH + 4, REACH - 3):
            c = (pos[0] + dx, pos[1] + dy, z)
            if near(c, pos, 2) or any(near(c, q, 4) for q in clear + used):
                continue
            for size, (lo, hi) in enumerate([(-3, 2), (-2, 1)]):
                if not box_open(c, lo, hi):
                    continue
                corners = [(c[0] + a, c[1] + b, z) for a in (lo, hi) for b in (lo, hi)]
                if not (s.bare(*c) and s.bare(c[0] - 1, c[1] - 1, z) and all(s.bare(*q) for q in corners)):
                    continue
                roomy = box_open(c, lo - 1, hi + 1)
                key = (size, not roomy, max(abs(dx), abs(dy)), dx, dy)
                if best is None or key < best[0]:
                    best = (key, c, corners)
                break
    center = ring = None
    if best:
        center, ring = best[1], best[2]

    # a prop by each house's front door, a step out into the street and to one side: right beside the
    # door, a tall prop (a tree) is drawn up into the house's wall
    taken = used + ([center] + ring if center else [])
    houses = []
    for out, step in fronts:
        for side in (1, -1):
            q = (out[0] + side * abs(step[1]) + step[0], out[1] + side * abs(step[0]) + step[1], z)
            if s.walkable(*q) and s.bare(*q) and s.outdoors(*q) and ring_joined(s, q) and \
                    q not in clear and not any(near(q, t, 1) for t in taken + houses):
                houses.append(q)
                break
    if not center and not houses and not any(d['floor'] or d['walls'] for d in doors):
        return None
    return {'center': center, 'ring': ring or [], 'doors': doors, 'houses': houses, 'clear': clear}


def ring_joined(s, q):
    """a prop on q leaves the walkable tiles round it joined up (no way through is cut)"""
    x, y, z = q
    ring = [(-1, -1), (0, -1), (1, -1), (1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0)]
    walk = [s.walkable(x + dx, y + dy, z) for dx, dy in ring]
    return sum(walk) >= 5 and (all(walk) or sum(1 for i in range(8) if walk[i] and not walk[i - 1]) <= 1)


def lua_pos(p):
    return '{ x = %d, y = %d, z = %d }' % p


def write_layouts(layouts):
    lines = ['-- Written by scripts/build_holidays.py from the map: run it again after the towns change.',
             '-- Where each town\'s decorations go, by role (Decorations.SETS[...].roles fills them):',
             '-- center: the square\'s centrepiece; ring: the corners around it; doors: a public building\'s',
             '-- doorway, a wall prop each side (walls), a prop each side on the street (floor) and wall props',
             '-- along the rest of its front (facade); houses: beside each house\'s front door, on the street;',
             '-- clear: the doorways and the tiles in front of them, which nothing is put on;',
             '-- santa: where Santa Claus stands while Christmas runs (ChristmasEvent.getSantaSpot).',
             'DecorationLayouts = {']
    for key, (name, lay) in sorted(layouts.items(), key=lambda kv: kv[1][0]):
        lines.append('    [%r] = { -- %s' % (key, name))
        lines[-1] = lines[-1].replace("'", '"')
        if lay['center']:
            lines.append('        center = %s,' % lua_pos(lay['center']))
            lines.append('        ring = { %s },' % ', '.join(lua_pos(p) for p in lay['ring']))
        lines.append('        doors = {')
        for d in lay['doors']:
            lines.append('            { walls = { %s }, floor = { %s }, facade = { %s } },' % (
                ', '.join(lua_pos(p) for p in d['walls']), ', '.join(lua_pos(p) for p in d['floor']),
                ', '.join(lua_pos(p) for p in d['facade'])))
        lines.append('        },')
        lines.append('        houses = { %s },' % ', '.join(lua_pos(p) for p in lay['houses']))
        lines.append('        clear = { %s },' % ', '.join(lua_pos(p) for p in lay['clear']))
        if lay.get('santa'):
            lines.append('        santa = %s,' % lua_pos(lay['santa']))
        lines.append('    },')
    lines.append('}')
    open(LAYOUTS, 'w', encoding='utf-8').write('\n'.join(lines) + '\n')


def floor_spots(lay):
    if not lay:
        return []
    return ([lay['center']] if lay['center'] else []) + lay['ring'] + [p for d in lay['doors'] for p in d['floor']] + \
        lay['houses']


def santa_spot(s, pos, busy, clear):
    """[the tile ChristmasEvent.getSantaSpot picks], or []"""
    for d in range(2, 11):
        for dx in range(-d, d + 1):
            for dy in range(-d, d + 1):
                q = (pos[0] + dx, pos[1] + dy, pos[2])
                if max(abs(dx), abs(dy)) == d and not any(near(q, b, 1) for b in busy + clear) and s.spot(*q, 1):
                    return [q]
    return []


# --------------------------------------------------------------------------------------------------
# Raids
# --------------------------------------------------------------------------------------------------

def section(name, areas, items, kind):
    lines = ['\t<!-- %s -->\n' % name]
    if kind == 'presents':
        for x, y, z in items:
            lines.append('\t\t<itemspawn ref="yes" id="18747" x="%d" y="%d" z="%d" />\n' % (x, y, z))
        for x, y, z in areas[:1]:
            lines.append('\t\t<areaspawn ref="yes" centerx="%d" centery="%d" centerz="%d" radius="4">\n' % (x, y, z))
            lines.append('\t\t\t<monster name="Team Rocket" amount="1"/>\n\t\t</areaspawn>\n')
    elif kind == 'pots':
        for x, y, z in items:
            lines.append('\t\t<itemspawn ref="yes" id="18724" x="%d" y="%d" z="%d" />\n' % (x, y, z))
    else:
        groups = {'rocketbots': [[('Rocket Bot', 2), ('Rocket Bot', 2), ('Rocket Bot', 1)]] * 2 + [[('Evil Rocket Bot', 1)]],
                  'stantler': [[('Runaway Stantler', 2), ('Runaway Stantler', 2), ('Runaway Stantler', 1)]] * 2,
                  'ghosts': [[('Halloween Gastly', 2), ('Halloween Haunter', 2), ('Halloween Gengar', 1)]] * 2}[kind]
        for (x, y, z), monsters in zip(areas, groups):
            lines.append('\t\t<areaspawn ref="yes" centerx="%d" centery="%d" centerz="%d" radius="4">\n' % (x, y, z))
            for m, n in monsters:
                lines.append('\t\t\t<monster name="%s" amount="%d"/>\n' % (m, n))
            lines.append('\t\t</areaspawn>\n')
    return ''.join(lines)


FILES = {'christmasStolenPresent.xml': 'presents', 'christmasRocketBots.xml': 'rocketbots',
         'christmasRunawayStantler.xml': 'stantler', 'halloween.xml': 'ghosts', 'halloweenPot.xml': 'pots'}


# How hard a town's raids are, by where it comes on a trainer's journey: the starting towns and the
# first gyms' get no monsters at all (only the presents and pots to pick up), the middle ones the
# weaker Christmas monsters (Mini Rocket Bots, Stray Stantler, no Team Rocket or Evil Rocket Bot),
# the later ones the lot. A town not listed counts as a middle one.
EARLY = {'Viridian', 'Pewter', 'Littleroot', 'Oldale', 'Petalburg', 'Rustboro', 'Dewford', 'New Bark',
         'Cherrygrove', 'Violet', 'Twinleaf', 'Sandgem', 'Jubilife', 'Oreburgh', 'Nuvema', 'Accumula',
         'Striaton', 'Aspertia', 'Floccesy'}
LATE = {'Saffron', 'Fuchsia', 'Cinnabar', 'Fortree', 'Lilycove', 'Mossdeep', 'Sootopolis', 'Pacifidlog',
        'Olivine', 'Cianwood', 'Mahogany', 'Blackthorn', 'Canalave', 'Celestic', 'Snowpoint', 'Sunyshore',
        'Valor Lakefront', 'Fight Area', 'Survival Area', 'Resort Area', 'Mistralton', 'Icirrus', 'Opelucid',
        'Lacunosa', 'Undella', 'Black', 'Humilau', 'Lentimas'}
AREASPAWN = re.compile(r'\t\t<areaspawn[^>]*>.*?</areaspawn>\n', re.S)


def by_tier(name, body):
    if name in EARLY:
        return AREASPAWN.sub('', body)
    if name in LATE:
        return body
    body = AREASPAWN.sub(lambda m: '' if re.search(r'Evil Rocket Bot|Team Rocket', m.group(0)) else m.group(0), body)
    body = re.sub(r'(?<!Mini )(?<!Evil )Rocket Bot"', 'Mini Rocket Bot"', body)
    return body.replace('Runaway Stantler"', 'Stray Stantler"')


def tiered(text):
    """every town's section of a raid file, as hard as its town's place on the journey"""
    return re.sub(r'(\t<!-- ([^>]*?) -->\n)(.*?)(?=\t<!-- |</raid>)',
                  lambda m: m.group(1) + by_tier(m.group(2), m.group(3)), text, flags=re.S)


def write_raid(fname, body):
    path = os.path.join(RAIDS, fname)
    text = open(path, encoding='utf-8').read()
    text = re.sub(r'\t<!-- every town of Johto, Hoenn, Sinnoh and Unova: scripts/build_holiday\w*\.py writes this part -->\n'
                  r'.*?\t<!-- end of the part scripts/build_holiday\w*\.py writes -->\n', '', text, flags=re.S)
    text = text.replace('every Kanto city', 'every city')
    i = text.rindex('</raid>')
    text = tiered(text[:i] + BEGIN + body + END + text[i:])
    open(path, 'w', encoding='utf-8').write(text)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--dry', action='store_true', help='report only')
    ap.add_argument('--only', help='towns to report on (with --dry)')
    args = ap.parse_args()
    data = open(args.map, 'rb').read()
    towns = towns_of(data)
    if args.only:
        towns = [t for t in towns if t[1] in args.only.split(',')]
    m = REACH + 6
    boxes = {tid: (p[0] - m, p[1] - m, p[0] + m, p[1] + m) for tid, _, p in towns}
    read = johto_edit.read_boxes(data, boxes)
    otb = pvmap.Otb(walkcheck.ITEMS_OTB)
    fc = walkcheck.floor_changes()
    houses_xml = open(os.path.join(ROOT, 'mapper', 'map', 'map-house.xml'), encoding='latin-1').read()
    entries = [(int(m.group(1)), int(m.group(2)), int(m.group(3))) for m in
               re.finditer(r'entryx="(\d+)" entryy="(\d+)" entryz="(\d+)"', houses_xml)]
    bodies = {f: [] for f in FILES}
    layouts, report = {}, []
    for tid, name, pos in sorted(towns, key=lambda t: t[0]):
        if name in NO_DECORATIONS:
            continue
        s = Spots(read[tid], otb, fc)
        lay = layout_for(s, pos, entries)
        if lay:
            layouts[slug(name)] = (name, lay)
        busy = floor_spots(lay)
        clear = lay['clear'] if lay else []
        if not lay:   # Decorations.spotsFor's automatic spots
            for c in range(DECO['clearance'], 0, -1):
                busy += s.pick(pos, DECO['per_town'] - len(busy), DECO['min_distance'], DECO['max_distance'], c,
                               DECO['spacing'], taken=busy)
        report.append('%-18s %-7s doors %d (%d framed)  square %s  houses %2d  props %d' % (
            name, region_of(*pos[:2]), len(lay['doors']) if lay else 0,
            sum(1 for d in lay['doors'] if d['floor']) if lay else 0,
            'yes' if lay and lay['center'] else 'no ', len(lay['houses']) if lay else 0, len(busy)))
        santa = santa_spot(s, pos, busy, clear)
        if lay:
            lay['santa'] = santa[0] if santa else None
        if region_of(*pos[:2]) not in NEW:
            continue
        busy = busy + santa
        avoid = busy + clear
        areas = s.pick(pos, 3, 6, 18, 2, 8, avoid=avoid)
        if len(areas) < 3:   # a boardwalk village: the monsters' areas where the tiles next to them are clear
            areas += s.pick(pos, 3 - len(areas), 6, 18, 1, 8, taken=areas, avoid=avoid)
        items = s.pick(pos, 6, 3, 18, 1, 3, avoid=avoid + areas)
        if not areas:
            report.append('  no room for the raids in %s' % name)
            continue
        for f, kind in FILES.items():
            bodies[f].append(section(name, areas, items[:5] if kind == 'presents' else items, kind))
    print('\n'.join(report))
    print('%d towns, %d with a layout' % (len(report), len(layouts)))
    if args.dry:
        return
    write_layouts(layouts)
    print('wrote', os.path.relpath(LAYOUTS, ROOT))
    for f, parts in bodies.items():
        write_raid(f, ''.join(parts))
        print('wrote', f)


if __name__ == '__main__':
    main()
