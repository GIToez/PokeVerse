#!/usr/bin/env python3
"""Builds Sinnoh's and Unova's towns onto the dev map, as planned in docs/sinnoh-unova-towns.md.

    scripts/mapper/build_region_towns.py --map mapper/map/dev.otbm --out <map.otbm> [--only Twinleaf,Sandgem]

Each town stands in the clearing build_region.py left for it (lawn round the town's spot, the routes
meeting in it). Like Johto's (build_johto.py), its buildings are Kanto's, copied tile for tile with
every floor, their houses and their staff:
  Pokémon Center   Pewter's (big, two floors, its trade machine) in cities, Pallet's (small) in towns
  Poké Mart        Viridian's, where the games have one, anywhere in town on its own
  Gym              Viridian's, at the town's edge (the leaders come later)
  houses           from the Kanto city the town is styled on (TOWNS), rentable like Kanto's
Every building faces south onto a street: its door is joined to the nearest street by a short path
two tiles wide. The routes through the clearing become the town's streets, paved like its Kanto city,
with a square where they meet. The town is added to the town list, its temple in front of its
Pokémon Center's door; Nurse Joy, her Chansey and the Mart's clerk are added to map-spawn.xml and the
houses to map-house.xml (both written beside --out).

Seeded per town, so the same map gives the same towns. Run it on a map without them.
"""
import argparse
import json
import os
import re
import struct
import sys
from collections import deque

import numpy as np
from scipy import ndimage
from skimage.graph import MCP_Geometric

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import autoborder  # noqa: E402
import build_johto as J  # noqa: E402
import johto_edit  # noqa: E402
import johto_towns as T  # noqa: E402
import pvmap  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
DEV = os.path.join(ROOT, 'mapper', 'map')
Z = 7

# The buildings: source box on its ground floor, that floor, the door's first column (doors are two
# wide, below the box unless `walled`) and the staff copied with them (name, x, y on the source map).
PREFABS = {
    'center': {'box': (3299, 289, 3313, 302), 'z': 7, 'door': 7, 'walled': True, 'rent': False,
               'entries': [(7, 14), (8, 14)],
               'npcs': [("Nurse Joy's Chansey", 3306, 296), ('Nurse Joy', 3307, 296)]},
    'small center': dict(J.PREFABS['pokecenter'], rent=False),
    'mart': dict(J.PREFABS['mart'], npcs=[('Mart', 3310, 537)], rent=False),
    'gym': dict(J.PREFABS['gym'], rent=False),
    'house': dict(J.PREFABS['house'], rent=True),
    'cottage': dict(J.PREFABS['cottage'], rent=True),
}
for _name, _spec in T.BUILDINGS.items():
    if _spec.get('rent', True) and _name.split('-')[0] in ('pallet', 'viridian', 'pewter', 'cerulean', 'saffron',
                                                            'celadon', 'fuchsia', 'vermilion', 'cinnabar', 'lavender'):
        PREFABS[_name] = dict({'z': Z, 'walled': True, 'rent': True}, **_spec)

# Each Kanto city's paving and how many houses its kind of town gets.
STYLE = {'pallet': 'dirt', 'viridian': 'gray stone tiles', 'pewter': 'dark cobblestone', 'cerulean': 'cobblestone',
         'celadon': 'gray stone tiles', 'saffron': 'gray stone tiles', 'vermilion': 'gray stone tiles',
         'fuchsia': 'dirt', 'lavender': 'dirt', 'cinnabar': 'dirt'}
HOUSES = {'small': 9, 'city': 24, 'big': 40}     # at most: the gaps fill with player houses
SQUARE = {'small': 4, 'city': 6, 'big': 8}
ROWS = {'small': [0, 1], 'city': [-1, 0, 1], 'big': [-2, -1, 0, 1, 2]}   # the east-west streets, from the square
STREET_EVERY = 19
TREES_NEAR, TREES_FAR = 0.04, 0.10

