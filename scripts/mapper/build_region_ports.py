#!/usr/bin/env python3
"""Builds the harbours of Sinnoh's and Unova's port towns onto the dev map, with their captains.

    scripts/mapper/build_region_ports.py --map mapper/map/dev.otbm --out <map.otbm>

Each harbour is one of Kanto's or the Orange Islands', copied tile for tile with every floor (the ship
with its masts and its cabin below deck, the pier, the stairs up from the shore):
  cinnabar   Cinnabar's: a raised pier south from the shore to a big ship (for a shore with the sea south)
  moro       Moro Island's: a stone pier east from the shore to a galleon (for a shore with the sea east)
  kumquat    Kumquat Island's: a wooden pier south off the beach, a galleon at its side
  slateport  Slateport's beach dock: a dark wooden pier south to a small ship
  dewford    Dewford's: a dark wooden pier east off the beach to a small ship
Each port takes the first of its list that fits and no other port has, so no two look alike (the
lists are the closest fits to each town, PV_DEBUG=1 prints them).
The harbour goes where it fits the coast nearest the town: the ship and the pier over open sea, the
stairs on open land, nothing built over. A path paved like the town joins the stairs to its streets.
The captain stands where the copied harbour's captain stands, and players arrive where they arrive
there; the captain is added to map-spawn.xml (written beside --out). The captains' destinations
(every port to every other port) are written by --npcs.
"""
import argparse
import json
import os
import re
import sys

import numpy as np
from scipy import ndimage
from skimage.graph import MCP_Geometric

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import autoborder  # noqa: E402
import build_johto as J  # noqa: E402
import build_region_towns as RT  # noqa: E402
import johto_edit  # noqa: E402
import pvmap  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
DEV = os.path.join(ROOT, 'mapper', 'map')
WATER = set(range(4820, 4826))
Z = 7

# the harbours copied: the deck the captain stands on (z), the box round them, the captain and where
# players arrive
HARBOURS = {
    'cinnabar': {'seed': (3371, 1087, 6), 'box': (3355, 1055, 3392, 1104), 'captain': (3371, 1087, 6),
                 'arrive': (3373, 1087, 6)},
    'moro': {'seed': (4261, 2927, 6), 'box': (4229, 2912, 4272, 2945), 'captain': (4261, 2927, 6),
             'arrive': (4259, 2929, 6)},
    # its pier runs on the ground across the beach, up stairs at the dock: walked onto from the grass
    'kumquat': {'seed': (3466, 1762, 6), 'box': (3446, 1738, 3476, 1778), 'captain': (3466, 1762, 6),
                'arrive': (3466, 1764, 6), 'ground_pier': True, 'approach': [(3457, 1740)]},
    'slateport': {'seed': (658, 1905, 6), 'box': (648, 1883, 672, 1912), 'captain': (658, 1905, 6),
                  'arrive': (662, 1904, 6)},
    'dewford': {'seed': (453, 1992, 6), 'box': (432, 1984, 462, 2004), 'captain': (453, 1992, 6),
                'arrive': (453, 1993, 6)},
}
# the ports: the town, which harbour, the captain's name, how the town's spot is named in travel lists
PORTS = [
    ('Castelia City', 'unova', ['cinnabar'], 'Captain Marina Pell', 'castelia'),
    ('Snowpoint City', 'sinnoh', ['moro'], 'Captain Odette Frost', 'snowpoint'),
    ('Canalave City', 'sinnoh', ['dewford', 'moro'], 'Captain Silas Harrow', 'canalave'),
    ('Fight Area', 'sinnoh', ['slateport', 'kumquat'], 'Captain Barnaby Wake', 'fight area'),
    ('Undella Town', 'unova', ['kumquat', 'slateport', 'moro'], 'Captain Cyrus Holt', 'undella'),
]
# towns on snow: the grass round them (and round their harbour) is snowed over
SNOW_TOWNS = {'Snowpoint City'}
SNOW_RADIUS = 75
PLAZA = 2           # the paved square round the foot of a harbour's stairs (tiles each way)
NATURAL_GROUND = {'grass', 'lawn', 'dirt', 'sand', 'snow'}
SEARCH = 95       # how far from the town's spot the harbour may stand


