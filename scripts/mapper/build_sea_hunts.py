#!/usr/bin/env python3
"""Underwater hunting areas like Kanto's sea hunts (Sea Fish, Sea Cold, Deep Sea), with dive spots.

    scripts/mapper/build_sea_hunts.py [--map mapper/map/dev.otbm] [--out mapper/map/dev.otbm]
        [--only "Undella Bay"] [--seed 7] [--dry-run]

Undella Bay, Snowpoint and Sunyshore were built (Dec 2026) before each area had its own seed; build
new areas with --only so the ones on the map aren't touched (the script stops if a floor isn't empty).

Each area in AREAS lies under open sea. One floor down (8) is a seabed shaped like Kanto's: an
uneven blob with lobes, under water only, its ground Kanto's seabed ("shallow water" 5405-5410)
with algae clumps, debris, stones and rocks, ringed by earth (101) with the earth's dirt-wall
border on the seabed's edge. A deeper area (floor 9) sits inside it where `deep` is given.

Dive spots work as Kanto's (033-oxygenMask.lua, movements.xml): a whirlpool (8632) on the water
takes a trainer with the Oxygen Mask and a Pokemon that can Dive one floor down, one tile up and
left of it, next to the ocean floor (13291, with bubbles 13290) right under the whirlpool, which
takes them back up. The deeper floor is reached the same way from the seabed.

Wild Pokemon: each floor's table, spread over the seabed at RATE per 1,000 tiles, at the species'
own levels (level="0").
"""
import argparse
import math
import zlib
import os
import re
import sys

import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
import autoborder  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
DATA = os.path.join(ROOT, 'core', 'server', 'data')

SEABED = [5405, 5406, 5407, 5408, 5409, 5410]
EARTH = 101
ALGAE = 5421
DEBRIS = list(range(6374, 6387))
STONES = [3607, 3610, 3611, 3612, 3613, 3614, 3615, 3616, 3621, 3622, 3623]
ROCKS = [5411, 5412]
# the Abyssal Ruins: broken stone walls round the remains of buildings, fallen columns, rubble
RUIN_WALL_H, RUIN_WALL_V, RUIN_CORNERS = 9295, 9298, [9294, 9296, 9297, 9299]
RUIN_COLUMNS = [8538, 8539, 8540, 9304, 10198, 10199, 10200, 10201, 3767]
RUIN_RUBBLE = [8748, 8749, 8750, 8751, 5619, 5620, 5621, 5622, 5623, 5624]
RUIN_RARE = [1561, 5444, 5681, 1084, 1086, 10188, 10189]
WHIRLPOOL = 8632          # dive down (movements.xml: underwaterEnter)
OCEAN_FLOOR = 13291       # come back up (underwaterLeave)
BUBBLES = 13290
WATER = set(range(4608, 4626)) | {4664, 4665, 4666} | set(range(4820, 4826))
RING = 2                  # earth round the seabed
COAST = 5                 # the seabed stays this far out from any land above it
CAVE_GAP = 8              # tiles of nothing kept between a seabed and a cave on the same floor
RATE = 8.0                # wild Pokemon per 1,000 seabed tiles (Kanto's sea hunts: 5-10)

