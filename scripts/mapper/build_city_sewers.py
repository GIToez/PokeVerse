#!/usr/bin/env python3
"""City sewers for the new regions, built from Kanto's culverts.

    scripts/mapper/build_city_sewers.py [--map mapper/map/dev.otbm] [--out ...] [--spawns ...]
                                        [--only CITY ...] [--dry-run]

Kanto has a culvert under each of its gym cities: a square concrete sewer on two floors (8 and
9), water channels round its edge and walled blocks to hunt round, with ladders between its
floors. Trainers get in by the sewer grates in the town's streets (430: use it to climb down), each
over a ladder up (22832) on the culvert's upper floor. Every walkable gym city of Johto, Hoenn,
Sinnoh and Unova gets one the same way: one of Kanto's culverts copied whole (both floors and the
earth round them), the cities taking Kanto's seven culverts in turn so neighbouring towns don't
share a plan, with a grate in the street over each of its ladders up that lands on open ground. Its
wild Pokemon are the region's own, at levels 3-8, on the spots Kanto's culvert has them; Kanto's
trainers in it are left out.

Where a culvert goes: as near under the town's Centre as nothing already on floors 8 and 9 allows,
with at least two of its ladders up under open, unroofed ground in the town.
"""
import argparse
import os
import pickle
import re
import sys

import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import johto_edit  # noqa: E402
import pvmap  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
DATA = os.path.join(ROOT, 'core', 'server', 'data')

FLOOR = 23336                      # the culverts' concrete floor
FILL = {101, 919} | set(range(5631, 5652))   # solid earth and rock round them
# the edge pieces earth and rock have against other ground (dirt walls, the mountain's boulders)
EDGES = set(range(5631, 5652)) | {873, 874, 877} | set(range(4456, 4480))              # the yard's stone stairway down

# Kanto's culverts: the floor-8 box of each one's concrete floor (scripts/mapper: ground 23336)
TEMPLATES = {
    'Pewter': (3263, 267, 3331, 338),
    'Cerulean': (3845, 275, 3950, 332),
    'Celadon': (3632, 415, 3742, 470),
    'Saffron': (3894, 454, 3993, 514),
    'Viridian': (3273, 527, 3324, 605),
    'Vermilion': (3898, 601, 3995, 673),
    'Fuchsia': (3828, 819, 3919, 879),
}
ORDER = list(TEMPLATES)
# the culvert itself: its floor, its water channels (walls stand on both), the ladders between floors
CULVERT = {FLOOR} | set(range(4820, 4826)) | set(range(22828, 22833))
WALL_ITEMS = set(range(3455, 3484))   # the culverts' stone walls
GRATE, LADDER_UP = 430, 22832      # the street's sewer grate, the ladder up under it
EARTH_ROUND = 10                   # how far the earth round a culvert reaches