def brushes_and_nature():
    """The brushes, and every item that is the land's own (grounds, borders, trees, plants, stones)."""
    B = autoborder.Brushes()
    natural = set(B.by_item) | B.border_item_ids
    for table in (J.BIG_TREES, J.BUSHES, J.TUFTS, J.FERNS, J.FLOWERS, J.STONES, J.SNOW_STONES, J.SNOW_TREES):
        natural.update(i for i, _ in table)
    natural.update((J.SNOW_FIR, J.SNOW_DEAD))
    natural.update(J.GRAVEL)
    natural.update({6609} | set(range(6999, 7023)))
    RT.NATURE.update(natural)
    return B, natural


class FloorArea(RT.Area):
    """build_region_towns' Area on any floor (Hoenn's towns stand on z 5 to 7)."""

    def __init__(self, raw, box, B, z=Z):
        self.box, self.B, self.raw = box, B, raw
        self.ids = {(x, y): johto_edit.ids_of(t) for (x, y, zz), t in raw.items() if zz == z}
        self.above = {(x + k, y + k) for (x, y, zz), t in raw.items() if zz < z for k in range(0, z - zz + 1)}


class Town:
    """A town's ground round (tx, ty) for building at its edge: `grid` 'W' open sea, 'L' open land;
    `paved` its streets; `dist` how far each tile is from them, walking (plus a little for the
    distance from the town's spot)."""

    def __init__(self, raw, box, B, style, center, z=Z):
        self.raw, self.box, self.B, self.style, self.z = raw, box, B, style, z
        bx0, by0, bx1, by1 = box
        tx, ty = center
        self.area = area = FloorArea(raw, box, B, z)
        Wd, Hd = bx1 - bx0 + 1, by1 - by0 + 1
        self.size = (Wd, Hd)
        grid = np.full((Hd, Wd), '', dtype='<U1')
        paved = np.zeros((Hd, Wd), bool)
        walk = np.zeros((Hd, Wd), bool)
        self.houses = houses = {(x, y) for (x, y, zz), t in raw.items() if zz == z and t.house_id}
        for (x, y), ids in area.ids.items():
            gx, gy = x - bx0, y - by0
            if not ids or (x, y) in area.above:
                continue
            if ids[0] in WATER and len(ids) == 1:
                grid[gy, gx] = 'W'
            elif area.plain((x, y)) and (x, y) not in houses:
                grid[gy, gx] = 'L'
            open_ground = ids[0] not in WATER and (x, y) not in houses and not any(RT.OTB.blocks(i) for i in ids[1:])
            if open_ground:
                walk[gy, gx] = True
            if style is None:
                # no paving of its own (Hoenn's): any walkable ground that is no open land is a street
                if open_ground and area.brush((x, y)) not in RT.OPEN | {'mountain'} and not RT.OTB.blocks(ids[0]):
                    paved[gy, gx] = True
            elif area.brush((x, y)) == style and (x, y) not in houses:
                paved[gy, gx] = True
        # the town's own paving near its spot
        yy, xx = np.mgrid[0:Hd, 0:Wd]
        near = (xx + bx0 - tx) ** 2 + (yy + by0 - ty) ** 2 <= (SEARCH * 0.7) ** 2
        paved &= near
        # the streets: the big stretches of paving, not a stray paved tile
        lab, n_lab = ndimage.label(paved, structure=np.ones((3, 3)))
        if n_lab:
            sizes = ndimage.sum(paved, lab, range(1, n_lab + 1))
            paved = np.isin(lab, 1 + np.nonzero(sizes >= 60)[0])
        cost = np.where(grid == 'L', 1.0, np.where(paved, 0.6, np.where(walk, 3.0, -1.0)))
        cost[cost < 0] = np.inf
        mcp = MCP_Geometric(np.where(np.isfinite(cost), cost, 1e9))
        dist, _ = mcp.find_costs(list(zip(*np.nonzero(paved))))
        dist[~np.isfinite(cost)] = np.inf
        dist[dist >= 1e8] = np.inf
        dist += np.sqrt((xx + bx0 - tx) ** 2 + (yy + by0 - ty) ** 2) * 0.05
        self.grid, self.paved, self.cost, self.dist = grid, paved, cost, dist

    def pave(self, edit, start, block, natural, square=PLAZA, more=None, seed=0):
        """Paves a path like the town's streets from `start` to the nearest of them (not through
        `block`), and a square `square` tiles each way round `start`; `more` ({(x, y): brush})
        is ground laid already whose borders are redone too. The number of tiles paved; a town with
        no paving of its own (style None) gets none, only `more`'s borders."""
        if self.style is None:
            self.border(edit, dict(more or {}), block, natural, seed)
            return 0
        B, style = self.B, self.style
        bx0, by0, _, _ = self.box
        Wd, Hd = self.size
        grid, paved, houses = self.grid, self.paved, self.houses
        c2 = np.where(np.isfinite(self.cost) & ~block, self.cost, 1e9)
        sx, sy = start[0] - bx0, start[1] - by0
        c2[sy, sx] = 1.0
        mcp2 = MCP_Geometric(c2)
        costs = mcp2.find_costs([(sy, sx)])[0]
        end = min(zip(*np.nonzero(paved)), key=lambda e: costs[e])
        brush = {}
        for gy, gx in mcp2.traceback(end):
            p = (gx + bx0, gy + by0)
            if paved[gy, gx]:
                continue
            for ddx in (0, 1):
                for ddy in (0, 1):
                    q = (p[0] + ddx, p[1] + ddy)
                    gq = (q[1] - by0, q[0] - bx0)
                    if grid[gq] == 'L' and not block[gq] or q == start:
                        brush[q] = B[style]
        for ddx in range(-square, square + 1):
            for ddy in range(-square, square + 1):
                q = (start[0] + ddx, start[1] + ddy)
                gq = (q[1] - by0, q[0] - bx0)
                if 0 <= gq[0] < Hd and 0 <= gq[1] < Wd and grid[gq] == 'L' and not block[gq] and q not in houses:
                    brush[q] = B[style]
        laid = len(brush)
        if more:
            for k, b in more.items():
                brush.setdefault(k, b)
        self.border(edit, brush, block, natural, seed)
        return laid

    def border(self, edit, brush, block, natural, seed):
        """Lays `brush` ({(x, y): brush}) and redoes the borders round it."""
        B, style = self.B, self.style
        bx0, by0, _, _ = self.box
        Wd, Hd = self.size
        rng = np.random.default_rng(seed)

        def pick(br):
            ids, w = zip(*([(i, k) for i, k in br.items if k > 0] or br.items))
            w = np.array(w, float)
            return int(rng.choice(ids, p=w / w.sum()))

        def br_at(k):
            if k in brush:
                return brush[k]
            ids = edit.get(k + (self.z,))
            b = B.by_item.get(ids[0]) if ids else None
            # a pier on the ground keeps its own edges: no wooden borders spill onto the path
            return None if b is not None and b.name.startswith('wooden floor') else b
        ring = {(a + dx, b + dy) for (a, b) in brush for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
        for k in ring:
            gk = (k[1] - by0, k[0] - bx0)
            if not (0 <= gk[0] < Hd and 0 <= gk[1] < Wd) or block[gk] or k in self.houses:
                continue
            center = br_at(k)
            if center is None:
                continue
            a, b = k
            nb = [br_at((a + dx, b + dy)) for dx, dy in autoborder.NEIGHBOURS]
            border = B.borders_for(center, nb)
            cur = edit.get(k + (self.z,)) or [pick(center)]
            g = cur[0] if B.by_item.get(cur[0]) is center else pick(center)
            rest = [i for i in cur[1:] if i not in B.border_item_ids and B.by_item.get(i) is None]
            if style is not None and brush.get(k) is B[style]:
                rest = [i for i in rest if i not in natural]
            edit.set(k + (self.z,), [g] + border + rest)


def floorchange_ids():
    src = open(os.path.join(ROOT, 'core', 'server', 'data', 'items', 'items.xml'), encoding='latin-1').read()
    out = {}
    for m in re.finditer(r'<item (?:id="(\d+)"|fromid="(\d+)" toid="(\d+)")([^/>]*)>\s*((?:<attribute[^>]*/>\s*)*)</item>', src):
        f = re.search(r'floorchange" value="(\w+)', m.group(5))
        if f:
            a, b = int(m.group(1) or m.group(2)), int(m.group(1) or m.group(3))
            for i in range(a, b + 1):
                out[i] = f.group(1)
    return out


class Harbour:
    """A harbour read off the map: its tiles relative to the captain, and what each needs below it."""

    def __init__(self, name, spec, raw, natural, fc, B):
        self.name = name
        sx, sy, sz = spec['seed']
        x0, y0, x1, y1 = spec['box']
        # the deck: every tile on the captain's floor joined to his
        deck, todo = {(sx, sy)}, [(sx, sy)]
        while todo:
            x, y = todo.pop()
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                n = (x + dx, y + dy)
                if n not in deck and x0 <= n[0] <= x1 and y0 <= n[1] <= y1 and raw.get((n[0], n[1], sz)):
                    deck.add(n)
                    todo.append(n)
        foot = {(x + dx, y + dy) for x, y in deck for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
        if spec.get('ground_pier'):
            # the pier on the ground: the wooden floor joined to the deck's footprint
            todo = list(foot)
            while todo:
                x, y = todo.pop()
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    n = (x + dx, y + dy)
                    t = raw.get((n[0], n[1], Z))
                    ids = johto_edit.ids_of(t) if t else []
                    b = B.by_item.get(ids[0]) if ids else None
                    if n not in foot and x0 <= n[0] <= x1 and y0 <= n[1] <= y1 and b is not None and b.name.startswith('wooden floor'):
                        foot.add(n)
                        todo.append(n)
            foot |= {(x + dx, y + dy) for x, y in list(foot) for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
        cx, cy, cz = spec['captain']
        self.origin = (cx, cy)
        self.tiles = {}           # (dx, dy, z): RawTile, copied whole
        self.need = {}            # (dx, dy): 'W' open sea below, 'L' open land below
        self.stairs = []          # (dx, dy): where players come up from the shore
        kind = {}
        for (x, y, z), t in raw.items():
            if (x, y) not in foot or not (x0 <= x <= x1 and y0 <= y <= y1):
                continue
            d = (x - cx, y - cy)
            ids = johto_edit.ids_of(t)
            if z < Z:
                self.tiles[d + (z,)] = t
            elif z == Z and ids:
                b = B.by_item.get(ids[0])
                if ids[0] in WATER:
                    kind[d] = 'W'
                    if len(ids) > 1:
                        self.tiles[d + (z,)] = t
                elif ids[0] in B.border_item_ids:
                    kind[d] = 'B'         # the shore's edge (shallow water): the town's own stays
                elif b is not None and b.name in NATURAL_GROUND:
                    kind[d] = 'N'
                    extra = [i for i in ids[1:] if i not in natural]
                    if extra:
                        self.tiles[d + (z,)] = extra          # the harbour's pieces, onto the town's ground
                else:
                    kind[d] = 'S'
                    self.tiles[d + (z,)] = t
        # the ship and the pier's posts stand in the sea; the rest may be over sea or shore
        covered = {(dx, dy) for (dx, dy, z) in self.tiles if z < Z}
        for d, k in kind.items():
            if k == 'W' and (d + (Z,) in self.tiles or d in covered):
                self.need[d] = 'W'
            else:
                self.need[d] = 'O'
        # where players come up from the shore: off a stairs on the shore, the first open land that way
        for (dx, dy, z), t in self.tiles.items():
            if z != Z:
                continue
            ids = t if isinstance(t, list) else johto_edit.ids_of(t)
            for i in ids:
                step = {'north': (0, 1), 'south': (0, -1), 'west': (1, 0), 'east': (-1, 0)}.get(fc.get(i))
                if not step:
                    continue
                p = (dx, dy)
                for _ in range(4):
                    p = (p[0] + step[0], p[1] + step[1])
                    if kind.get(p) != 'S':
                        break
                if kind.get(p) in ('N', None):
                    self.stairs.append(p)
                    self.need.setdefault(p, 'L')
        for ax, ay in spec.get('approach', ()):
            self.stairs.append((ax - cx, ay - cy))
            self.need[(ax - cx, ay - cy)] = 'L'
        self.captain = (0, 0, cz)
        ax, ay, az = spec['arrive']
        self.arrive = (ax - cx, ay - cy, az)
        self.stairs = sorted(set(self.stairs))
        xs = [d[0] for d in self.need]
        ys = [d[1] for d in self.need]
        self.span = (min(xs), min(ys), max(xs), max(ys))


def snow_over(edit, area, B, brush, houses, block, corner, town, harbour):
    """Snows over the grass round a snowy town and its harbour: the ground becomes snow, its trees snow
    firs, the flowers and tufts go; brush gets the snow tiles so their borders are redone."""
    snow = B['snow']
    rng = np.random.default_rng(7)
    green = {'grass', 'lawn'}
    trees = {i for i, _ in J.BIG_TREES}
    small = {i for t in (J.BUSHES, J.TUFTS, J.FERNS, J.FLOWERS) for i, _ in t}
    for (x, y), ids in area.ids.items():
        if not ids or (x, y) in houses or (x, y) in brush:
            continue
        near = min((x - town[0]) ** 2 + (y - town[1]) ** 2, (x - harbour[0]) ** 2 + (y - harbour[1]) ** 2)
        b = B.by_item.get(ids[0])
        if near > SNOW_RADIUS ** 2 or b is None or b.name not in green:
            continue
        rest = []
        for i in ids[1:]:
            if i in trees:
                rest.append(J.SNOW_FIR)
            elif i in small or i in B.border_item_ids:
                continue
            else:
                rest.append(i)
        ground = [i for i, w in snow.items if w > 0] or [i for i, _ in snow.items]
        edit.set((x, y, Z), [int(rng.choice(ground))] + rest)
        brush[(x, y)] = snow


def place(h, grid, origin, approach_dist):
    """The best spot for harbour h in a town's grid ('W' open sea, 'L' open land, '' neither), as the
    captain's offset in the grid, or None."""
    sea = (grid == 'W').astype(np.int32)
    land = (grid == 'L').astype(np.int32)
    H, W = grid.shape
    x0, y0, x1, y1 = h.span
    best = None
    need_w = [(d, v) for d, v in h.need.items()]
    # every spot where every tile has what it needs below it
    ok = np.ones((H, W), bool)
    for (dx, dy), v in need_w:
        m = sea if v == 'W' else land if v == 'L' else (sea + land)
        shifted = np.zeros((H, W), bool)
        ys0, ys1 = max(0, -dy), min(H, H - dy)
        xs0, xs1 = max(0, -dx), min(W, W - dx)
        shifted[ys0:ys1, xs0:xs1] = m[ys0 + dy:ys1 + dy, xs0 + dx:xs1 + dx] > 0
        ok &= shifted
    for (dx, dy) in h.stairs:
        shifted = np.zeros((H, W), bool)
        ys0, ys1 = max(0, -dy), min(H, H - dy)
        xs0, xs1 = max(0, -dx), min(W, W - dx)
        shifted[ys0:ys1, xs0:xs1] = land[ys0 + dy:ys1 + dy, xs0 + dx:xs1 + dx] > 0
        ok &= shifted
    if os.environ.get('PV_DEBUG'):
        bad = np.zeros((H, W), np.int32)
        for (dx, dy), v in list(h.need.items()):
            m = sea if v == 'W' else land if v == 'L' else (sea + land)
            sh = np.zeros((H, W), bool)
            ys0, ys1 = max(0, -dy), min(H, H - dy)
            xs0, xs1 = max(0, -dx), min(W, W - dx)
            sh[ys0:ys1, xs0:xs1] = m[ys0 + dy:ys1 + dy, xs0 + dx:xs1 + dx] > 0
            bad += ~sh
        print('   %s: fewest misfits %d of %d' % (h.name, bad.min(), len(h.need)))
    for py, px in zip(*np.nonzero(ok)):
        dists = [approach_dist[py + dy, px + dx] for dx, dy in h.stairs
                 if 0 <= py + dy < H and 0 <= px + dx < W]
        if not dists:
            continue
        d = min(dists)
        if not np.isfinite(d):
            continue
        if best is None or d < best[0]:
            best = (d, px, py)
    return best


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(DEV, 'dev.otbm'))
    ap.add_argument('--out', required=True)
    args = ap.parse_args()
    data = open(args.map, 'rb').read()
    B, natural = brushes_and_nature()
    fc = floorchange_ids()

    layouts = {r: json.load(open(os.path.join(HERE, 'data', '%s-layout.json' % r))) for r in ('sinnoh', 'unova')}
    boxes = {'harbour ' + n: s['box'] for n, s in HARBOURS.items()}
    for town, region, _, _, _ in PORTS:
        x, y, _ = layouts[region]['towns'][town]
        boxes[town] = (x - SEARCH - 30, y - SEARCH - 30, x + SEARCH + 30, y + SEARCH + 30)
    cache = os.environ.get('PV_PORTS_CACHE')
    if cache and os.path.exists(cache):
        import pickle
        read = pickle.load(open(cache, 'rb'))
    else:
        read = johto_edit.read_boxes(data, boxes)
        if cache:
            import pickle
            pickle.dump(read, open(cache, 'wb'))
    harbours = {n: Harbour(n, s, read['harbour ' + n], natural, fc, B) for n, s in HARBOURS.items()}
    for n, h in harbours.items():
        print('%s: %d tiles, stairs %s, span %s' % (n, len(h.tiles), h.stairs, h.span))

    new_tiles, staff, report, used = {}, [], {}, set()
    for town, region, which, captain, key in PORTS:
        tx, ty, _ = layouts[region]['towns'][town]
        bx0, by0, bx1, by1 = boxes[town]
        raw = read[town]
        style = RT.STYLE[RT.TOWNS[region][town][3]]
        tw = Town(raw, boxes[town], B, style, (tx, ty))
        grid, dist, area, houses = tw.grid, tw.dist, tw.area, tw.houses
        Wd, Hd = tw.size
        options = [n for n in which if n not in used] or which
        found = []
        for n in options:
            b = place(harbours[n], grid, (tx, ty), dist)
            if b:
                found.append((b[0], n, b[1], b[2]))
        if os.environ.get('PV_DEBUG'):
            print('   %s fits: %s' % (town, ', '.join('%s %.0f' % (f[1], f[0]) for f in sorted(found))))
        if not found:
            print('%s: no spot for a harbour' % town)
            continue
        # the first harbour of the town's list that fits
        found.sort(key=lambda f: options.index(f[1]))
        d, n, px, py = found[0]
        used.add(n)
        h = harbours[n]
        ox, oy = int(px) + bx0, int(py) + by0
        edit = johto_edit.Edit(raw)
        for (dx, dy, z), t in h.tiles.items():
            k = (ox + dx, oy + dy, z)
            if isinstance(t, list):
                cur = edit.get(k)
                edit.set(k, cur[:1] + [i for i in cur[1:] if i not in natural or i in B.border_item_ids] + t)
            else:
                edit.copy(k, pvmap.RawTile(0, t.flags, t.ground, t.children))
        # the path from the stairs to the town's streets, paved like them, with a square at its foot
        start = min(((ox + dx, oy + dy) for dx, dy in h.stairs), key=lambda p: dist[p[1] - by0, p[0] - bx0])
        block = np.zeros((Hd, Wd), bool)
        # the path may run under the pier (as at Cinnabar), not through what the harbour built
        for (dx, dy, z), t in h.tiles.items():
            gx, gy = ox + dx - bx0, oy + dy - by0
            if z == Z and not isinstance(t, list) and 0 <= gx < Wd and 0 <= gy < Hd:
                block[gy, gx] = True
        snow = {}
        if town in SNOW_TOWNS:
            snow_over(edit, area, B, snow, houses, block, (bx0, by0), (tx, ty), (ox, oy))
        path = tw.pave(edit, start, block, natural, more=snow, seed=sum(map(ord, town)))
        tiles, _ = edit.tiles()
        new_tiles.update(tiles)
        cap = (ox + h.captain[0], oy + h.captain[1], h.captain[2])
        arrive = (ox + h.arrive[0], oy + h.arrive[1], h.arrive[2])
        staff.append((cap, [('npc', captain, 0, 0)]))
        report[key] = {'town': town, 'harbour': n, 'captain': captain, 'at': cap, 'arrive': arrive,
                       'stairs': [int(v) for v in start], 'path': path}
        print('%s: %s harbour, captain at %s, arrive %s, stairs %s, path %d tiles' % (
            town, n, cap, arrive, start, path))

    pvmap.write_map(data, args.out, new_tiles, ())
    outdir = os.path.dirname(os.path.abspath(args.out))
    spawns = open(os.path.join(os.path.dirname(args.map), 'map-spawn.xml'), encoding='latin-1').read()
    with open(os.path.join(outdir, 'map-spawn.xml'), 'w', encoding='latin-1', newline='') as f:
        f.write(johto_edit.edit_spawns(spawns, lambda *a: False, staff))
    if os.path.abspath(outdir) != os.path.abspath(os.path.dirname(args.map)):
        import shutil
        shutil.copyfile(os.path.join(os.path.dirname(args.map), 'map-house.xml'), os.path.join(outdir, 'map-house.xml'))
    json.dump(report, open(os.path.join(outdir, 'ports.json'), 'w'), indent=1)


if __name__ == '__main__':
    main()