# The plan's tables: kind of town, whether it has a Mart and a Gym, the Kanto city it copies.
TOWNS = {
    'sinnoh': {
        'Twinleaf Town': ('small', False, False, 'pallet'),
        'Sandgem Town': ('small', True, False, 'pallet'),
        'Jubilife City': ('big', True, False, 'saffron'),
        'Canalave City': ('city', True, True, 'vermilion'),
        'Oreburgh City': ('city', True, True, 'pewter'),
        'Floaroma Town': ('small', True, False, 'pallet'),
        'Eterna City': ('city', True, True, 'celadon'),
        'Hearthome City': ('big', True, True, 'celadon'),
        'Solaceon Town': ('small', True, False, 'lavender'),
        'Veilstone City': ('big', True, True, 'saffron'),
        'Pastoria City': ('city', True, True, 'fuchsia'),
        'Celestic Town': ('small', False, False, 'lavender'),
        'Snowpoint City': ('city', True, True, 'vermilion'),
        'Sunyshore City': ('city', True, True, 'vermilion'),
        'Valor Lakefront': ('small', False, False, 'cerulean'),
        'Fight Area': ('small', False, False, 'vermilion'),
        'Survival Area': ('small', False, False, 'lavender'),
        'Resort Area': ('small', False, False, 'pallet'),
    },
    'unova': {
        'Nuvema Town': ('small', False, False, 'pallet'),
        'Accumula Town': ('small', True, False, 'cerulean'),
        'Striaton City': ('city', True, True, 'celadon'),
        'Nacrene City': ('city', True, True, 'pewter'),
        'Castelia City': ('big', True, True, 'saffron'),
        'Nimbasa City': ('big', True, True, 'celadon'),
        'Driftveil City': ('city', True, True, 'vermilion'),
        'Mistralton City': ('city', True, True, 'pewter'),
        'Icirrus City': ('city', True, True, 'lavender'),
        'Opelucid City': ('city', True, True, 'fuchsia'),
        'Lacunosa Town': ('small', True, False, 'lavender'),
        'Undella Town': ('small', True, False, 'vermilion'),
        'Black City': ('big', True, False, 'saffron'),
        'Aspertia City': ('city', True, True, 'pewter'),
        'Floccesy Town': ('small', True, False, 'pallet'),
        'Virbank City': ('city', True, True, 'vermilion'),
        'Humilau City': ('city', True, True, 'vermilion'),
        'Lentimas Town': ('small', True, False, 'lavender'),
    },
}
OPEN = {'lawn', 'grass', 'snow', 'sand'}   # ground a building may stand on
ROADS = {'dirt'}                  # the routes' ground, which becomes the town's streets
REACH = 7                         # how far below a door its path may run to a street
GAP = 2                           # tiles kept clear round a building


def tile_ids(t):
    return ([t.ground] if t.ground is not None else []) + pvmap.child_item_ids(t.children) if t else []


class Area:
    """One town's ground, read from the map: brushes, what's on each tile, what's above it."""

    def __init__(self, raw, box, B):
        self.box, self.B = box, B
        self.raw = raw
        self.ids = {(x, y): tile_ids(t) for (x, y, z), t in raw.items() if z == Z}
        self.above = {(x + k, y + k) for (x, y, z), t in raw.items() if z < Z for k in range(0, Z - z + 1)}

    def brush(self, p):
        ids = self.ids.get(p)
        b = self.B.by_item.get(ids[0]) if ids else None
        return b.name if b else None

    def plain(self, p):
        """Open ground with nothing on it a building can't replace: grass, tufts, small plants."""
        if self.brush(p) not in OPEN or p in self.above:
            return False
        # nature, and any small thing lying about (a stone, a flower, a tuft) that doesn't block
        return all(i in self.B.border_item_ids or i in NATURE or not (OTB.blocks(i) or i in STEPS)
                   for i in self.ids[p][1:])


NATURE = set()
STEPS = J.floor_down_ids('[a-z]+')      # ramps and stairs: never built over
OTB = pvmap.Otb(os.path.join(ROOT, 'core', 'server', 'data', 'items', 'items.otb'))