def template(data, name):
    """Kanto's culvert `name`: its tiles on floors 8 and 9, relative to the corner of its floor's
    box. Only the culvert's own: a cave or a room next door (Pewter's metro station) is left behind
    and earth laid there instead."""
    x0, y0, x1, y1 = TEMPLATES[name]
    pad = EARTH_ROUND + 12
    box = (x0 - pad, y0 - pad, x1 + pad, y1 + pad)
    raw = johto_edit.read_boxes(data, {'b': box})['b']
    tiles = {k: johto_edit.ids_of(v) for k, v in raw.items()}
    # (floors 8 and 9 are kept as stored, with their flags and the items' own data)
    w, h = box[2] - box[0] + 1, box[3] - box[1] + 1
    gx, gy = x0, y0
    keep = {}
    import autoborder
    borders = autoborder.Brushes().border_item_ids
    otb = pvmap.Otb(os.path.join(DATA, 'items', 'items.otb'))
    for z in (8, 9):
        solid = np.zeros((h, w), bool)
        seed = np.zeros((h, w), bool)
        there = np.zeros((h, w), bool)
        cul = np.zeros((h, w), bool)
        for (x, y, zz), ids in tiles.items():
            if zz != z or not ids:
                continue
            there[y - box[1], x - box[0]] = True
            if ids[0] in FILL:
                solid[y - box[1], x - box[0]] = True
            if ids[0] == FLOOR:
                seed[y - box[1], x - box[0]] = True
            if ids[0] in CULVERT:
                cul[y - box[1], x - box[0]] = True
        # the culvert: what joins its floor (or the shaft under the yard) other than through earth.
        # A small patch of other ground in the earth (stones, rubble) goes with it; a cave next door
        # doesn't, nor its rock: the earth round the culvert is laid afresh, of the culvert's own fill
        lab, _ = ndimage.label(cul, structure=np.ones((3, 3)))
        own = np.isin(lab, np.unique(lab[seed & (lab > 0)])) & (lab > 0)
        # and its outer walls where they stand on the earth beside it: north and west of its floor
        # (walls are drawn on a tile's north and west), with nothing else on them
        nw = np.zeros((h, w), bool)
        nw[:-1, :] |= own[1:, :]
        nw[:, :-1] |= own[:, 1:]
        nw[:-1, :-1] |= own[1:, 1:]
        walls = nw & solid & ~own
        own |= walls
        lab, _ = ndimage.label(there & ~solid & ~own, structure=np.ones((3, 3)))
        near = ndimage.distance_transform_edt(~own) <= EARTH_ROUND
        # (its edge smoothed: no notches where the walls had a bump)
        near = ndimage.binary_closing(near, structure=np.ones((3, 3)), iterations=3, border_value=0) | near
        small = np.zeros((h, w), bool)     # (rooms and rubble next door go: earth there instead)
        ring = ndimage.binary_dilation(own, iterations=3) & there & ~own & ~small
        fills = [tiles[(int(ix) + box[0], int(iy) + box[1], z)][0] for iy, ix in zip(*np.nonzero(ring))]
        # (a culvert with nothing round it on a floor gets nothing round it here either)
        fill = max(set(fills), key=fills.count) if fills else None
        same = np.zeros((h, w), bool)
        for (x, y, zz), ids in tiles.items():
            if zz == z and ids and ids[0] == fill:
                same[y - box[1], x - box[0]] = True
        # earth the culvert's walls close in (the walled blocks) stays as it is; holes in it filled
        out_lab, _ = ndimage.label(~own & ~small)
        edge = np.unique(np.concatenate([out_lab[0], out_lab[-1], out_lab[:, 0], out_lab[:, -1]]))
        enclosed = (out_lab > 0) & ~np.isin(out_lab, edge)
        own_deco = set()       # the stones and marks on the culvert's own earth, and no others
        for iy, ix in zip(*np.nonzero(enclosed & there)):
            own_deco.update(tiles[(int(ix) + box[0], int(iy) + box[1], z)][1:])
        own_deco = {i for i in own_deco - EDGES - borders if not otb.blocks(i)}
        for c in np.unique(out_lab[enclosed]):
            part = out_lab == c
            gs = [tiles[(int(ix) + box[0], int(iy) + box[1], z)][0] for iy, ix in zip(*np.nonzero(part & there))]
            g = max(set(gs), key=gs.count) if gs else fill
            for iy, ix in zip(*np.nonzero(part)):
                x, y = int(ix) + box[0], int(iy) + box[1]
                keep[(x - gx, y - gy, z)] = raw[(x, y, z)] if there[iy, ix] else pvmap.RawTile(0, 0, g, b'')
        for iy, ix in zip(*np.nonzero(own | small)):
            x, y = int(ix) + box[0], int(iy) + box[1]
            t = raw[(x, y, z)]
            if walls[iy, ix]:
                ids = [i for i in tiles[(x, y, z)][1:] if i in WALL_ITEMS]
                t = pvmap.RawTile(0, t.flags, t.ground, b''.join(pvmap.item_node(i) for i in ids))
            keep[(x - gx, y - gy, z)] = t
        # the earth round it: the culvert's own fill, its stones kept but not the edges it had against
        # a cave next door
        if fill is not None:
            for iy, ix in zip(*np.nonzero(near & ~own & ~small & ~enclosed)):
                x, y = int(ix) + box[0], int(iy) + box[1]
                items = [fill]
                if same[iy, ix]:
                    items += [i for i in tiles[(x, y, z)][1:] if i in own_deco]
                keep[(x - gx, y - gy, z)] = pvmap.RawTile(0, 0, fill, b''.join(pvmap.item_node(i) for i in items[1:]))
    return keep, (gx, gy), box