# name: box on the surface (x0, y0, x1, y1), seabed tiles on floor 8, the deep floor's tiles (0 for
# none), dive spots from the surface and to the deep floor, and each floor's Pokemon {name: weight}
AREAS = {
    'Snowpoint Frozen Sea': {
        'box': (1195, 2410, 1310, 2525), 'size': 4800, 'deep': 2000, 'dives': 3, 'deep_dives': 2,
        'pokemon': {8: {'Shellder': 4, 'Seel': 4, 'Spheal': 4, 'Finneon': 2, 'Remoraid': 2, 'Sealeo': 1},
                    9: {'Dewgong': 3, 'Sealeo': 3, 'Cloyster': 2, 'Lumineon': 2, 'Octillery': 2,
                        'Walrein': 0.5, 'Lapras': 0.5}},
    },
    'Sunyshore Coast': {
        'box': (1880, 3150, 1995, 3265), 'size': 4800, 'deep': 2000, 'dives': 3, 'deep_dives': 2,
        'pokemon': {8: {'Finneon': 4, 'Chinchou': 3, 'Remoraid': 3, 'Shellos': 3, 'Buizel': 2, 'Clamperl': 2,
                        'Luvdisc': 2, 'Mantyke': 1},
                    9: {'Lumineon': 3, 'Lanturn': 3, 'Octillery': 2, 'Gastrodon': 2, 'Floatzel': 2,
                        'Mantine': 1, 'Huntail': 1, 'Gorebyss': 1, 'Relicanth': 0.5}},
    },
    # the Whirl Islands: the seabed follows the islets (basins round each, channels between them), the
    # whirlpools sit in the gaps between them, and the deep floor is one chamber under the middle
    'Whirl Islands': {
        'box': (1962, 578, 2098, 714), 'islets': [(2030, 627), (2043, 664), (2070, 680), (1985, 701)],
        'band': (5, 17), 'deep': 1300, 'deep_centre': (2074, 640), 'dives': 4, 'deep_dives': 2,
        'deep_name': 'Whirl Islands Depths',
        'pokemon': {8: {'Tentacool': 4, 'Chinchou': 3, 'Shellder': 3, 'Krabby': 3, 'Horsea': 3, 'Remoraid': 2,
                        'Corsola': 2, 'Qwilfish': 1},
                    9: {'Tentacruel': 3, 'Lanturn': 3, 'Mantine': 2, 'Seadra': 2, 'Octillery': 2, 'Kingler': 2,
                        'Starmie': 2, 'Kingdra': 0.5, 'Lapras': 0.5}},
    },
    'Undella Bay': {
        'box': (1255, 392, 1380, 486), 'size': 4800, 'deep': 2000, 'dives': 4, 'deep_dives': 2,
        'deep_name': 'Abyssal Ruins', 'ruins': 9,
        'pokemon': {8: {'Frillish': 4, 'Basculin': 3, 'Remoraid': 2, 'Wailmer': 2, 'Mantyke': 2, 'Luvdisc': 2,
                        'Shellder': 2},
                    9: {'Jellicent': 3, 'Alomomola': 2, 'Wailord': 2, 'Mantine': 2, 'Relicanth': 1,
                        'Eelektrik': 2, 'Eelektross': 0.5}},
    },
}