def door_front(pf):
    """The tiles in front of a building's door, nearest first, relative to its box: three deep and
    two wide, out from whichever wall the door is in (Kanto's houses open every way)."""
    ex, ey = pf.entries[0]
    w, h = pf.w, pf.h
    if ey >= h - 1:
        (ox, oy), (dx, dy), side = (ex, h), (0, 1), (1, 0)
    elif ey <= 0:
        (ox, oy), (dx, dy), side = (ex, -1), (0, -1), (1, 0)
    elif ex <= 0:
        (ox, oy), (dx, dy), side = (-1, ey), (-1, 0), (0, 1)
    else:
        (ox, oy), (dx, dy), side = (w, ey), (1, 0), (0, 1)
    if ey >= h:       # an entry already outside, below the box (the Centers, the Mart, the Gym)
        ox, oy = ex, h
    return [(ox + dx * i + side[0] * j, oy + dy * i + side[1] * j) for i in range(3) for j in (0, 1)]


def plan(name, spec, area, centre, size, sizes, prefabs, rng, banned=()):
    """Where the town's streets, square and buildings go, Kanto's way (Viridian, Cerulean,
    Vermilion, Lavender): buildings in loose clusters round a square, each on its own island of
    grass, and broad paving winding between them, from the routes in and to every door, widening
    where ways meet. Returns {'streets', 'square', 'buildings', 'paths', 'lawn', 'hub', 'houses'}."""
    kind, mart, gym, style = spec
    cx, cy = centre
    R = max(size * 0.8, 28)
    x0, y0 = int(cx - R) - 4, int(cy - R) - 4
    W = H = int(2 * R) + 9
    Y, X = np.mgrid[y0:y0 + H, x0:x0 + W]
    inside = (X - cx) ** 2 + (Y - cy) ** 2 <= R * R
    ok = np.zeros((H, W), bool)
    road = np.zeros((H, W), bool)
    for (a, b), ids in area.ids.items():
        if 0 <= a - x0 < W and 0 <= b - y0 < H:
            ok[b - y0, a - x0] = area.plain((a, b))
            road[b - y0, a - x0] = area.brush((a, b)) in ROADS
    road &= inside
    ok = (ok | road) & inside

    def noise(scale):
        n = ndimage.gaussian_filter(rng.standard_normal((H, W)), scale, mode='wrap')
        return n / (n.std() + 1e-9)

    # the square: a ragged plaza where the routes meet nearest the town's spot
    rs = [(b, a) for b, a in zip(*np.nonzero(road))]
    if not rs:     # no route comes in (an island's town): the square on open ground nearest its spot
        rs = [(b, a) for b, a in zip(*np.nonzero(ok))]
    hr, hc = min(rs, key=lambda q: (q[1] + x0 - cx) ** 2 + (q[0] + y0 - cy) ** 2)
    hub = (hc + x0, hr + y0)
    dh = np.hypot(X - hub[0], Y - hub[1])
    rp = SQUARE[kind]
    square = (dh + noise(3) * 1.2 < rp) & ok
    # the routes come in as far as the town's edge; inside it their ground goes back to lawn and the
    # town's own streets take over
    L = R * 0.78
    entry = road & (dh > L)
    lawn = road & ~entry & ~square
    taken = np.zeros((H, W), bool)       # buildings
    front = np.zeros((H, W), bool)       # the tiles in front of a door, kept clear
    out = {'buildings': [], 'hub': hub}

    def table(m):
        t = np.zeros((H + 1, W + 1), np.int32)
        t[1:, 1:] = m.cumsum(0).cumsum(1)
        return t

    def count(t, a0, b0, a1, b1):
        a0, b0, a1, b1 = max(a0, 0), max(b0, 0), min(a1, W - 1), min(b1, H - 1)
        if a1 < a0 or b1 < b0:
            return 0
        return int(t[b1 + 1, a1 + 1] - t[b0, a1 + 1] - t[b1 + 1, a0] + t[b0, a0])

    def place(n, score, need=True, gap=GAP):
        w, h = sizes[n]
        fr = door_front(prefabs[n])
        avoid = np.zeros((H, W), bool)
        for bx, by in banned:          # spots a building's door couldn't be joined from on an earlier try
            if 0 <= by - y0 < H and 0 <= bx - x0 < W:
                avoid[max(by - y0 - 6, 0):by - y0 + 6, max(bx - x0 - 6, 0):bx - x0 + 6] = True
        bad = table(~ok | square | front | entry | avoid)
        near = table(taken | front)
        best = None
        body = 0
        for c in range(4, W - w - 4):
            for r in range(4, H - h - 4):
                if count(bad, c, r, c + w - 1, r + h - 1) or count(near, c - gap, r - gap, c + w + gap - 1, r + h + gap - 1):
                    continue
                body += 1
                # in front of the door: open ground three deep and two wide
                if any(count(bad, c + a, r + b, c + a, r + b) or count(near, c + a - 1, r + b - 1, c + a + 1, r + b + 1)
                       for a, b in fr):
                    continue
                v = score(c + x0 + w / 2, r + y0 + h) + rng.random() * 3
                if best is None or v < best[0]:
                    best = (v, c, r)
        if best is None:
            if need:
                raise SystemExit('%s: no room for the %s (open tiles %d of %d, square %d, entry %d, %d spots for its body)'
                                 % (name, n, ok.sum(), inside.sum(), square.sum(), entry.sum(), body))
            if os.environ.get('PV_DEBUG'):
                print('    %s: no room for %s (%d body spots, open %d, entry %d)' % (name, n, body, ok.sum(), entry.sum()))
            return False
        _, c, r = best
        taken[r:r + h, c:c + w] = True
        for a, b in fr:
            front[r + b, c + a] = True
        out['buildings'].append((n, c + x0, r + y0))
        return True

    def dist(x, y):
        return np.hypot(x - hub[0], y - hub[1])

    centre_name = 'small center' if kind == 'small' else 'center'
    place(centre_name, lambda x, y: abs(dist(x, y) - rp - 2))
    if gym:
        place('gym', lambda x, y: -dist(x, y) * 2)
    if mart:
        place('mart', lambda x, y: abs(dist(x, y) - R * 0.4) * 2)
    houses = [h for h in sizes if h.startswith(style + '-') and 'farm' not in h]
    if style == 'pallet' or kind == 'small':
        houses += ['house', 'cottage', 'house', 'cottage']     # Pallet's two small kinds fit where the rest don't
    rng.shuffle(houses)
    built = 0
    for h in houses * 3:
        if built >= HOUSES[kind]:
            break
        # in loose clusters near the square, as Kanto's are
        if place(h, lambda x, y: dist(x, y) * 1.2, need=False, gap=2 + int(rng.random() < 0.4)):
            built += 1
    out['houses'] = built

    # the streets: from each route's end and each door the cheapest way to the paving already laid,
    # round the buildings (each on its island of grass), the routes' first so the doors join them
    island = ndimage.binary_dilation(taken, iterations=1)
    wander = 1 + 0.5 * (noise(4) + 2) / 2
    cost = np.where(ok & ~taken, wander + island * 6, -1.0)    # past a building's grass only where it must
    net = square.copy()
    links = []         # (path tiles, half width)
    starts = []
    lab, k = ndimage.label(entry, np.ones((3, 3)))
    for i in range(1, k + 1):
        rr, cc = np.nonzero(lab == i)
        j = np.argmin(dh[rr, cc])
        starts.append(((rr[j], cc[j]), 3.4, lab == i))
    for n, bx, by in out['buildings']:
        w, h = sizes[n]
        fr = [(by - y0 + b, bx - x0 + a) for a, b in door_front(prefabs[n])]
        for q in fr:
            cost[q] = max(cost[q], 0.5)
        starts.append((fr[-2], 2.2 if n.split('-')[0] in STYLE or n in ('house', 'cottage') else 2.8, None))
        links.append((fr, 0))
    for (r, c), half, own in starts:
        # every way joins what already reaches the square: so the whole town hangs together
        target = net
        if target[r, c]:
            continue
        mcp = MCP_Geometric(cost)
        acc, _ = mcp.find_costs([(r, c)])
        acc = np.where(target, acc, np.inf)
        if not np.isfinite(acc).any():
            print('  %s: a way from %d,%d to the streets is blocked' % (name, c + x0, r + y0))
            continue
        end = np.unravel_index(np.argmin(acc), acc.shape)
        route = mcp.traceback(end)
        links.append((route, half))
        for q in route:
            net[q] = True
        if own is not None:
            net |= own              # the route's own road now reaches the square too
    # broad paving: each way widened by its half width, ragged at the edges, kept off the islands
    paved = square | entry
    line = np.zeros((H, W), bool)
    ragged = noise(5) * 0.7
    for route, half in links:
        for q in route:
            line[q] = True
        m = np.zeros((H, W), bool)
        for q in route:
            m[q] = True
        if half:
            d = ndimage.distance_transform_edt(~m)
            m = d + ragged < half
        paved |= m & ok
    paved &= ~(island & ~front & ~ndimage.binary_dilation(line))    # (a way past the grass stays two wide)
    paved &= ~taken
    # check: every door's front joins the square over paving
    walk = paved | front | square
    lab, _ = ndimage.label(walk, np.ones((3, 3)))
    home = set(np.unique(lab[square & walk])) - {0}
    lost = [(n, bx, by) for n, bx, by in out['buildings']
            if lab[by - y0 + door_front(prefabs[n])[0][1], bx - x0 + door_front(prefabs[n])[0][0]] not in home]
    if lost:
        print('  %s: %d doors not joined to the square: %s' % (name, len(lost), ', '.join(b[0] for b in lost)))
    out['lost'] = lost
    to_set = lambda m: {(c + x0, r + y0) for r, c in zip(*np.nonzero(m))}
    out['streets'] = to_set(paved & ~front)
    out['paths'] = to_set(front & paved | front)
    out['square'] = to_set(square)
    out['lawn'] = to_set(lawn & ~paved)
    # where trees and bushes may grow: the grass between buildings and round the town, off the
    # paving and a tile clear of every wall; the nearer the paving, the fewer
    free = ok & ~paved & ~taken & ~front & ~ndimage.binary_dilation(taken | front, iterations=1)
    near = ndimage.distance_transform_edt(~paved) < 3
    out['trees'] = {(c + x0, r + y0) for r, c in zip(*np.nonzero(free))
                    if rng.random() < (TREES_NEAR if near[r, c] else TREES_FAR)}
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(DEV, 'dev.otbm'))
    ap.add_argument('--out', required=True)
    ap.add_argument('--only', help='comma-separated town names (first word), default all')
    ap.add_argument('--regions', default='sinnoh,unova')
    args = ap.parse_args()
    data = open(args.map, 'rb').read()
    B = autoborder.Brushes()
    for table in (J.BIG_TREES, J.BUSHES, J.TUFTS, J.FERNS, J.FLOWERS, J.STONES):
        NATURE.update(i for i, _ in table)
    NATURE.update(set(B.by_item) | B.border_item_ids)
    NATURE.update(i for i, _ in J.SNOW_STONES)
    NATURE.update(i for i, _ in J.SNOW_TREES)
    NATURE.update((J.SNOW_FIR, J.SNOW_DEAD))
    NATURE.update(J.GRAVEL)
    NATURE.update({6609} | set(range(6999, 7023)))      # snow drifts, snowy stones and dead trees
    houses_xml = {}
    house_src = open(os.path.join(os.path.dirname(args.map), 'map-house.xml'), encoding='latin-1').read()
    for m in re.finditer(r'<house [^>]*/>', house_src):
        a = dict(re.findall(r'(\w+)="([^"]*)"', m.group(0)))
        houses_xml[int(a['houseid'])] = a

    # the towns to build
    todo = []
    for region in args.regions.split(','):
        layout = json.load(open(os.path.join(HERE, 'data', '%s-layout.json' % region)))
        for name, spec in TOWNS[region].items():
            if args.only and name.split()[0] not in args.only.split(','):
                continue
            x, y, size = layout['towns'][name]
            todo.append((name, spec, (x, y), size))

    # one pass: the prefabs' sources (every floor) and each town's ground
    boxes = {}
    for n, p in PREFABS.items():
        x0, y0, x1, y1 = p['box']
        boxes['prefab ' + n] = (x0, y0, x1 + p['z'], y1 + p['z'])
    for name, spec, (x, y), size in todo:
        r = int(max(size * 0.8, 28)) + 10
        boxes[name] = (x - r, y - r, x + r, y + r)
    read = johto_edit.read_boxes(data, boxes)
    keep = {}
    for n in PREFABS:
        keep.update(read['prefab ' + n])
    down_ids = J.floor_down_ids()
    # (build_johto's Prefab strips the Center's own pieces from any building not called 'pokecenter',
    # for Kanto's houses whose box takes in a strip of the Center next door)
    prefabs = {n: J.Prefab('pokecenter' if 'center' in n else n, spec, keep, B, NATURE, houses_xml, down_ids)
               for n, spec in PREFABS.items()}
    # an upper floor's box takes in strips of the next buildings' roofs in Kanto: a tile up there is
    # only the building's own if it stands over the building (as drawn, a tile up-left per floor)
    for pf in prefabs.values():
        for (dx, dy, dz) in list(pf.tiles):
            k = -dz
            ax, ay = dx - k, dy - k
            inner = 0 < ax < pf.w - 1 and 0 < ay < pf.h - 1     # over the building's inside (a roof over its yard too)
            if k > 0 and (ax, ay) not in pf.footprint and (dx, dy) not in pf.footprint and not inner:
                del pf.tiles[(dx, dy, dz)]
    sizes = {n: (p.w, p.h) for n, p in prefabs.items()}

    town_ids = []
    for ev, t, depth, a, b, _ in pvmap.walk(data):
        if t == pvmap.TOWN and ev == 'open':
            town_ids.append(struct.unpack_from('<I', pvmap.unescape(data[a:b]), 0)[0])
    next_town = max(town_ids) + 1
    next_house = max(houses_xml) + 1

    new_tiles, new_towns, new_houses, staff = {}, [], [], []
    for name, spec, centre, size in todo:
        rng = np.random.default_rng(sum(map(ord, name)))
        area = Area(read[name], boxes[name], B)
        # a building whose door can't be joined to the square: a house is left out, a Center, Mart or
        # Gym is put elsewhere (up to three tries)
        banned = []
        for attempt in range(3):
            p = plan(name, spec, area, centre, size, sizes, prefabs, np.random.default_rng(sum(map(ord, name)) + attempt),
                     banned)
            key = [b for b in p['lost'] if b[0] in ('center', 'small center', 'mart', 'gym')]
            if not key:
                break
            banned += [(x + sizes[n][0] // 2, y + sizes[n][1] // 2) for n, x, y in key]
            print('  %s: again, with the %s elsewhere' % (name, ', '.join(b[0] for b in key)))
        gone = [b for b in p['lost'] if b[0] not in ('center', 'small center', 'mart', 'gym')]
        if gone:
            p['buildings'] = [b for b in p['buildings'] if b not in gone]
            p['houses'] -= len(gone)
            print('  %s: %d houses left out (no way to their doors)' % (name, len(gone)))
        paving = STYLE[spec[3]]
        edit = johto_edit.Edit(read[name])

        def pick(br):
            ids, w = zip(*([(i, n) for i, n in br.items if n > 0] or br.items))
            w = np.array(w, float)
            return int(rng.choice(ids, p=w / w.sum()))

        brush = {}
        for q in p['lawn']:
            brush[q] = B['lawn']
        for q in p['streets'] | p['square'] | p['paths']:
            brush[q] = B[paving]
        # buildings: every floor, their houses renumbered, their staff
        footprint = set()
        town_id = next_town
        for n, ox, oy in p['buildings']:
            pf = prefabs[n]
            remap = {}
            for hid in sorted(pf.house_ids):
                remap[hid] = next_house
                next_house += 1
            for (dx, dy, dz), tile in pf.tiles.items():
                k = (ox + dx, oy + dy, Z + dz)
                t = pvmap.RawTile(remap.get(tile.house_id, 0), tile.flags, tile.ground, tile.children)
                edit.copy(k, t)
                if dz == 0:
                    footprint.add((ox + dx, oy + dy))
            for hid, new_id in remap.items():
                src = houses_xml[hid]
                sx, sy = pf.src
                n_tiles = sum(1 for t in pf.tiles.values() if t.house_id == hid)
                new_houses.append({'name': '%s House #%d' % (name, len([h for h in new_houses if h['townid'] == town_id]) + 1),
                                   'houseid': new_id, 'entryx': int(src['entryx']) - sx + ox,
                                   'entryy': int(src['entryy']) - sy + oy, 'entryz': Z, 'rent': 0,
                                   'townid': town_id, 'size': n_tiles})
            for who, dx, dy in pf.npcs:
                staff.append(((ox + dx, oy + dy, Z), [('npc', who, 0, 0)]))
            if n in ('center', 'small center'):
                temple = (ox + pf.door, oy + pf.h + 1, Z)
        new_towns.append((town_id, name.replace(' Town', '').replace(' City', ''), *temple))
        next_town += 1

        # ground: the streets, square and paths paved, borders redone round them
        def br_at(k):
            if k in brush:
                return brush[k]
            ids = edit.get(k + (Z,))
            return B.by_item.get(ids[0]) if ids else None
        ring = {(a + dx, b + dy) for (a, b) in brush for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
        for k in ring:
            if k in footprint:
                continue
            center = br_at(k)
            if center is None:
                continue
            a, b = k
            nb = [None if (a + dx, b + dy) in footprint else br_at((a + dx, b + dy)) for dx, dy in autoborder.NEIGHBOURS]
            border = B.borders_for(center, nb)
            cur = edit.get(k + (Z,)) or [pick(center)]
            g = cur[0] if B.by_item.get(cur[0]) is center else pick(center)
            rest = [i for i in cur[1:] if i not in B.border_item_ids and B.by_item.get(i) is None]
            if k in brush:
                rest = [i for i in rest if i not in NATURE]       # nothing growing on the streets
            edit.set(k + (Z,), [g] + border + rest)
        # trees and bushes on the grass
        for k in p['trees']:
            if k in brush or k in footprint:
                continue
            ids = edit.get(k + (Z,))
            if ids and all(i in B.border_item_ids or i in NATURE for i in ids[1:]) and len(ids) <= 3:
                snowy = B.by_item.get(ids[0]) is B['snow']
                tree = J.SNOW_FIR if snowy else J.pick(rng, J.BIG_TREES if rng.random() < 0.7 else J.BUSHES)
                edit.set(k + (Z,), [i for i in ids if i not in J.TUFT_IDS] + [int(tree)] if hasattr(J, 'TUFT_IDS') else ids + [int(tree)])
        tiles, remove = edit.tiles()
        new_tiles.update(tiles)
        print('%s (town %d): %s, %d houses, temple %s' % (name, town_id, ', '.join(
            '%s at %d,%d' % b for b in p['buildings'] if not b[0].split('-')[0] in STYLE), p['houses'], temple))

    pvmap.write_map(data, args.out, new_tiles, (), towns=new_towns)
    outdir = os.path.dirname(os.path.abspath(args.out))
    add = ['  <house name="%(name)s" houseid="%(houseid)d" entryx="%(entryx)d" entryy="%(entryy)d" entryz="%(entryz)d" '
           'rent="%(rent)d" townid="%(townid)d" size="%(size)d"/>' % h for h in new_houses]
    i = house_src.rindex('</houses>')
    with open(os.path.join(outdir, 'map-house.xml'), 'w', encoding='latin-1', newline='') as f:
        f.write(house_src[:i] + ''.join(a + '\n' for a in add) + house_src[i:])
    spawns = open(os.path.join(os.path.dirname(args.map), 'map-spawn.xml'), encoding='latin-1').read()
    with open(os.path.join(outdir, 'map-spawn.xml'), 'w', encoding='latin-1', newline='') as f:
        f.write(johto_edit.edit_spawns(spawns, lambda *a: False, staff))
    print('%s: %d towns, %d houses, %d staff' % (args.out, len(new_towns), len(new_houses), len(staff)))


if __name__ == '__main__':
    main()
