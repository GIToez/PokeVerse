#!/usr/bin/env python3
"""Generates a new region's land from its approved concept (docs/sinnoh-unova.md), phase 1.

    scripts/mapper/build_region.py sinnoh --out <folder>/<map>.otbm [--base mapper/map/dev.otbm]
    scripts/mapper/build_region.py unova --out ...

Reads the base map, lays the region into its empty sea and writes the result to --out with the
base's spawn and house files beside it. Anything already in the region's `clear` box (an earlier
build of it) is replaced; nothing else on the map moves or changes. The map grows to MAP_HEIGHT
rows when a region runs past its old bottom row (Sinnoh's southern tip).

The concept (scripts/mapper/data/<region>-concept.png and -layout.json, from region_concept.py)
gives the land, snow, forests, desert, marsh, mountains and lakes, one pixel per tile, and the
towns, routes and bridges in tiles. The ground is built the way Johto's builder does
(build_johto.py, whose helpers it uses), with Kanto's roads (kanto_style.py): RME's ground brushes
and auto-borders, Kanto's decoration, terraced hills reached by ramps from the roads, mountains in
tiers with uneven feet and snowy peaks where the region says, ragged snowfields with snowy hills,
beaches, marsh, desert, lakes, bridges, the secret island, wide dirt roads and a clearing for each
town. Still to come in phase 1: the towns' buildings, the caves, the boats, area names and fences.
"""
import argparse
import json
import os
import shutil
import struct
import sys

import numpy as np
from PIL import Image
from scipy import ndimage
from skimage.graph import MCP_Geometric

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import autoborder  # noqa: E402
import build_johto as J  # noqa: E402
import kanto_style as K  # noqa: E402
import pvmap  # noqa: E402
import region_caves as C  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = J.ROOT
DATA = os.path.join(HERE, 'data')
Z = 7
MAP_HEIGHT = 3742
SEA, LAND, SNOWFIELD, FOREST, DESERT, MARSH, MOUNT, SNOWY_MOUNT, LAKE = range(9)
REGIONS = {
    # snow_peaks: boxes (x1, y1, x2, y2) where mountain peaks are snowy (besides the snowy-mountain
    # class); rock: discs (x, y, r) of bare rock tops (volcanoes); clear: the box an earlier build
    # of the region filled, replaced on a rebuild.
    'sinnoh': dict(seed=31, snow_peaks=[(900, 2399, 1345, 3000)],   # Mt. Coronet round Spear Pillar
                   rock=[(1525, 2550, 220)],                         # Stark Mountain
                   clear=(100, 2330, 2299, 3741),
                   # caves: the layout's landmarks that are caves; passes: the cave under the
                   # mountains on the route between two places
                   caves=['Oreburgh Mine', 'Wayward Cave', 'Iron Island', 'Turnback Cave', 'Victory Road',
                          'Ruin Maniac Cave', 'Solaceon Ruins', 'Ravaged Path', 'Oreburgh Gate'],
                   passes={('Jubilife City', 'Oreburgh City'): 'Oreburgh Gate',
                           ('Jubilife City', 'Floaroma Town'): 'Ravaged Path',
                           ('Eterna City', 'Oreburgh City'): 'Wayward Cave',
                           ('Oreburgh City', 'Hearthome City'): 'Mt. Coronet',
                           ('Eterna City', 'Celestic Town'): 'Mt. Coronet',
                           ('Celestic Town', 'Solaceon Town'): 'Mt. Coronet',
                           ('Eterna City', 'Snowpoint City'): 'Mt. Coronet',
                           ('Veilstone City', 'Valor Lakefront'): 'Ruin Maniac Cave'}),
    # Unova's south coast runs past y 809, where Hoenn's fly barrier had its north side, so the
    # barrier's north side moves down to y 960 (Hoenn's land starts at y 998).
    'unova': dict(seed=37, snow_peaks=[], rock=[], clear=(62, 30, 1420, 958),
                  fence_move=dict(x1=78, x2=1711, old_y=809, new_y=960),
                  caves=['Chargestone Cave', 'Wellspring Cave', 'Seaside Cave', 'Giant Chasm', 'Relic Castle'],
                  passes={('Driftveil City', 'Mistralton City'): 'Chargestone Cave',
                          ('Mistralton City', 'Icirrus City'): 'Twist Mountain',
                          ('Opelucid City', 'Pokemon League'): 'Victory Road',
                          ('Undella Town', 'Lentimas Town'): 'Reversal Mountain',
                          ('Striaton City', 'Nacrene City'): 'Wellspring Cave',
                          ('Humilau City', 'Giant Chasm'): 'Giant Chasm',
                          ('Floccesy Town', 'Virbank City'): 'Floccesy Ranch Pass'}),
}
FLY_BARRIER = J.FLY_BARRIER
LAYOUT = CONCEPT = BOX = REGION = None


def configure(name):
    global LAYOUT, CONCEPT, BOX, REGION
    LAYOUT = json.load(open(os.path.join(DATA, name + '-layout.json')))
    CONCEPT = np.asarray(Image.open(os.path.join(DATA, name + '-concept.png')))
    bx0, by0, bx1, by1 = LAYOUT['box']
    BOX = (bx0, by0, bx1 - 1, by1 - 1)
    REGION = dict(REGIONS[name], name=name)