def blob(rng, allowed, target):
    """A seabed shape of about `target` tiles inside `allowed`, like Kanto's: a few lobes joined by
    channels, an uneven edge and earth islands left inside. Smoothed noise over big lobes, fading out
    towards the edge of what's allowed, cut at the level that gives the size; the largest piece is
    kept, small holes filled and big ones left as islands."""
    h, w = allowed.shape
    ys, xs = np.mgrid[0:h, 0:w]
    field = (ndimage.gaussian_filter(rng.random((h, w)), 4) - 0.5) * 7.0
    field += (ndimage.gaussian_filter(rng.random((h, w)), 9) - 0.5) * 9.0
    for _ in range(4):
        cy, cx = rng.integers(h // 5, h - h // 5), rng.integers(w // 5, w - w // 5)
        ry, rx = rng.integers(h // 7, h // 4), rng.integers(w // 7, w // 4)
        field += np.exp(-(((ys - cy) / ry) ** 2 + ((xs - cx) / rx) ** 2))
    edge = ndimage.distance_transform_edt(allowed)
    field -= np.clip(1 - edge / 14.0, 0, 1) * 1.5
    field[~allowed] = -9
    vals = np.sort(field[allowed])[::-1]
    cut = vals[min(len(vals) - 1, int(target * 1.04))]
    mask = field > cut
    mask = ndimage.binary_opening(mask, iterations=2)
    lab, n = ndimage.label(mask)
    if n > 1:
        sizes = ndimage.sum(mask, lab, range(1, n + 1))
        mask = lab == (1 + int(np.argmax(sizes)))
    holes = ndimage.binary_fill_holes(mask) & ~mask
    lab, n = ndimage.label(holes)
    for i in range(1, n + 1):
        if (lab == i).sum() < 40:
            mask |= lab == i
    return mask & allowed


def islet_band(rng, water, land, islets, band, avoid):
    """The seabed round a group of islets: water within an uneven band of each islet's coast, and a
    channel along the shortest links joining them; never near other land or `avoid` (a cave below)."""
    h, w = water.shape
    lab, _ = ndimage.label(land)
    keep = np.zeros((h, w), bool)
    ids = []
    for gx, gy in islets:
        i = lab[gy, gx]
        if i:
            keep |= lab == i
            ids.append(i)
    other = land & ~keep
    d_islet = ndimage.distance_transform_edt(~keep)
    d_other = ndimage.distance_transform_edt(~other) if other.any() else np.full((h, w), 99.0)
    reach = band[0] + (band[1] - band[0]) * ndimage.gaussian_filter(rng.random((h, w)), 5)
    reach = band[0] + (reach - reach.min()) / max(1e-9, reach.max() - reach.min()) * (band[1] - band[0])
    mask = water & (d_islet <= reach) & (d_islet >= 1)
    # channels: link every islet to its nearest neighbour (a small spanning tree)
    pts = [np.array(p, float) for p in islets]
    done, links = [0], []
    while len(done) < len(pts):
        best = min(((i, j) for i in done for j in range(len(pts)) if j not in done),
                    key=lambda ij: np.linalg.norm(pts[ij[0]] - pts[ij[1]]))
        links.append(best)
        done.append(best[1])
    ys, xs = np.mgrid[0:h, 0:w]
    for i, j in links:
        a, b = pts[i], pts[j]
        ab = b - a
        t = np.clip(((xs - a[0]) * ab[0] + (ys - a[1]) * ab[1]) / max(1e-9, ab @ ab), 0, 1)
        dist = np.hypot(xs - (a[0] + t * ab[0]), ys - (a[1] + t * ab[1]))
        mask |= water & (dist <= 3.5 + 2 * ndimage.gaussian_filter(rng.random((h, w)), 3))
    # a clear gap of dark between the seabed's earth and any cave already down there
    mask &= (d_other >= 4) & ~ndimage.binary_dilation(avoid, iterations=CAVE_GAP)
    mask = ndimage.binary_opening(mask, iterations=1)
    lab2, n = ndimage.label(mask)
    if n > 1:
        sizes = ndimage.sum(mask, lab2, range(1, n + 1))
        mask = lab2 == (1 + int(np.argmax(sizes)))
    return mask


def chamber(rng, shape, centre, size):
    """A round chamber of about `size` tiles with an uneven edge, centred on `centre`."""
    h, w = shape
    ys, xs = np.mgrid[0:h, 0:w]
    r = math.sqrt(size / math.pi)
    field = 1 - np.hypot(xs - centre[0], ys - centre[1]) / r
    field += (ndimage.gaussian_filter(rng.random((h, w)), 3) - 0.5) * 2.5
    vals = np.sort(field.ravel())[::-1]
    mask = field > vals[size]
    lab, n = ndimage.label(mask)
    if n > 1:
        sizes = ndimage.sum(mask, lab, range(1, n + 1))
        mask = lab == (1 + int(np.argmax(sizes)))
    return ndimage.binary_fill_holes(mask)


def earth_border(B, mask, x, y):
    """The earth's dirt-wall pieces on a seabed tile at grid (x, y), from its earth neighbours."""
    earth = B['earth']
    h, w = mask.shape

    def is_earth(dx, dy):
        xx, yy = x + dx, y + dy
        return not (0 <= xx < w and 0 <= yy < h and mask[yy, xx])
    # neighbours NW, N, NE, W, E, SW, S, SE: earth's brush or the seabed's (none)
    order = [(-1, -1), (0, -1), (1, -1), (-1, 0), (1, 0), (-1, 1), (0, 1), (1, 1)]
    nbs = [earth if is_earth(dx, dy) else None for dx, dy in order]
    if not any(nbs):
        return []
    return B.borders_for(None, nbs, void_borders=True)


def place_dives(rng, mask, count, avoid, spacing=18, inset=4):
    """Grid spots deep inside the seabed (its tile and the one up-left of it), spread apart."""
    inner = ndimage.binary_erosion(mask, iterations=inset)
    ys, xs = np.nonzero(inner)
    order = rng.permutation(len(xs))
    spots = []
    for i in order:
        x, y = int(xs[i]), int(ys[i])
        if not mask[y - 1, x - 1]:
            continue
        if any((x - a) ** 2 + (y - b) ** 2 < spacing ** 2 for a, b in spots + list(avoid)):
            continue
        spots.append((x, y))
        if len(spots) == count:
            break
    return spots


def decorate(rng, mask):
    """{(gx, gy): [items on top of the ground]}: algae in clumps, debris, stones and rocks."""
    out = {}
    h, w = mask.shape
    clumps = ndimage.gaussian_filter(rng.random((h, w)), 2) > 0.56
    for y, x in zip(*np.nonzero(mask)):
        items = []
        r = rng.random()
        if clumps[y, x] and rng.random() < 0.55:
            items.append(ALGAE)
        elif r < 0.07:
            items.append(int(rng.choice(DEBRIS)))
        elif r < 0.09:
            items.append(int(rng.choice(STONES)))
        elif r < 0.093:
            items.append(int(rng.choice(ROCKS)))
        if items:
            out[(int(x), int(y))] = items
    return out


def ruins(rng, mask, keep):
    """{(gx, gy): [item]}: broken buildings over the floor. Each is a rectangle of broken stone wall
    with most of its wall gone, a fallen column or two inside and rubble about; stray pieces between."""
    out = {}
    inner = ndimage.binary_erosion(mask, iterations=3)
    ys, xs = np.nonzero(inner)
    order = rng.permutation(len(xs))
    centres = []
    for i in order:
        cx, cy = int(xs[i]), int(ys[i])
        if any(abs(cx - a) < 16 and abs(cy - b) < 14 for a, b in centres):
            continue
        w, h = int(rng.integers(6, 11)), int(rng.integers(5, 9))
        x0, y0 = cx - w // 2, cy - h // 2
        if not inner[y0:y0 + h + 1, x0:x0 + w + 1].all():
            continue
        centres.append((cx, cy))
        for x in range(x0, x0 + w + 1):
            for y in range(y0, y0 + h + 1):
                edge_x, edge_y = x in (x0, x0 + w), y in (y0, y0 + h)
                if not (edge_x or edge_y) or (x, y) in keep or rng.random() > 0.5:
                    continue
                out[(x, y)] = [int(rng.choice(RUIN_CORNERS)) if edge_x and edge_y else
                               (RUIN_WALL_V if edge_x else RUIN_WALL_H)]
        for _ in range(int(rng.integers(1, 3))):
            x, y = int(rng.integers(x0 + 2, x0 + w - 1)), int(rng.integers(y0 + 2, y0 + h - 1))
            if (x, y) not in keep:
                out[(x, y)] = [int(rng.choice(RUIN_COLUMNS))]
        for _ in range(int(rng.integers(3, 7))):
            x, y = cx + int(rng.integers(-w, w + 1)), cy + int(rng.integers(-h, h + 1))
            if 0 <= y < mask.shape[0] and 0 <= x < mask.shape[1] and mask[y, x] and (x, y) not in keep:
                out.setdefault((x, y), [int(rng.choice(RUIN_RUBBLE))])
        if len(centres) >= 9:
            break
    for y, x in zip(*np.nonzero(inner)):
        if (int(x), int(y)) not in out and (int(x), int(y)) not in keep and rng.random() < 0.006:
            out[(int(x), int(y))] = [int(rng.choice(RUIN_RARE + RUIN_COLUMNS))]
    return out


def open_up(mask, blocked, must):
    """Takes blocking pieces off until every open tile of the floor joins up (the largest piece and
    the `must` tiles: the dive spots), so nothing gets walled in. Returns the tiles to clear."""
    clear = set()
    while True:
        walk = mask & ~blocked
        lab, n = ndimage.label(walk)
        if n <= 1:
            return clear
        sizes = ndimage.sum(walk, lab, range(1, n + 1))
        main = 1 + int(np.argmax(sizes))
        # blocked tiles next to both the main piece and another one: clear them first
        grown = ndimage.binary_dilation(lab == main)
        other = ndimage.binary_dilation(walk & (lab != main))
        cut = blocked & grown & other & mask
        if not cut.any():
            cut = blocked & grown & mask
        ys, xs = np.nonzero(cut)
        for y, x in zip(ys, xs):
            blocked[y, x] = False
            clear.add((int(x), int(y)))


def spread(rng, mask, n, taken, walkable):
    ys, xs = np.nonzero(mask)
    order = rng.permutation(len(xs))
    out = []
    for i in order:
        x, y = int(xs[i]), int(ys[i])
        if (x, y) in taken or not walkable[y, x] or any(abs(x - a) + abs(y - b) < 4 for a, b in out):
            continue
        out.append((x, y))
        if len(out) >= n:
            break
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--out', default=None, help='where to write the map (default: --map)')
    ap.add_argument('--spawns', default=os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml'))
    ap.add_argument('--only', default=None)
    ap.add_argument('--seed', type=int, default=7)
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    out_map = args.out or args.map
    areas = {k: v for k, v in AREAS.items() if not args.only or k == args.only}

    data = open(args.map, 'rb').read()
    boxes = {}
    for name, a in areas.items():
        x0, y0, x1, y1 = a['box']
        boxes[name] = (x0 - RING - 2, y0 - RING - 2, x1 + RING + 2, y1 + RING + 2)
    base = johto_edit.read_boxes(data, boxes)
    B = autoborder.Brushes()
    otb = pvmap.Otb(os.path.join(DATA, 'items', 'items.otb'))
    edit = johto_edit.Edit({k: v for d in base.values() for k, v in d.items()})
    rng = np.random.default_rng(args.seed)
    spawn_add = []
    report = []

    for name, a in areas.items():
        # each area its own seed, so building one never changes another's shape
        rng = np.random.default_rng(args.seed + zlib.crc32(name.encode()))
        x0, y0, x1, y1 = a['box']
        w, h = x1 - x0 + 1, y1 - y0 + 1
        tiles = base[name]
        water = np.zeros((h, w), bool)
        for (x, y, z), t in tiles.items():
            if z == 7 and x0 <= x <= x1 and y0 <= y <= y1:
                ids = johto_edit.ids_of(t)
                water[y - y0, x - x0] = bool(ids) and ids[0] in WATER and len(ids) == 1
        for z in (8, 9):
            if not a.get('islets') and any(k[2] == z and x0 <= k[0] <= x1 and y0 <= k[1] <= y1 for k in tiles):
                sys.exit('%s: floor %d is not empty under its box' % (name, z))
        if a.get('islets'):
            land = np.zeros((h, w), bool)
            below = {8: np.zeros((h, w), bool), 9: np.zeros((h, w), bool)}
            for (x, y, z), t in tiles.items():
                if x0 <= x <= x1 and y0 <= y <= y1:
                    if z == 7 and not water[y - y0, x - x0] and johto_edit.ids_of(t):
                        land[y - y0, x - x0] = True
                    if z in below:
                        below[z][y - y0, x - x0] = True
            local = [(px - x0, py - y0) for px, py in a['islets']]
            floors = {8: islet_band(rng, water, land, local, a['band'], below[8])}
            cx, cy = a['deep_centre']
            edge = np.pad(np.ones((h - 4, w - 4), bool), 2) == 0
            floors[9] = chamber(rng, (h, w), (cx - x0, cy - y0), a['deep']) & ~ndimage.binary_dilation(
                edge, iterations=2) & ~ndimage.binary_dilation(below[9], iterations=CAVE_GAP + RING)
        else:
            allowed = ndimage.binary_erosion(water, iterations=COAST)
            floors = {8: blob(rng, allowed, a['size'])}
            if a.get('deep'):
                floors[9] = blob(rng, ndimage.binary_erosion(floors[8], iterations=4), a['deep'])

        if a.get('islets'):
            # whirlpools in the channels between the islets; the deep ones over the chamber
            dive_spots = {8: place_dives(rng, floors[8], a['dives'], [], spacing=14, inset=2)}
            dive_spots[9] = place_dives(rng, floors[9] & ndimage.binary_erosion(floors[8], iterations=2),
                                        a['deep_dives'], dive_spots[8], spacing=10, inset=1)
        else:
            dive_spots = {8: place_dives(rng, floors[8], a['dives'], [])}
            if 9 in floors:
                dive_spots[9] = place_dives(rng, floors[9], a['deep_dives'], dive_spots[8])

        for z, mask in floors.items():
            ring = ndimage.binary_dilation(mask, iterations=RING) & ~mask
            ups = set(dive_spots[z])
            downs = set(dive_spots.get(z + 1, []))
            keep = {(gx + dx, gy + dy) for gx, gy in ups | downs for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
            deco = {k: v for k, v in decorate(rng, mask).items() if k not in keep}
            if a.get('ruins') == z:
                deco.update(ruins(rng, mask, keep))
            # nothing walled in: blocking pieces come off until the floor joins up
            blocked = np.zeros(mask.shape, bool)
            for (gx, gy), items in deco.items():
                blocked[gy, gx] = any(otb.blocks(i) for i in items)
            for gx, gy in open_up(mask, blocked, keep):
                deco.pop((gx, gy), None)
            walkable = mask.copy()
            for (gx, gy), items in deco.items():
                if any(otb.blocks(i) for i in items):
                    walkable[gy, gx] = False
            for gy, gx in zip(*np.nonzero(ring)):
                edit.set((x0 + int(gx), y0 + int(gy), z), [EARTH])
            for gy, gx in zip(*np.nonzero(mask)):
                gx, gy = int(gx), int(gy)
                if (gx, gy) in ups:
                    ids = [OCEAN_FLOOR, BUBBLES]
                else:
                    ids = [int(rng.choice(SEABED))] + earth_border(B, mask, gx, gy)
                    if (gx, gy) in downs:
                        ids.append(WHIRLPOOL)
                    else:
                        ids += deco.get((gx, gy), [])
                edit.set((x0 + gx, y0 + gy, z), ids)
            # the whirlpools above this floor's ocean floors
            for gx, gy in dive_spots[z]:
                k = (x0 + gx, y0 + gy, z - 1)
                if z - 1 == 7:
                    edit.set(k, edit.get(k) + [WHIRLPOOL])
            # wild Pokemon
            table = a['pokemon'][z]
            names = list(table)
            weights = np.array([table[n] for n in names], float)
            weights /= weights.sum()
            taken = {(gx + dx, gy + dy) for gx, gy in dive_spots[z] + dive_spots.get(z + 1, [])
                     for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
            spots = spread(rng, ndimage.binary_erosion(mask, iterations=1), int(round(RATE * mask.sum() / 1000)), taken,
                           walkable)
            for gx, gy in spots:
                spawn_add.append(((x0 + gx, y0 + gy, z), [('monster', str(rng.choice(names, p=weights)), 0, 0)]))
            report.append((name if z == 8 else a.get('deep_name', name + ' (deep)'), z, int(mask.sum()),
                           len(spots), [(x0 + gx, y0 + gy) for gx, gy in dive_spots[z]]))

    for r in report:
        print('%-22s z%d  seabed %5d  Pokemon %3d  dive spots %s' % r)
    if args.dry_run:
        return
    # only Pokemon standing on floor that is there in the end and nothing blocks (a border's edge
    # or a later area's tiles can take the tile a spawn was picked on)
    def stands(k):
        ids = edit.get(k)
        return bool(ids) and not any(otb.blocks(i) for i in ids)
    dropped = [k for k, _ in spawn_add if not stands(k)]
    spawn_add = [(k, m) for k, m in spawn_add if stands(k)]
    if dropped:
        print('left out %d Pokemon whose tile is blocked or gone: %s' % (len(dropped), dropped))
    new, remove = edit.tiles()
    pvmap.write_map(data, out_map, new, remove)
    src = open(args.spawns, encoding='latin-1').read()
    open(args.spawns, 'w', encoding='latin-1').write(johto_edit.edit_spawns(src, lambda *a: False, spawn_add))
    print('wrote %s and %s' % (out_map, args.spawns))


if __name__ == '__main__':
    main()