# The walkable gym cities, at their Pokemon Centre (lib/ps/systems/026-guide.lua's map marks)
CITIES = {
    # Johto
    'Violet': ('Johto', (2518, 563, 7)), 'Azalea': ('Johto', (2391, 1038, 7)),
    'Goldenrod': ('Johto', (2286, 726, 7)), 'Ecruteak': ('Johto', (2294, 407, 7)),
    'Olivine': ('Johto', (2113, 497, 7)), 'Mahogany': ('Johto', (2532, 391, 7)),
    'Blackthorn': ('Johto', (2727, 385, 7)),
    # Hoenn (some of its towns stand on a higher floor: the culvert goes under that)
    'Rustboro': ('Hoenn', (256, 1506, 7)), 'Petalburg': ('Hoenn', (396, 1689, 6)),
    'Mauville': ('Hoenn', (777, 1451, 7)), 'Lavaridge': ('Hoenn', (572, 1326, 5)),
    'Fortree': ('Hoenn', (996, 1151, 5)), 'Lilycove': ('Hoenn', (1354, 1313, 6)),
    # Sinnoh
    'Oreburgh': ('Sinnoh', (1052, 3131, 7)), 'Eterna': ('Sinnoh', (1034, 2873, 7)),
    'Hearthome': ('Sinnoh', (1274, 3071, 7)), 'Veilstone': ('Sinnoh', (1580, 2975, 7)),
    'Pastoria': ('Sinnoh', (1345, 3252, 7)), 'Canalave': ('Sinnoh', (675, 3120, 7)),
    'Snowpoint': ('Sinnoh', (1138, 2569, 7)), 'Sunyshore': ('Sinnoh', (1816, 3195, 7)),
    # Unova (Castelia's is the Castelia Sewers of the games)
    'Striaton': ('Unova', (1218, 595, 7)), 'Nacrene': ('Unova', (1077, 635, 7)),
    'Castelia': ('Unova', (761, 765, 7)), 'Nimbasa': ('Unova', (751, 533, 7)),
    'Driftveil': ('Unova', (487, 566, 7)), 'Mistralton': ('Unova', (234, 417, 7)),
    'Icirrus': ('Unova', (489, 249, 7)), 'Opelucid': ('Unova', (716, 290, 7)),
    'Aspertia': ('Unova', (238, 719, 7)), 'Virbank': ('Unova', (407, 765, 7)),
    'Humilau': ('Unova', (1307, 308, 7)),
}

# Kanto's culvert Pokemon, each by its region's own: Rattata and Zubat on the upper floor (an Abra
# now and then), Ekans, Grimer and Zubat below
WILD = {
    'Johto': {'Rattata': ['Rattata', 'Sentret'], 'Zubat': ['Zubat'], 'Abra': ['Abra'],
              'Ekans': ['Koffing', 'Spinarak'], 'Grimer': ['Grimer']},
    'Hoenn': {'Rattata': ['Zigzagoon', 'Poochyena'], 'Zubat': ['Zubat', 'Whismur'], 'Abra': ['Ralts'],
              'Ekans': ['Gulpin', 'Koffing'], 'Grimer': ['Grimer']},
    'Sinnoh': {'Rattata': ['Bidoof', 'Glameow'], 'Zubat': ['Zubat'], 'Abra': ['Abra'],
               'Ekans': ['Stunky', 'Croagunk'], 'Grimer': ['Grimer']},
    'Unova': {'Rattata': ['Patrat', 'Purrloin'], 'Zubat': ['Woobat'], 'Abra': ['Munna'],
              'Ekans': ['Venipede', 'Trubbish'], 'Grimer': ['Trubbish']},
}
LEVELS = (3, 8)
SEARCH = 45                        # how far from under the Centre a culvert's middle may go
MIN_GRATES = 2
# a sewer grate goes in the street, as Kanto's do: on a road, with room all round it; on grass only
# where a town has no road room under it
ROADS = {'dirt', 'light dirt', 'cobblestone', 'dark cobblestone', 'ugly cobblestone',
         'grassy cobblestone', 'stone floor', 'white gravel', 'dry earth', 'gray stone tiles'}