GRASS, MOUNTAIN, WATER, SAND, DIRT, LAWN, SNOW, CAVE_FLOOR, SWAMP = 1, 2, 3, 4, 5, 6, 11, 10, 13
LAVA, SNOW_ROCK, CAVE_DIRT = 14, 15, 16
BRUSH_OF = {**J.BRUSH_OF, SWAMP: 'walkable swamp', LAVA: 'lava', SNOW_ROCK: 'snowy mountain', CAVE_DIRT: 'cave'}
BEACH_WIDTH = 3        # sand along the sea coast where the beach noise says so
TOWN_CLEAR = 0.55      # a town's clearing radius, in its concept size
PEAK_CORE = 24         # big ranges rise past the tiers this far in from their foot (Mt. Coronet, Stark Mountain)
MOUNT_EDGE = (26, 6)          # mountains' feet wander in and out by big and small waves (tiles): spurs and bays
SNOW_EDGE = (55, 10)          # the snowfields' edge, likewise ragged
DESERT_EDGE = (30, 6)         # the desert's edge
MOUNT_RIM = (4, 10)           # a strip of land, this many tiles plus a wave, between a mountain and the sea
BRIDGE_REACH = 45      # a route crossing water this close to a concept bridge gets the bridge
TIER_WOBBLE = 11      # how far each mountain tier's cliff wanders on its own (tiles)
MEADOW_LOW, MEADOW_RISE = 0.55, 0.12   # mountain tops: grass where noise > rise * tier - low
SUMMIT_HIGH = 5        # the highest summits' tier (Kanto's mountains show few cliff lines)
SUMMIT_LOW = 2.0      # the lowest a range's summits stop (tiers); the highest reach the top
APRON_KEEP = 3.5         # tiles of open ground the rock always leaves between two rises
APRON, APRON_WANDER = 1.8, 4.0  # the rock at a cliff's foot: tiles wide, and how much that wanders
HILL_SCALE, HILL_SHARE = 80, 0.28    # the countryside's hills: about this big, over this much of it
MEADOW_OPEN, CLIFF_TREES = 0.05, 0.28   # open meadows (where the noise is above this); trees in lines along cliffs
BEACH_PATCHY = 0.2        # beaches only where this noise is higher: some shores sand, some not
MOUNT_STEP, PEAK_STEP = 16, 18   # a mountain tier every this many tiles in (broad terraces, not stacked rings)
VALLEY_REACH, VALLEY_HALF = 30, 10   # a mountain town's valley: how far out along its roads, half its width
CRATER = 0.28         # a volcano's crater: its share of the cone's depth
RELIEF = 16           # tiles of depth by which the ranges' relief raises or lowers their upper tiers
LAKE_EDGE = (8, 3)     # lakes' shores wander in and out (tiles), so they aren't perfect ovals
BRIDGE_EXTEND = 18     # a bridge's straight leg runs this far past the concept's ends, onto both banks
# Kanto's bridges (Nugget Bridge, Silence Bridge): a wooden deck one floor up on pillars, railed on
# both sides, Kanto's way: from high bank to high bank. Round each end the bank is raised a floor,
# level with the deck, with cliffs down to the water, and the road climbs onto it by ordinary ramps
# BANK_RAMP tiles back from the river (Nugget Bridge's north end, Silence Bridge's arms).
DECK, DECK_EDGE_N, DECK_EDGE_S = 9067, 434, 435
RAIL_H, RAIL_CORNER, FITTING = 5315, (5318, 5317), 5773
PILLARS = (5322, 5325)        # a pair under each rail every PILLAR_EVERY tiles
PILLAR_EVERY = 6
BANK_REACH = 26               # each end's high bank: about this far round (tiles), its edge wandering
BANK_RAMP = 14                # the road climbs onto it this far back from the deck
WAY_LONGEST = 175          # tiles: a longer way out is left alone (an island cave, Victory Road by the League)
WAY_REACH, WAY_CUT_COST = 130, 14   # a lone cave's way to a road: how far to look; a tile of rise or rock to cut costs this many of open ground
BRIDGE_OVER_LAND = 1          # the deck runs this far over each bank


def plan_hills(f, allowed, walk0, target0, road_d, rng):
    """build_johto.plan_hills over this region's box (its own Field)."""
    hf = J.Field(83, BOX)
    # fewer, bigger hills (Kanto's), then a rough edge so the outline isn't a staircase
    hn = hf.noise(HILL_SCALE) + hf.noise(HILL_SCALE / 3) * 0.35 + hf.noise(HILL_SCALE / 8) * 0.1
    hn = hn - J.local_mean(hn, allowed, J.HILL_REACH)
    hill = allowed & (hn > np.quantile(hn[allowed], 1 - HILL_SHARE))
    hill = J.soften(hill, 3)
    depth = J.distance(hill) - J.distance(~hill) + hf.noise(4) * 1.6 + hf.noise(11) * 1.2
    hill = J.keep_parts((depth > 0) & allowed, J.HILL_SMALLEST * 3)
    height = hill.astype(np.uint8)
    for j in range(2, J.HILL_LEVELS + 1):
        # tiers set in by uneven amounts, so they don't sit inside each other in even rings
        inner = (J.distance(height >= j - 1) > 9 + hf.noise(14) * 10 + hf.noise(5) * 3) & (height == j - 1)
        if not inner.any():
            break
        top = inner & (hn > np.quantile(hn[inner], 0.35))
        height += J.keep_parts(J.soften(top, 2) & inner, J.HILL_SMALLEST // 2)
    ramps = []
    keep = {j: np.zeros_like(allowed) for j in range(J.HILL_LEVELS + 1)}
    landings = np.zeros_like(allowed)
    h, w = allowed.shape
    for j in range(1, J.HILL_LEVELS + 1):
        below = (height == j - 1) & (walk0 if j == 1 else J.distance(height >= j - 1) > 1.5)
        target = target0 if j == 1 else landings.copy()
        for cells in J.components(height >= j):
            plateau = [(iy, ix) for iy, ix in cells if height[iy, ix] == j]
            cands = []
            for iy, ix in plateau:
                for dx, dy in J.RAMPS:
                    px, py = dy, dx
                    if not (2 <= iy < h - 3 and 2 <= ix < w - 3 and 4 <= iy + dy * 4 < h - 4 and 4 <= ix + dx * 4 < w - 4):
                        continue
                    ly, lx = iy - dy, ix - dx
                    if not all(below[ly - dy * k, lx - dx * k] for k in range(3)):
                        continue
                    if not all(height[ly + py * s, lx + px * s] == j - 1 for s in (-1, 1)):
                        continue
                    if not all(height[iy + dy * k + py * s, ix + dx * k + px * s] == j
                               for k in range(3) for s in (-1, 0, 1)):
                        continue
                    if j == 1 and road_d[ly, lx] > J.HILL_RAMP_REACH:
                        continue
                    cands.append((road_d[ly, lx] if j == 1 else rng.random() * 40, (ix, iy), (dx, dy)))
            cands.sort(key=lambda c: c[0])
            want = 1 + len(cells) // J.HILL_RAMP_EVERY
            chosen = []
            for _score, (ix, iy), (dx, dy) in cands:
                if len(chosen) >= want:
                    break
                if any(abs(ix - cx) + abs(iy - cy) < J.HILL_RAMP_GAP for cx, cy in chosen):
                    continue
                lx, ly = ix - dx, iy - dy
                start = (lx - 2 * dx, ly - 2 * dy)
                path = [] if target[start[1], start[0]] else J.footpath(
                    start, target, below, reach=J.HILL_RAMP_REACH + 10 if j == 1 else 200)
                if path is None:
                    continue
                chosen.append((ix, iy))
                ramps.append((lx + f.x0, ly + f.y0, j, (dx, dy)))
                for k in range(3):
                    keep[j - 1][ly - dy * k, lx - dx * k] = True
                for cy, cx in path:
                    keep[j - 1][cy, cx] = True
                for k in range(4):
                    for s in (-1, 0, 1):
                        keep[j][iy + dy * k + dx * s, ix + dx * k + dy * s] = True
                landings[iy + dy, ix + dx] = True
            if not chosen:
                ys, xs = zip(*cells)
                height[ys, xs] = j - 1
    return height, ramps, keep


def plan_mountains(mask, peaks):
    """build_johto.plan_mountains over this region's box."""
    mf = J.Field(101, BOX)
    wobble = mf.noise(18) * J.MOUNT_WOBBLE
    crest = np.clip(1 - np.abs(mf.noise(40)) * 12, 0, 1)
    inner = J.distance(mask)
    # relief: big, slow rises and dips inside the ranges, so a long range isn't one even band and
    # a broad one isn't a flat table: its upper tiers break into separate summits with saddles
    relief = (mf.noise(70) * 0.65 + J.Field(151, BOX).noise(28) * 0.35) * RELIEF
    relief *= np.clip((inner - J.MOUNT_BASE - J.MOUNT_STEP) / J.MOUNT_STEP, 0, 1)
    d = inner + wobble + crest * J.MOUNT_RIDGE * (inner > J.MOUNT_BASE) + relief
    dp = J.distance(peaks & mask) + wobble + relief
    # summits: how high each part of a range may rise, so a broad range has several tops and
    # saddles between them instead of one flat table (ranked, so every range gets the full spread)
    s = mf.noise(55) + J.Field(152, BOX).noise(22) * 0.5
    u = np.zeros(mask.shape)
    if mask.any():
        u[mask] = np.argsort(np.argsort(s[mask])) / max(mask.sum() - 1, 1)
    cap = SUMMIT_LOW + u * (SUMMIT_HIGH + 0.99 - SUMMIT_LOW)
    level = np.zeros(mask.shape, np.uint8)
    prev = mask
    for j in range(1, J.PEAK_LEVELS + 1):
        # each tier wanders on its own, so the cliffs don't run in even rings round the range
        own = J.Field(131 + j, BOX).noise(16) * TIER_WOBBLE * 2
        rise = d + own >= J.MOUNT_BASE + (j - 1) * MOUNT_STEP if j <= J.MOUNT_LEVELS else \
            dp + own >= J.MOUNT_BASE + (j - J.MOUNT_LEVELS - 1) * PEAK_STEP
        tier = J.keep_parts(J.soften(rise & (cap >= j), 1.5) & prev & (J.distance(prev) > 2), 12)
        level += tier
        prev = tier
    return level


LEGS = None   # the bridges' legs measured on the built land (bank_legs), once it is known


def bank_legs(f, land, water):
    """Each concept bridge's leg, on the row through its middle, running from BRIDGE_EXTEND tiles
    before the west bank's ramps to BRIDGE_EXTEND past the east bank's, wherever the built banks
    fall (a river can come out wider than the concept drew it)."""
    wet = lambda x, y: water[y - f.y0, x - f.x0] or not land[y - f.y0, x - f.x0]
    legs = []
    for (x0, y0), (x1, y1) in LAYOUT.get('bridges', []):
        assert abs(x1 - x0) >= abs(y1 - y0), 'only west-east bridges are built so far'
        yc = round((y0 + y1) / 2)
        lo, hi = min(x0, x1), max(x0, x1)
        mid = min((x for x in range(lo, hi + 1) if wet(x, yc)), key=lambda x: abs(x - (lo + hi) / 2))
        rows = range(yc - 3, yc + 5)
        w = min(next(x for x in range(mid, mid - 200, -1) if not wet(x, y)) for y in rows)
        e = max(next(x for x in range(mid, mid + 200) if not wet(x, y)) for y in rows)
        legs.append(((w - BRIDGE_OVER_LAND - BANK_RAMP - BRIDGE_EXTEND, yc),
                     (e + BRIDGE_OVER_LAND + BANK_RAMP + BRIDGE_EXTEND, yc)))
    return legs


def bridge_legs():
    """The bridges as straight, level legs: (west/north end, east/south end)."""
    if LEGS is not None:
        return LEGS
    legs = []
    for (x0, y0), (x1, y1) in LAYOUT.get('bridges', []):
        if abs(x1 - x0) >= abs(y1 - y0):
            y = round((y0 + y1) / 2)
            a, b = min(x0, x1) - BRIDGE_EXTEND, max(x0, x1) + BRIDGE_EXTEND
            legs.append(((a, y), (b, y)))
        else:
            x = round((x0 + x1) / 2)
            a, b = min(y0, y1) - BRIDGE_EXTEND, max(y0, y1) + BRIDGE_EXTEND
            legs.append(((x, a), (x, b)))
    return legs


def kanto_bridges(f, land, water, road, keep_off):
    """Plans each concept bridge, Kanto's way, on its leg's row yc (all legs here run west-east):
    deck rows yc-3 (north rail, no floor) .. yc+4 (south edge, no floor), floor on yc-2..yc+3.
    Where both ends can have a high bank (not in a town), the deck goes one floor up, from bank to
    bank; otherwise it lies level with the road. Returns the raised decks' tiles {(x, y): items}
    for floor 6 and their pillars {(x, y): item}, the level decks' items {(x, y): items} for floor
    7 (None for no floor: a lip over the water), the high banks (a mask) and the road's ramps onto
    them (as plan_hills gives them)."""
    deck, pillars, level, ramps = {}, {}, {}, []
    hill = np.zeros((f.h, f.w), bool)
    Y, X = np.mgrid[f.y0:f.y0 + f.h, f.x0:f.x0 + f.w]
    bank_noise, bank_fine = J.Field(171, BOX).noise(18), J.Field(172, BOX).noise(5)
    for (a, yc), (b, yb) in bridge_legs():
        assert yc == yb, 'only west-east bridges are built so far'
        rows = range(yc - 3, yc + 5)
        wet = lambda x, y: water[y - f.y0, x - f.x0] or not land[y - f.y0, x - f.x0]
        centre = (a + b) / 2
        mid = min((x for x in range(a, b + 1) if wet(x, yc)), key=lambda x: abs(x - centre))
        # the water span under the deck: out from the middle along each row to the banks
        d0 = min(next(x for x in range(mid, a - 150, -1) if not wet(x, y)) + 1 for y in rows) - BRIDGE_OVER_LAND
        d1 = max(next(x for x in range(mid, b + 150) if not wet(x, y)) - 1 for y in rows) + BRIDGE_OVER_LAND
        banks, feet = [], []
        for side, edge in ((-1, d0), (1, d1)):
            foot = edge + side * BANK_RAMP
            cx = edge + side * BANK_RAMP * 0.6
            # an uneven blob round the end: its edge wanders at two scales, like the hills'
            reach = BANK_REACH * (1 + 0.45 * bank_noise) + bank_fine * 3
            bank = (np.hypot(X - cx, (Y - yc) * 1.15) < reach) & ((X - edge) * side > 0)
            # the road climbs onto it at the foot of its ramps: past them the road runs on below,
            # in a cut between the bank's cliffs where the bank reaches on beside it
            bank &= ~(J.grow(road, 1) & ((X - foot) * side >= 0))
            bank &= land & ~water & ~keep_off
            bank = J.keep_parts(bank, 40)
            banks.append(bank)
            feet.append((side, foot))
        raised = all(bank[y - f.y0, edge + side - f.x0] for bank, (side, edge) in zip(banks, ((-1, d0), (1, d1)))
                     for y in rows)
        for x in range(d0, d1 + 1):
            for y in rows:
                k = y - yc
                items = ([None, DECK_EDGE_N, RAIL_H] if k == -3 else [None, DECK_EDGE_S] if k == 4
                         else [DECK, RAIL_H] if k == 3 else [DECK])
                (deck if raised else level)[(x, y)] = items
            if raised and (x - d0) % PILLAR_EVERY in (2, 3):
                for y in (yc - 3, yc + 3):
                    pillars[(x, y)] = PILLARS[(x - d0) % PILLAR_EVERY - 2]
        if not raised:
            print('bridge at row %d: level (an end is in a town)' % yc)
            continue
        for bank, (side, foot) in zip(banks, feet):
            hill |= bank
            for y in range(yc - 6, yc + 8):
                if road[y - f.y0, foot - f.x0] and bank[y - f.y0, foot - side - f.x0]:
                    ramps.append((foot, y, 1, (-side, 0)))
    for x, y in deck:
        hill[y - f.y0, x - f.x0] = False            # the deck runs on over the bank's edge
    # knolls a floor higher on the banks, away from the road and the edges, so they aren't flat tables
    knoll = J.keep_parts(hill & (J.distance(hill) > 6) & ~J.grow(road, 5) & (J.Field(173, BOX).noise(9) > 0.25), 12)
    return deck, pillars, level, hill, knoll, ramps


def route_path(pts, seed):
    """A route's centre line (kanto_style.road_path), crossing each river it meets on a bridge's
    straight, level leg, so the bridge is square and the road meets both of its ends."""
    pts = [tuple(p) for p in pts]
    for a, b in bridge_legs():
        mid = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
        if min(_seg_point(p, q, mid) for p, q in zip(pts, pts[1:])) >= BRIDGE_REACH:
            continue
        # the route's own bends by the river make way for the straight leg
        pts = [pts[0]] + [p for p in pts[1:-1] if _seg_point(a, b, p) >= BRIDGE_REACH] + [pts[-1]]
        best = None
        for i, (p, q) in enumerate(zip(pts, pts[1:])):
            d = _seg_point(p, q, mid)
            if d < BRIDGE_REACH and (best is None or d < best[0]):
                best = (d, i)
        if best is not None:
            i = best[1]
            first, second = (a, b) if np.hypot(a[0] - pts[i][0], a[1] - pts[i][1]) <= \
                np.hypot(b[0] - pts[i][0], b[1] - pts[i][1]) else (b, a)
            pts = pts[:i + 1] + [first, second] + pts[i + 1:]
    out, piece = [], [pts[0]]
    legs = {frozenset(l) for l in bridge_legs()}
    for p, q in zip(pts, pts[1:]):
        if frozenset((p, q)) in legs:
            out += K.road_path(piece, seed + len(out)) if len(piece) > 1 else piece
            piece = [q]
        else:
            piece.append(q)
    out += K.road_path(piece, seed + len(out)) if len(piece) > 1 else piece
    return out


def _seg_point(p, q, m):
    (px, py), (qx, qy), (mx, my) = p, q, m
    dx, dy = qx - px, qy - py
    t = 0 if dx == dy == 0 else max(0, min(1, ((mx - px) * dx + (my - py) * dy) / (dx * dx + dy * dy)))
    return np.hypot(px + t * dx - mx, py + t * dy - my)


def place(p):
    if isinstance(p, str):
        for key in ('towns', 'anime_towns', 'landmarks', 'anime_places'):
            if p in LAYOUT[key]:
                return tuple(LAYOUT[key][p][:2])
        raise KeyError(p)
    return tuple(p)


def set_map_height(path, height):
    """OTBM root header: version u32, width u16, height u16 (at byte 6 after the node start)."""
    with open(path, 'r+b') as fh:
        head = fh.read(16)
        assert head[4:6] == b'\xfe\x00', 'not an OTBM root node'
        version, width, old = struct.unpack_from('<IHH', head, 6)
        if height > old:
            fh.seek(12)
            fh.write(struct.pack('<H', height))
    return old


def build(base, out_path):
    brushes = autoborder.Brushes()
    otb = pvmap.Otb(os.path.join(ROOT, 'core/server/data/items/items.otb'))
    data = open(base, 'rb').read()
    seed = REGION['seed']
    f = J.Field(seed, BOX)
    rng = np.random.default_rng(seed)
    X, Y = f.X, f.Y
    print('reading the base map round %s' % REGION['name'].title())
    existing = pvmap.read_region_raw(None, BOX[0], BOX[1], BOX[2], BOX[3], range(0, 16), data)
    cx1, cy1, cx2, cy2 = REGION['clear']
    remove = {p for p in existing if cx1 <= p[0] <= cx2 and cy1 <= p[1] <= cy2}
    fence = {}
    if 'fence_move' in REGION:
        fm = REGION['fence_move']
        for (x, y, z), t in existing.items():
            if z < Z and FLY_BARRIER in ([t.ground] + pvmap.child_item_ids(t.children)) and (
                    (y == fm['old_y'] and fm['x1'] <= x <= fm['x2'])
                    or (x == fm['x1'] and fm['old_y'] <= y < fm['new_y'])):
                remove.add((x, y, z))
        for x in range(fm['x1'], fm['x2'] + 1):
            for z in range(Z):
                if (x, fm['new_y'], z) not in existing:   # the west side's column already has one
                    fence[(x, fm['new_y'], z)] = pvmap.RawTile(0, 0, FLY_BARRIER, b'')
    existing = {p: t for p, t in existing.items() if p not in remove}
    assert not set(fence) & set(existing), 'the moved fly barrier lands on existing tiles'
    if remove:
        print('replacing %d tiles of an earlier build' % len(remove))
    present = np.zeros((f.h, f.w), bool)
    for (x, y, z) in existing:
        if z == Z:
            present[y - f.y0, x - f.x0] = True
    taken = {(x, y, z) for (x, y, z) in existing}

    # Terrain from the concept, with a finer wobble on its edges.
    cls = CONCEPT
    n1, n2, n3 = f.noise(10), f.noise(8), f.noise(24)

    def wobbly(mask, n, amp=0.35, blur=2):
        return ndimage.gaussian_filter(mask.astype(np.float32), blur) + n * amp > 0.5

    def ragged(mask, edge, salt):
        """The mask's edge moved in and out by up to `big` + `small` tiles; its inside stays whole."""
        big, small = edge
        nf = J.Field(seed + salt, BOX)
        depth = J.distance(mask) - J.distance(~mask)
        return depth + nf.noise(32) * 2.5 * big + nf.noise(9) * 2.5 * small > 0

    land = wobbly(cls > SEA, n1) & ~present & ~J.dilate(present, 41)
    water = ragged(cls == LAKE, LAKE_EDGE, 4) & land
    coast_in = J.distance(land)
    mount = (ragged(np.isin(cls, [MOUNT, SNOWY_MOUNT]), MOUNT_EDGE, 1) & land & ~water
             & (coast_in > MOUNT_RIM[0] + (n3 + 0.5) * MOUNT_RIM[1]))
    snowy_range = J.dilate(cls == SNOWY_MOUNT, 21)
    snow = ragged(cls == SNOWFIELD, SNOW_EDGE, 2) & land & ~water
    # the big ranges' cores rise on as peaks
    peaks = J.erode(mount, 2 * PEAK_CORE + 1) | (snowy_range & J.erode(mount, 21))
    forest = wobbly(cls == FOREST, n3, 0.5) & land & ~mount
    marsh = wobbly(cls == MARSH, n3, 0.5) & land & ~mount
    desert = ragged(cls == DESERT, DESERT_EDGE, 3) & land & ~mount & ~water

    # The secret island (Unova): a round island like a Poké Ball in its lake.
    ball = np.zeros((f.h, f.w), bool)
    if 'secret_island' in LAYOUT:
        bx, by, br = LAYOUT['secret_island']
        ball = f.disc(bx, by, br)
        water &= ~J.dilate(ball, 3)
        water |= f.disc(bx, by, br + 6) & ~ball & land
        mount &= ~f.disc(bx, by, br + 12)
        forest &= ~f.disc(bx, by, br + 6)

    # Towns: a clearing each, kept off the mountains, woods and water.
    town_clear = np.zeros((f.h, f.w), bool)
    towns = dict(LAYOUT['towns'], **LAYOUT['anime_towns'])
    for name, (x, y, size) in towns.items():
        disc = f.disc(x, y, max(size * TOWN_CLEAR, 14), n1, 0.25) & land
        town_clear |= disc
        # a town is all snow or none: snowy if it stands mostly in the snowfield
        if (snow & disc).sum() * 2 > disc.sum():
            snow |= J.grow(disc, 3) & land & ~water
        else:
            snow &= ~J.grow(disc, 3)
    mount &= ~J.grow(town_clear, 6)
    forest &= ~town_clear
    water &= ~town_clear
    marsh &= ~town_clear

    # Roads along the routes, Kanto's: wide dirt, nearly straight legs, ragged edges, over open
    # ground (through mountains they wait for the caves).
    global LEGS
    LEGS = None
    LEGS = bank_legs(f, land & ~present, water)
    road_pts = []
    route_d = np.full((f.h, f.w), 1e9)
    for k, rt in enumerate(LAYOUT['routes']):
        pts = route_path([place(p) for p in rt], 300 + k)
        road_pts.append(pts)
        route_d = np.minimum(route_d, f.seg_dist(pts))
    # a town among mountains opens on a valley along its roads, not a ring of cliffs all round
    vf = J.Field(201, BOX).noise(9)
    for name, (x, y, size) in towns.items():
        near = f.disc(x, y, max(size * TOWN_CLEAR, 14) + VALLEY_REACH)
        mount &= ~(near & (route_d < VALLEY_HALF + vf * 4))
    # Caves (region_caves): under the ranges the routes cross, and the cave landmarks; their mouths'
    # ravines are cut out of the rock, a mound raised over a cave with no rock face near.
    route_names = [[p for p in rt if isinstance(p, str)] for rt in LAYOUT['routes']]
    named = dict(LAYOUT.get('names', {}), **LAYOUT.get('landmarks', {}))
    caves, cave_cut, holes = C.plan(f, mount, land, water, J.grow(town_clear, 4) | ball, road_pts, route_names,
                                    {frozenset(k): v for k, v in REGION.get('passes', {}).items()},
                                    named, REGION.get('caves', []), np.random.default_rng(seed + 5))
    for cave in caves:
        if cave.get('mound'):
            mx, my, mr = cave['mound']
            mount |= f.disc(mx, my, mr, f.noise(4), 0.3) & land & ~water & ~town_clear
    hall = np.zeros((f.h, f.w), bool)
    for x, y in cave_cut:
        if 0 <= x - f.x0 < f.w and 0 <= y - f.y0 < f.h:
            hall[y - f.y0, x - f.x0] = True
    mount &= ~hall
    notch = np.zeros((f.h, f.w), bool)              # short runs of rock a route crosses: cut through
    for x, y in C.NOTCHES:
        if 0 <= x - f.x0 < f.w and 0 <= y - f.y0 < f.h:
            notch[y - f.y0, x - f.x0] = True
    mount &= ~(notch & ~J.grow(hall, 6))
    road = K.road_mask(f, route_d) & land & ~mount & ~water & ~ball
    road_d = J.distance(~road)

    # Bridges where the routes cross the rivers, Kanto's (kanto_bridges), on each road's centre line.
    deck, pillars, level_deck, bridge_hill, bridge_knoll, bridge_ramps = kanto_bridges(f, land & ~present, water, road,
                                                             J.grow(mount | town_clear, 4))
    bridge = np.zeros((f.h, f.w), bool)
    for x, y in list(deck) + list(level_deck):
        bridge[y - f.y0, x - f.x0] = True

    # Beaches and the shore.
    sea = ~land
    coast_d = J.distance(land)
    beach = (land & (coast_d <= BEACH_WIDTH + n3 * 4) & (f.noise(40) > BEACH_PATCHY) & ~mount & ~town_clear & ~snow
             & ~J.dilate(bridge, 7) & ~J.dilate(bridge_hill, 3))

    # Hills: open country away from the roads, towns, coasts and mountains.
    allowed = (land & ~mount & ~water & ~beach & ~marsh & ~J.grow(town_clear, 8) & ~J.grow(road, 5)
               & (coast_d > 10) & ~J.grow(mount, 4) & ~J.grow(water, 4) & ~desert & ~J.grow(ball, 10) & ~J.grow(hall, 8))
    walk0 = land & ~mount & ~water & ~town_clear
    height, ramps, hill_keep = plan_hills(f, allowed & ~J.grow(bridge_hill, 4), walk0, road, road_d, rng)
    height[bridge_hill] = 1
    height[bridge_knoll] = 2
    ramps += bridge_ramps
    hill_keep[1] |= bridge_hill & J.grow(road, 1)    # the road runs on over the high banks
    for x, y, _j, (dx, _dy) in bridge_ramps:
        hill_keep[0][y - f.y0, x - 2 - f.x0:x + 3 - f.x0] = True
    country = height > 0
    mlevel = plan_mountains(mount, peaks)
    print('hills: %s, %d ramps; mountain tiers: %s'
          % (', '.join('%d on floor %d' % ((height >= j).sum(), Z - j) for j in range(1, J.HILL_LEVELS + 1)),
             len(ramps), ', '.join('%d on floor %d' % ((mlevel >= j).sum(), Z - j) for j in range(1, J.PEAK_LEVELS + 1))))

    terrain = np.full((f.h, f.w), WATER, np.uint8)
    terrain[land] = GRASS
    terrain[snow] = SNOW
    terrain[desert] = SAND
    terrain[beach] = SAND
    terrain[marsh & (f.noise(6) > -0.1)] = SWAMP
    terrain[road] = DIRT
    patch = K.patches(f, road_d) & land & ~mount & ~water & ~snow & ~beach & ~town_clear & ~marsh & ~country
    terrain[patch] = DIRT
    terrain[town_clear & ~road & ~snow] = LAWN
    terrain[water] = WATER
    if ball.any():
        dx, dy = X - bx, Y - by
        rr = np.hypot(dx, dy)
        top = ball & (dy < 0)
        terrain[top] = GRASS
        terrain[ball & (dy >= 0)] = SNOW
        terrain[ball & ((np.abs(dy) <= max(2, br * 0.09)) | (rr <= br * 0.32))] = CAVE_FLOOR
        terrain[ball & (rr <= br * 0.2)] = SNOW
    hill_ground = terrain.copy()
    terrain[mount | country] = MOUNTAIN
    terrain[hall] = CAVE_DIRT                       # the caves' ravines, open to the sky: the caves' own dirt
    # snow on the snowfields, the snowy ranges and the region's snowy peaks; volcanoes bare rock
    boxes = np.zeros((f.h, f.w), bool)
    for x1, y1, x2, y2 in REGION['snow_peaks']:
        boxes |= (X >= x1) & (X <= x2) & (Y >= y1) & (Y <= y2)
    peak_snow = snowy_range | ragged(boxes, SNOW_EDGE, 5)
    # snowy ranges are white from their second tier up; other snowy peaks from the fourth
    snowy = J.grow(snow, 20) | ((mlevel >= 2) & snowy_range) | ((mlevel >= J.MOUNT_LEVELS) & peak_snow)
    rock = np.zeros((f.h, f.w), bool)
    lava = np.zeros((f.h, f.w), bool)
    for x, y, r in REGION['rock']:
        disc = f.disc(x, y, r)
        rock |= disc
        # a volcano: one cone rising from the range's edge to a rim round a crater, lava in it
        cone = mount & disc
        if cone.any():
            inside = J.distance(cone)
            top = inside.max()
            cy, cx = np.unravel_index(np.argmax(inside), inside.shape)
            vfn = J.Field(211, BOX).noise(8)
            rise = np.clip(inside / top + vfn * 0.06, 0, 1) ** 0.75
            lvl = np.where(cone, 1 + np.floor(rise * (J.PEAK_LEVELS - 1)), 0).astype(np.uint8)
            dc = np.hypot(np.arange(f.w)[None, :] - cx, np.arange(f.h)[:, None] - cy) + vfn * 3
            crater = cone & (dc < top * CRATER)
            lvl[crater] = J.PEAK_LEVELS - 3
            lava |= cone & (dc < top * CRATER * 0.55)
            mlevel = np.where(cone, lvl, mlevel)
    mf = J.Field(103, BOX)
    # Kanto's mountains are mostly green on top: grass on the lower tiers, more bare rock higher up
    meadow = mf.noise(22) + mf.noise(6) * 0.3 > MEADOW_RISE * mlevel - MEADOW_LOW
    surface = np.where(snowy & ~rock, SNOW, np.where(meadow & ~rock, GRASS, CAVE_FLOOR))
    hill_ground[mlevel > 0] = surface[mlevel > 0]
    hill_ground[lava & (mlevel > 0)] = LAVA
    level = height + mlevel
    # Kanto's cliffs are thick: a band of rock a few tiles wide at the foot of every rise, on each
    # floor (the lower floor's rock shows past the upper floor's edge), not a one-tile outline
    # its width wanders a lot along the cliff: here a sheer drop, there a broad rocky slope
    # (below zero: no band at all), and on snow the rock is snowy
    apron_w = (APRON + J.Field(181, BOX).noise(16) * APRON_WANDER + J.Field(183, BOX).noise(5) * 1.3
               + J.Field(182, BOX).noise(2.5) * 0.9)
    # (the rock is solid, like Kanto's: it never narrows a way between two rises below a few
    # tiles, and keeps off the routes, the ramps and the caves' ravines)
    no_apron = (road_d < 1.5) | (route_d < 3.5) | water | town_clear | hill_keep[0] | J.grow(hall, 2)
    for j in range(int(level.max())):
        rise_d = J.distance(~(level > j))
        wide_w = apron_w * (1 if j == 0 else 0.85)
        room = ndimage.maximum_filter(np.where(level == j, rise_d, 0), size=13)
        apron = (level == j) & (rise_d <= wide_w) & (room - np.maximum(wide_w, 0) >= APRON_KEEP) & ~no_apron
        under = terrain if j == 0 else hill_ground
        under[apron] = np.where(under[apron] == SNOW, SNOW_ROCK, MOUNTAIN)

    # every cave's ravine opens onto the road network: a lone cave's ravine (a route runs through
    # the passes) gets a way on to the nearest road, a ravine of the same dirt through any rise or
    # rock in between and a clear lane (no trees) over open ground
    clear_way = np.zeros((f.h, f.w), bool)
    _d, (ny, nx) = ndimage.distance_transform_edt(~road, return_indices=True)
    lone = {(c['mouths'][0][0], c['mouths'][0][1]) for c in caves if len(c['mouths']) == 1}
    open_level = (level == 0) & ~np.isin(terrain, [MOUNTAIN, WATER, SNOW_ROCK, LAVA])
    for (x, y), fc in holes.items():
        if (x, y) not in lone:
            continue
        # from the ravine's open end (lone caves' ravines run straight out the way the stairs face),
        # on out that way a few tiles, then to a road the cheapest way: over open ground where it
        # can, through a rise or rock only where it must (a ravine of the cave's dirt there)
        dy_ = 1 if fc == 'south' else -1
        ex_, ey_ = x, y + dy_ * (C.MOUTH_IN + 1)
        lx_, ly_ = ex_, ey_ + dy_ * 4
        wx0, wy0 = max(lx_ - WAY_REACH - f.x0, 0), max(ly_ - WAY_REACH - f.y0, 0)
        wx1, wy1 = min(lx_ + WAY_REACH - f.x0, f.w - 1), min(ly_ + WAY_REACH - f.y0, f.h - 1)
        win = (slice(wy0, wy1 + 1), slice(wx0, wx1 + 1))
        # (cutting costs more or less from place to place, so a way through rock wanders like a gully)
        gully = np.abs(J.Field(301 + x, BOX).noise(9))[win]
        cost = np.where(open_level[win], 1.0, WAY_CUT_COST * (0.4 + gully * 6))
        cost[water[win] | present[win]] = np.inf
        if not road[win].any() or not (0 <= ly_ - f.y0 - wy0 < cost.shape[0]):
            print('  the ravine at %d,%d: no road near' % (x, y))
            continue
        mcp = MCP_Geometric(np.where(np.isfinite(cost), cost, -1))
        acc, _tb = mcp.find_costs([(ly_ - f.y0 - wy0, lx_ - f.x0 - wx0)])
        acc = np.where(road[win], acc, np.inf)
        if not np.isfinite(acc).any():
            print('  the ravine at %d,%d: no way on to a road' % (x, y))
            continue
        end = np.unravel_index(np.argmin(acc), acc.shape)
        route = mcp.traceback(end)
        n = len(route)
        if n > WAY_LONGEST:            # (an island's cave, or one far off: reached some other way)
            print('  the ravine at %d,%d: no way on to a road (%d tiles, cost %d)' % (x, y, n, acc.min()))
            continue
        bend = [(ex_, ey_)] + [(c + wx0 + f.x0, r + wy0 + f.y0) for r, c in route[::3]] + \
               [(route[-1][1] + wx0 + f.x0, route[-1][0] + wy0 + f.y0)]
        way = f.seg_dist(bend) < 2.6 + np.abs(f.noise(6)) * 2
        way &= ~present & ~water
        cut_ = way & ~open_level & ~road
        level[cut_] = 0
        height[cut_] = 0
        mlevel[cut_] = 0
        country[cut_] = False
        mount[cut_] = False
        terrain[cut_] = CAVE_DIRT
        hall |= cut_
        clear_way |= way
        ramps = [r for r in ramps if not way[r[1] - f.y0, r[0] - f.x0]]
        cave_cut.update((int(ix + f.x0), int(iy + f.y0)) for iy, ix in np.argwhere(cut_))
        print('  the ravine at %d,%d: a way of %d tiles on to the road (%d cut)' % (x, y, n, cut_.sum()))
    ramp_feet = {(x, y, Z + 1 - j): J.RAMPS[d] for x, y, j, d in ramps}
    ramp_tails = {}
    for x, y, j, (dx, dy) in ramps:
        z, tx, ty = Z + 1 - j, x - dx, y - dy
        if level[ty - f.y0, tx - f.x0] == level[y - f.y0, x - f.x0] and (tx, ty, z) not in ramp_feet:
            ramp_tails[(tx, ty, z)] = ramp_feet[(x, y, z)] + 1
    stair_landing = set()
    for x, y, j, (dx, dy) in ramps:
        if j == 1:
            stair_landing |= {(x, y), (x - dx, y - dy)}
    stair_landing |= {(x, y) for x, y in cave_cut}  # the ravines stay their full width

    # Floor 7: ground and decoration.
    wf = J.Field(97, BOX)
    canopy, stand, glade = wf.noise(16), wf.noise(40), wf.noise(9)
    groves, tufty, flowery = f.noise(20), f.noise(8), f.noise(10)
    far = J.distance(~(forest | mount | water))
    cliff_foot = J.dilate(mount | country, 5) & ~(mount | country)
    open_groves = groves + 0.15 * np.clip((far - 12) / 12.0, 0, 1)
    # the open country in patches, Kanto's way: open meadows with hardly a tree, groves and tree
    # lines along the cliffs between them, instead of the same scatter everywhere
    meadows = J.Field(191, BOX).noise(26) + J.Field(192, BOX).noise(9) * 0.3
    woody = {i for i, _w in J.CONIFERS + J.BROADLEAF + J.BUSHES + J.UNDERGROWTH}

    def cluster(rng_, iy, ix, deco, by_cliff):
        if forest[iy, ix]:
            return deco
        if by_cliff and not deco and rng_.random() < CLIFF_TREES:
            return [J.pick(rng_, J.BROADLEAF if rng_.random() < 0.6 else J.CONIFERS)]
        if deco and deco[0] in woody and meadows[iy, ix] > MEADOW_OPEN and rng_.random() < 0.9:
            return [J.pick(rng_, J.TUFTS)] if rng_.random() < 0.5 else []
        return deco

    tiles = {}
    for iy, ix in np.argwhere(~present):
        x, y = ix + f.x0, iy + f.y0
        c = int(terrain[iy, ix])
        brush = brushes[BRUSH_OF[c]]
        ground = J.pick(rng, [(i, w) for i, w in brush.items if w > 0])
        deco = []
        r = rng.random()
        if c == GRASS and not road_d[iy, ix] < 1 and not hill_keep[0][iy, ix]:
            deco = cluster(rng, iy, ix, J.wild_deco(rng, r, forest[iy, ix], road_d[iy, ix], canopy[iy, ix],
                                                     stand[iy, ix], glade[iy, ix], open_groves[iy, ix],
                                                     tufty[iy, ix], flowery[iy, ix]), cliff_foot[iy, ix])
            if not deco and cliff_foot[iy, ix] and rng.random() < K.CLIFF_STONES:
                deco = [J.pick(rng, J.STONES)]
        elif c == LAWN and r < 0.3:
            deco = [J.pick(rng, J.TUFTS)]
        elif c == SNOW and road_d[iy, ix] > 3:
            deco = J.silver_deco(rng, r, J.SNOW, False, False, groves[iy, ix])
        elif c == MOUNTAIN and r < 0.05:
            deco = [J.pick(rng, J.STONES)]
        elif c == DIRT and r < 0.06:
            deco = [int(rng.choice(J.GRAVEL))]
        elif c == SWAMP and r < 0.04:
            deco = [J.pick(rng, J.TUFTS)]
        elif c == SAND and desert[iy, ix] and r < 0.025:
            deco = [J.pick(rng, J.STONES)]
        elif c == GRASS and ball[iy, ix] and r < 0.5:
            deco = [J.pick(rng, J.FLOWERS)]
        if bridge[iy, ix]:     # in the deck's shade: its pillars, nothing growing
            deco = [pillars[(x, y)]] if (x, y) in pillars else []
        if (x, y) in level_deck:                   # a level deck: its planks, or its lip over the water
            first, *more = level_deck[(x, y)]
            if first is not None:
                ground, deco = first, []
            deco = deco + more
        if c == CAVE_DIRT:
            deco = [J.pick(rng, [(i, 1) for i in C.PEBBLES])] if r < 0.03 else []
        if clear_way[iy, ix] and c != CAVE_DIRT:
            deco = [i for i in deco if i not in woody]
        if (x, y) in holes:
            ground, deco = C.HOLE, []
        tiles[(x, y)] = [ground, deco]
    for (hx, hy) in holes:                          # the hole's dirt ring, as at Kanto's
        for (dx, dy), item in C.HOLE_RING.items():
            if (hx + dx, hy + dy) in tiles:
                tiles[(hx + dx, hy + dy)][1] = [item]
    for (x, y, z), ramp in list(ramp_feet.items()) + list(ramp_tails.items()):
        if z == Z and (x, y) in tiles:
            tiles[(x, y)] = [tiles[(x, y)][0], [ramp]]

    def existing_brush(x, y):
        t = existing.get((x, y, Z))
        if t is None:
            return None
        ids = ([t.ground] if t.ground is not None else []) + pvmap.child_item_ids(t.children)
        return brushes.by_item.get(ids[0]) if ids else None

    def brush_at(x, y):
        if (x, y) in tiles:
            return brushes.by_item.get(tiles[(x, y)][0])
        return existing_brush(x, y)

    mountain = brushes['mountain']
    new_tiles = {}
    for (x, y), (ground, deco) in tiles.items():
        center = brushes.by_item.get(ground)
        border = []
        if center is not None:
            nb = [brush_at(x + dx, y + dy) for dx, dy in autoborder.NEIGHBOURS]
            optional = center is not mountain and mountain in nb and (x, y) not in stair_landing
            border = brushes.borders_for(center, nb, optional=optional)
        children = b''.join(pvmap.item_node(i) for i in [ground] + border + deco)
        new_tiles[(x, y, Z)] = pvmap.RawTile(0, 0, None, children)

    # The hills' plateaus and the mountain tiers, floor by floor.
    hill_rng = np.random.default_rng(89)
    gravel = set(mountain.optional.items.values())
    tops = {(x, y, Z - j) for x, y, j, _ in ramps}
    mountain_items = [(i, w) for i, w in mountain.items if w > 0]

    def up_brush(x, y, j):
        ix, iy = x - f.x0, y - f.y0
        if not (0 <= ix < f.w and 0 <= iy < f.h) or level[iy, ix] < j:
            return None
        if level[iy, ix] > j:
            return mountain
        return brushes[BRUSH_OF[hill_ground[iy, ix]]]

    for j in range(1, int(level.max()) + 1):
        z = Z - j
        for iy, ix in np.argwhere(level >= j):
            x, y = ix + f.x0, iy + f.y0
            assert (x, y, z) not in taken, 'over existing tiles at %d,%d,%d' % (x, y, z)
            center = up_brush(x, y, j)
            nb = [up_brush(x + dx, y + dy, j) for dx, dy in autoborder.NEIGHBOURS]
            deco = []
            if center is mountain:
                ground = J.pick(hill_rng, mountain_items)
                border = brushes.borders_for(mountain, nb)
            else:
                ground = J.pick(hill_rng, [(i, w) for i, w in center.items if w > 0])
                rim = [b or (center if (x + dx, y + dy, z) in tops or (j == 1 and (x + dx, y + dy) in deck)
                             else mountain)
                       for b, (dx, dy) in zip(nb, autoborder.NEIGHBOURS)]
                border = brushes.borders_for(center, rim)
                if mountain in nb and not (j in hill_keep and hill_keep[j][iy, ix]):
                    border += [i for i in brushes.borders_for(center, nb, optional=True) if i in gravel]
                edge = None in nb or mountain in nb
                c, r = hill_ground[iy, ix], hill_rng.random()
                if (x, y, z) in ramp_feet:
                    deco = [ramp_feet[(x, y, z)]]
                elif (x, y, z) in ramp_tails:
                    deco = [ramp_tails[(x, y, z)]]
                elif country[iy, ix] and hill_keep.get(j, np.zeros_like(country))[iy, ix]:
                    pass
                elif hill_ground[iy, ix] == LAVA:
                    pass
                elif mlevel[iy, ix] and not country[iy, ix]:
                    deco = J.silver_deco(hill_rng, r, c, edge, False, groves[iy, ix])
                elif edge:
                    if r < 0.3:
                        deco = [J.pick(hill_rng, J.TUFTS)]
                    elif r < 0.33:
                        deco = [J.pick(hill_rng, J.STONES)]
                else:
                    deco = cluster(hill_rng, iy, ix, J.wild_deco(hill_rng, r, forest[iy, ix], 99.0, canopy[iy, ix],
                                                                 stand[iy, ix], glade[iy, ix], groves[iy, ix],
                                                                 tufty[iy, ix], flowery[iy, ix]), False)
            children = b''.join(pvmap.item_node(i) for i in [ground] + border + deco)
            new_tiles[(x, y, z)] = pvmap.RawTile(0, 0, None, children)
        for (x, y, zz) in tops:
            if zz == z:
                new_tiles[(x, y, z)] = pvmap.RawTile(0, 0, None, pvmap.item_node(J.RAMP_TOP))

    # The bridges' decks, one floor up.
    for (x, y), (ground, *items) in deck.items():
        assert (x, y, Z - 1) not in taken and (x, y, Z - 1) not in new_tiles, 'deck over tiles at %d,%d' % (x, y)
        new_tiles[(x, y, Z - 1)] = pvmap.RawTile(0, 0, None, b''.join(pvmap.item_node(i) for i in
                                                                   ([ground] if ground else []) + items))

    # The caves, one floor down.
    J.BOX = BOX
    under = np.zeros((f.h, f.w), bool)
    below = np.zeros((f.h, f.w), bool)              # the big caves' lower floors
    for (x, y, z) in existing:
        if z == Z + 1:
            under[y - f.y0, x - f.x0] = True
        elif z == Z + 2:
            below[y - f.y0, x - f.x0] = True
    for k, cave in enumerate(caves):
        if cave.get('ruins'):
            cave_tiles = C.build_ruins(cave, brushes, under, np.random.default_rng(seed + 50 + k), BOX)
        else:
            cave_tiles = C.build_cave(cave, brushes, under, np.random.default_rng(seed + 50 + k), BOX,
                                      below=below)   # spawns: phase 2
        assert not set(cave_tiles) & set(new_tiles), '%s overlaps other new tiles' % cave['name']
        new_tiles.update(cave_tiles)
        for (x, y, z) in cave_tiles:
            (under if z == Z + 1 else below)[y - f.y0, x - f.x0] = True
    print('caves: %d tiles on floor 9 (the big caves\' lower floors)' % sum(1 for p in new_tiles if p[2] == Z + 2))
    print('caves: %s' % ', '.join(c['name'] for c in caves))

    assert not set(fence) & set(new_tiles), 'the region runs into the moved fly barrier'
    new_tiles.update(fence)
    pvmap.write_map(data, out_path, new_tiles, remove - set(new_tiles))
    old = set_map_height(out_path, MAP_HEIGHT)
    base_dir, out_dir = os.path.dirname(os.path.abspath(base)), os.path.dirname(os.path.abspath(out_path))
    if base_dir != out_dir:
        for name in ('map-spawn.xml', 'map-house.xml'):
            src = os.path.join(base_dir, name)
            if os.path.exists(src):
                shutil.copy(src, os.path.join(out_dir, name))
    print('wrote %s: %d new tiles (%d land on floor 7), map height %d -> %d'
          % (out_path, len(new_tiles), int((land & ~present).sum()), old, MAP_HEIGHT))
    return {'terrain': terrain, 'level': level, 'road_pts': road_pts}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('region', choices=sorted(REGIONS))
    ap.add_argument('--base', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--out', required=True)
    args = ap.parse_args()
    if os.path.abspath(args.base) == os.path.abspath(args.out):
        raise SystemExit('--out must not be the base map; write elsewhere and copy it over once checked')
    configure(args.region)
    build(args.base, args.out)


if __name__ == '__main__':
    main()