# streets laid in ground with no brush of their own: the modern towns' asphalt and pavement
ROAD_IDS = set(range(11860, 11865))
OPEN_GROUND = ROADS | {'grass', 'lawn', 'jungle grass', 'grass (alternate border)'}


def load_template(data, name, cache):
    path = os.path.join(cache, 'culvert-%s.pickle' % name)
    if os.path.exists(path):
        return pickle.load(open(path, 'rb'))
    keep, g, box = template(data, name)
    src = open(os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml'), encoding='latin-1').read()
    wild = []
    for m in johto_edit.SPAWN_BLOCK.finditer(src):
        cx, cy, cz = int(m[1]), int(m[2]), int(m[3])
        for mm in re.finditer(r'<monster name="([^"]+)" x="(-?\d+)" y="(-?\d+)"', m[4]):
            k = (cx + int(mm[2]) - g[0], cy + int(mm[3]) - g[1], cz)
            if k in keep and k[2] in (8, 9):
                wild.append((k, mm[1]))
    t = (keep, wild)
    pickle.dump(t, open(path, 'wb'))
    return t


def core_of(keep):
    """The culvert proper (its floor, walls, water, and the blocks its walls close in), floor by
    floor; the rest of `keep` is the earth round it, which gives way to anything already there."""
    core = set()
    for z in (8, 9):
        ks = [k for k, t in keep.items() if k[2] == z and t.ground in CULVERT]
        if not ks:
            continue
        x0, y0 = min(k[0] for k in ks), min(k[1] for k in ks)
        m = np.zeros((max(k[1] for k in ks) - y0 + 3, max(k[0] for k in ks) - x0 + 3), bool)
        for k in ks:
            m[k[1] - y0 + 1, k[0] - x0 + 1] = True
        m = ndimage.binary_fill_holes(ndimage.binary_dilation(m, structure=np.ones((3, 3))))
        for iy, ix in zip(*np.nonzero(m)):
            core.add((int(ix) + x0 - 1, int(iy) + y0 - 1, z))
    return core


def place(base, keep, centre, brushes, otb, z0=7, taken=()):
    """Where a culvert goes under a town: (anchor, grates), the anchor being where the corner of
    its floor's box lands, and grates its ladders up that come out on open ground (those get a
    sewer grate in the street). None if it fits nowhere. The town is on floor z0 (Kanto's on 7),
    the culvert on the two below; `taken` has tiles of culverts already laid in this run."""
    cx, cy = centre
    ladders = [(k[0], k[1]) for k, t in keep.items() if k[2] == 8 and LADDER_UP in johto_edit.ids_of(t)]
    floor = np.array([(k[0], k[1]) for k, t in keep.items() if k[2] == 8 and t.ground == FLOOR])
    mx, my = floor.mean(0).round().astype(int)
    ks = np.array([(k[0], k[1]) for k in keep])
    kx0, ky0 = ks.min(0)
    kx1, ky1 = ks.max(0)
    S = SEARCH
    # the anchors tried: (ax, ay) = (cx - mx + dx, cy - my + dy), |dx|, |dy| <= S
    ax0, ay0 = cx - mx - S, cy - my - S
    # the map read round them
    rx0, ry0 = ax0 + kx0 - 2, ay0 + ky0 - 2
    W, H = (2 * S + kx1 - kx0) + 5, (2 * S + ky1 - ky0) + 5
    occ = {z: np.zeros((H, W), bool) for z in (8, 9)}
    ok = np.zeros((H, W), bool)
    road = np.zeros((H, W), bool)
    opened = np.zeros((H, W), bool)
    walk = np.zeros((H, W), bool)
    roof = np.zeros((H, W), bool)
    for x, y, z in taken:
        if z - (z0 - 7) in (8, 9) and 0 <= x - rx0 < W and 0 <= y - ry0 < H:
            occ[z - (z0 - 7)][y - ry0, x - rx0] = True
    # a town on a higher floor stands on solid rock: what's under its ground can't be seen, and the
    # culvert may take its place there
    town = {(x, y) for (x, y, z) in base if z == z0}
    for (x, y, z), t in base.items():
        if not (0 <= x - rx0 < W and 0 <= y - ry0 < H):
            continue
        z -= z0 - 7            # (floors counted as if the town were on 7)
        if z in (8, 9):
            hidden = z0 < 7 and (x - (z - 7), y - (z - 7)) in town and \
                all(i in FILL or i in EDGES for i in johto_edit.ids_of(t))
            if not hidden:
                occ[z][y - ry0, x - rx0] = True
        elif z < 7:
            # a floor above is drawn up and left of where it is: it hides the tile (7 - z) down
            # and right of it, and the one under it
            for k in (0, 7 - z):
                if 0 <= x + k - rx0 < W and 0 <= y + k - ry0 < H:
                    roof[y + k - ry0, x + k - rx0] = True
        elif z == 7:
            ids = johto_edit.ids_of(t)
            if not ids or any(otb.blocks(i) for i in ids):
                continue
            walk[y - ry0, x - rx0] = True
            b = brushes.by_item.get(ids[0])
            bare = len(ids) - 1 == sum(1 for i in ids[1:] if i in brushes.border_item_ids)
            street = ids[0] in ROAD_IDS or (b is not None and b.name in ROADS)
            opened[y - ry0, x - rx0] = street or (b is not None and b.name in OPEN_GROUND)
            ok[y - ry0, x - rx0] = opened[y - ry0, x - rx0] and bare
            road[y - ry0, x - rx0] = street and bare
    if z0 < 7:
        # and only there: anywhere else the floors below are seen from the town's edge
        for z in (8, 9):
            cover = np.zeros((H, W), bool)
            for x, y in town:
                if 0 <= x + (z - 7) - rx0 < W and 0 <= y + (z - 7) - ry0 < H:
                    cover[y + (z - 7) - ry0, x + (z - 7) - rx0] = True
            occ[z] |= ~cover
    # (a tall wall or roof above reaches a tile or two further over the street)
    roof = ndimage.binary_dilation(roof, structure=np.ones((3, 3)), iterations=2)
    walk &= ~roof
    # a grate wants open ground with room all round it: street or grass on every side (no doorway,
    # no courtyard), nothing standing or overhead beside it
    room = ndimage.minimum_filter(walk & opened, size=3, mode='constant')
    # nor a building just below and right of it, whose tall walls and roof are drawn over it
    room &= ndimage.minimum_filter(walk & opened, size=3, mode='constant', origin=-1)
    ok &= room
    road &= room
    # and one a trainer can walk to from the town (not a meadow across the water)
    lab, _ = ndimage.label(walk)
    near = lab[max(0, cy - ry0 - 6):cy - ry0 + 7, max(0, cx - rx0 - 6):cx - rx0 + 7]
    if (near > 0).any():
        reach = np.isin(lab, np.unique(near[near > 0]))
        ok &= reach
        road &= reach
    from scipy.signal import fftconvolve
    n = 2 * S + 1
    hit = np.zeros((n, n), bool)
    for z in (8, 9):
        mask = np.zeros((ky1 - ky0 + 1, kx1 - kx0 + 1))
        for k in core_of(keep):
            if k[2] == z:
                mask[k[1] - ky0, k[0] - kx0] = 1
        c = fftconvolve(occ[z].astype(float), mask[::-1, ::-1], mode='valid')
        # c[i, j]: copied tiles landing on something, anchor (ax0 + j, ay0 + i) (offset 2 for the margin)
        hit |= c[2:2 + n, 2:2 + n] > 0.5
    def counting(grid):
        c = np.zeros((n, n), int)
        for lx, ly in ladders:
            c += grid[2 + ly - ky0:2 + ly - ky0 + n, 2 + lx - kx0:2 + lx - kx0 + n]
        return c
    need = min(MIN_GRATES, len(ladders))
    count = counting(road)
    if not (~hit & (count >= need)).any():
        road = ok
        count = counting(ok)
    good = ~hit & (count >= need)
    d = np.hypot(*np.mgrid[-S:S + 1, -S:S + 1])
    good &= d <= S
    if not good.any():
        return None
    score = np.where(good, d - 4 * count, np.inf)
    i, j = np.unravel_index(np.argmin(score), score.shape)
    ax, ay = ax0 + int(j), ay0 + int(i)
    grates = [(lx, ly) for lx, ly in ladders if road[ay + ly - ry0, ax + lx - rx0]]
    return (ax, ay), grates, ladders


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--out')
    ap.add_argument('--spawns', default=os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml'))
    ap.add_argument('--only', nargs='*')
    ap.add_argument('--seed', type=int, default=7)
    ap.add_argument('--cache', default=os.path.join(ROOT, 'build'))
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    import autoborder
    import zlib
    brushes = autoborder.Brushes()
    otb = pvmap.Otb(os.path.join(DATA, 'items', 'items.otb'))
    data = open(args.map, 'rb').read()
    os.makedirs(args.cache, exist_ok=True)
    templates = {n: load_template(data, n, args.cache) for n in ORDER}
    names = [c for c in CITIES if not args.only or c in args.only]
    boxes = {c: (CITIES[c][1][0] - 170, CITIES[c][1][1] - 170, CITIES[c][1][0] + 170, CITIES[c][1][1] + 170)
             for c in names}
    bases = johto_edit.read_boxes(data, boxes)
    edit = johto_edit.Edit({k: v for b in bases.values() for k, v in b.items()})
    add = []
    taken = set()
    for i, city in enumerate(CITIES):
        if city not in names:
            continue
        region, (cx, cy, z0) = CITIES[city]
        centre = (cx, cy)
        dz = z0 - 7
        # its turn's culvert, or where that doesn't fit, the others, the smallest first
        first = ORDER[i % len(ORDER)]
        at = None
        for tname in [first] + sorted((n for n in ORDER if n != first), key=lambda n: len(templates[n][0])):
            keep, wild = templates[tname]
            at = place(bases[city], keep, centre, brushes, otb, z0, taken)
            if at is not None:
                break
        if at is None:
            print('%-12s no room for a culvert' % city)
            continue
        (gx, gy), grates, ladders = at
        core = core_of(keep)
        for (dx, dy, z), t in keep.items():
            k = (gx + dx, gy + dy, z + dz)
            # the earth round it only where nothing is (or only the rock a raised town stands on)
            if (dx, dy, z) not in core:
                if z0 < 7 and (k[0] - (z - 7), k[1] - (z - 7), z0) not in edit.base:
                    continue           # (seen from the raised town's edge: left as it is)
                if edit.get(k) and not (z0 < 7 and all(i in FILL or i in EDGES for i in edit.get(k))):
                    continue
            edit.copy(k, t)
            taken.add(k)
        # a grate in the street over each ladder up that comes out on open ground; the others go
        for lx, ly in ladders:
            k8 = (gx + lx, gy + ly, 8 + dz)
            if (lx, ly) in grates:
                k7 = (gx + lx, gy + ly, 7 + dz)
                ids = edit.get(k7)
                edit.set(k7, ids + [GRATE])
            else:
                edit.set(k8, [i for i in edit.get(k8) if i != LADDER_UP])
        rng = np.random.default_rng(args.seed + zlib.crc32(city.encode()))
        n = 0
        for (dx, dy, z), kanto in wild:
            pool = WILD[region].get(kanto)
            if not pool:
                continue
            add.append(((gx + dx, gy + dy, z + dz), [('monster', str(rng.choice(pool)), 0, 0,
                                                 int(rng.integers(LEVELS[0], LEVELS[1] + 1)))]))
            n += 1
        print('%-12s %-6s culvert from %-9s at %d,%d; grates %s; %d Pokemon' % (
            city, region, tname, gx, gy, ' '.join('%d,%d' % (gx + a, gy + b) for a, b in grates), n))
    if args.dry_run:
        return
    new, remove = edit.tiles()
    pvmap.write_map(data, args.out or args.map, new, remove)
    src = open(args.spawns, encoding='latin-1').read()
    open(args.spawns, 'w', encoding='latin-1').write(johto_edit.edit_spawns(src, lambda *a: False, add))
    print('wrote', args.out or args.map)


if __name__ == '__main__':
    main()
