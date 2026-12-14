#!/usr/bin/env python3
"""Writes Sinnoh's and Unova's area banner sections (the client's game_environment, areas_sinnoh.lua
and areas_unova.lua), as build_hoenn_areas.py does Hoenn's.

    scripts/mapper/build_region_areas.py [--map mapper/map/dev.otbm] [--regions sinnoh,unova]

Every tile of the region's box (the server's Weather.REGIONS) gets a name, on every floor, in this
order (the client takes the first area containing the player):

  buildings  each house (its house tiles), and the Pokémon Center and Mart rooms round the Nurse
             Joy and Mart NPCs (map-spawn.xml beside the map)
  the rest   one name per column, cut into rectangles: TOWNS (their houses' box and a margin), over
             landmarks, over the nearest route (ROUTES: the layout's roads, numbered as in the games,
             and its sea lanes) within reach, else "Around <town>" by a town, "Outskirts of <town>"
             further out, and the region's sea offshore.

The routes and landmarks come from the region's layout (scripts/mapper/data/<region>-layout.json):
each layout road is the route (or the routes, in order along it) the games put between those two
places. Names are Bulbapedia's (Platinum, Black 2 and White 2).
"""
import argparse
import collections
import json
import os
import re
import struct
import sys

import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import pvmap  # noqa: E402
from build_hoenn_areas import room, raster_lines, in_box, ROOMS, WATER_IDS  # noqa: E402
from build_johto import area_rects  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
ENV = os.path.join(ROOT, 'core', 'client-redemption', 'pokeverse-modern', 'modules', 'game_environment')
GROUND_Z = 7
AREA_CELL = 4
TOWN_MARGIN = 8
AROUND = 30
LAND_REACH = 55
SEA_REACH = 140
LANDMARK_R = 18       # a landmark's name this close to its spot
PLACE_R = 40          # and a big place's (a forest, a marsh, a mountain, a desert)

# The server's boxes (079-weather.lua's Weather.REGIONS)
BOXES = {'sinnoh': (100, 2250, 2300, 3742), 'unova': (0, 0, 1750, 960)}
SEAS = {'sinnoh': 'Sinnoh Sea', 'unova': 'Unova Sea'}
# Each layout road (by its place in the layout's list) as the games' route, or routes in order along it
# with where each ends (a share of the road's length).
ROUTES = {
    'sinnoh': {
        0: 'Route 201', 1: 'Route 202', 2: 'Route 218', 3: 'Route 203', 4: 'Route 204', 5: 'Route 205',
        6: [('Route 206', 0.75), ('Route 207', 1)], 7: 'Route 208', 8: 'Route 211', 9: 'Route 210',
        10: 'Route 209', 11: 'Route 215', 12: 'Route 214', 13: 'Route 212', 14: 'Route 213', 15: 'Route 222',
        16: [('Route 216', 0.55), ('Route 217', 1)], 17: 'Route 225', 18: 'Route 227', 19: 'Route 201',
    },
    'unova': {
        0: 'Route 1', 1: 'Route 2', 2: 'Route 3', 3: [('Pinwheel Forest', 0.6), ('Skyarrow Bridge', 1)],
        4: 'Route 4', 5: [('Route 5', 0.65), ('Driftveil Drawbridge', 1)], 6: 'Route 6', 7: 'Route 7',
        8: [('Route 8', 0.45), ('Tubeline Bridge', 0.6), ('Route 9', 1)], 9: 'Route 10',
        10: [('Route 11', 0.5), ('Village Bridge', 0.6), ('Route 12', 1)], 11: 'Route 13', 12: 'Route 14',
        13: [('Route 15', 0.55), ('Marvelous Bridge', 0.65), ('Route 16', 1)], 14: 'Route 22', 15: 'Route 19',
        16: 'Route 20', 17: 'Virbank Complex', 18: 'Reversal Mountain', 19: 'Moor of Icirrus',
        20: 'Village of Dragons',
    },
}
# Sea lanes (the layout's boats, by place in its list) named as the games' sea routes
SEA_ROUTES = {
    'sinnoh': {2: [('Route 219', 0.3), ('Route 220', 0.75), ('Route 221', 1)], 4: [('Route 230', 0.7), ('Route 229', 1)],
               5: 'Route 223'},
    'unova': {2: 'Route 21', 3: [('Route 17', 0.6), ('Route 18', 1)]},
}
BIG = {'sinnoh': {'Eterna Forest', 'Great Marsh', 'Stark Mountain', 'Battle Zone'},
       'unova': {'Desert Resort', 'Twist Mountain', 'Pinwheel Forest', 'Reversal Mountain'}}
NOT_NAMES = {'Secret island', 'Mistralton ridge', 'Lily of the Valley Island', 'lake 3', 'lake 0', 'Mt. Coronet'}
TRACKS = {'Route': 'jungle_01', 'Sea': 'water_01', 'Around': 'jungle_01', 'Outskirts of': 'jungle_01',
          'Pokemon Center': 'pokemon_center_01', 'Town': 'random_city_05_10', 'City': 'random_city_21_27',
          'Forest': 'jungle_02', 'Cave': 'cave_01', 'Mountain': 'wind_low_01'}


def track_of(name, sea):
    if name == 'Pokemon Center':
        return TRACKS['Pokemon Center']
    if name == sea:
        return TRACKS['Sea']
    if name.startswith('Route '):
        return TRACKS['Route']
    for prefix in ('Around', 'Outskirts of'):
        if name.startswith(prefix + ' '):
            return TRACKS[prefix]
    if name.endswith(' Town') or name.endswith(' Area') or name == 'Valor Lakefront':
        return TRACKS['Town']
    if name.endswith(' City'):
        return TRACKS['City']
    if 'Forest' in name or 'Woods' in name:
        return TRACKS['Forest']
    if 'Cave' in name or 'Tunnel' in name or 'Mine' in name or 'Path' in name or 'Gate' in name:
        return TRACKS['Cave']
    if 'Mountain' in name or 'Mt.' in name:
        return TRACKS['Mountain']
    return None


def read_box(path, box):
    """{(x, y, z): [house id, [item ids]]} inside box, every floor."""
    data = open(path, 'rb').read()
    x0, y0, x1, y1 = box
    tiles = {}
    area = cur = None
    for ev, t, depth, a, b, _ in pvmap.walk(data):
        if ev != 'open':
            if t in (pvmap.TILE, pvmap.HOUSETILE):
                cur = None
            continue
        if t == pvmap.TILE_AREA:
            area = struct.unpack_from('<HHB', pvmap.unescape(data[a:b]), 0)
        elif t in (pvmap.TILE, pvmap.HOUSETILE):
            p = pvmap.unescape(data[a:b])
            x, y = area[0] + p[0], area[1] + p[1]
            if x0 <= x <= x1 and y0 <= y <= y1:
                _, _, house, _, item = pvmap.parse_tile_props(p, t == pvmap.HOUSETILE)
                cur = [house, [item] if item is not None else []]
                tiles[(x, y, area[2])] = cur
            else:
                cur = None
        elif t == pvmap.ITEM and depth == 4 and cur is not None:
            cur[1].append(struct.unpack_from('<H', pvmap.unescape(data[a:a + 4]), 0)[0])
    return tiles


def spawn_npcs(spawn_path, names, box):
    src = open(spawn_path, encoding='latin-1').read()
    out = []
    for m in re.finditer(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"[^>]*>(.*?)</spawn>', src, re.S):
        cx, cy = int(m.group(1)), int(m.group(2))
        for n in re.finditer(r'<npc name="([^"]+)" x="(-?\d+)" y="(-?\d+)" z="(\d+)"', m.group(4)):
            x, y = cx + int(n.group(2)), cy + int(n.group(3))
            if n.group(1) in names and in_box(x, y, box):
                out.append((n.group(1), x, y, int(n.group(4))))
    return out


def split(points, parts):
    """The polyline cut into named pieces: parts [(name, end share)] -> {name: points}."""
    seg = [np.hypot(bx - ax, by - ay) for (ax, ay), (bx, by) in zip(points, points[1:])]
    total = sum(seg) or 1
    out = collections.defaultdict(list)
    start = 0.0
    for name, end in parts:
        pts = []
        run = 0.0
        for (a, b), s in zip(zip(points, points[1:]), seg):
            for k in range(int(s) + 1):
                f = (run + (k / max(s, 1)) * s) / total
                if start <= f <= end:
                    pts.append((a[0] + (b[0] - a[0]) * k / max(s, 1), a[1] + (b[1] - a[1]) * k / max(s, 1)))
            run += s
        out[name] += [(int(round(x)), int(round(y))) for x, y in pts]
        start = end
    return out


def build(region, map_path, out_path):
    box = BOXES[region]
    x0, y0, x1, y1 = box
    w, h = x1 - x0 + 1, y1 - y0 + 1
    layout = json.load(open(os.path.join(HERE, 'data', '%s-layout.json' % region)))
    towns = dict(layout['towns'])
    towns.pop('Pokemon League', None)
    spots = {n: (v[0], v[1]) for n, v in dict(layout['towns'], **layout['anime_towns']).items()}
    spots.update({n: tuple(v) for n, v in layout['landmarks'].items()})
    tiles = read_box(map_path, box)
    print('%s: read %d tiles' % (region, len(tiles)))
    sea = SEAS[region]

    land = np.zeros((h, w), bool)
    top = {}
    for (x, y, z), (house, items) in tiles.items():
        if z <= GROUND_Z and items and ((x, y) not in top or z > top[(x, y)][0]):
            top[(x, y)] = (z, items[0])
    for (x, y), (z, g) in top.items():
        if g not in WATER_IDS:
            land[y - y0, x - x0] = True

    # towns: their houses' tiles (map-house.xml's "<Town> House #n")
    houses = {}
    mapdir = os.path.dirname(os.path.abspath(map_path))
    for m in re.finditer(r'<house name="([^"]*)" houseid="(\d+)"', open(os.path.join(mapdir, 'map-house.xml'),
                                                                        encoding='latin-1').read()):
        houses[int(m.group(2))] = m.group(1)
    house_tiles = collections.defaultdict(list)
    for (x, y, z), (house, items) in tiles.items():
        if house:
            house_tiles[house].append((x, y, z))
    town_box = {}
    for hid, pts in house_tiles.items():
        town = next((t for t in towns if houses.get(hid, '').startswith(t + ' House')), None)
        if not town:
            continue
        bx = town_box.get(town, (99999, 99999, -1, -1))
        town_box[town] = (min(bx[0], *(p[0] for p in pts)), min(bx[1], *(p[1] for p in pts)),
                          max(bx[2], *(p[0] for p in pts)), max(bx[3], *(p[1] for p in pts)))
    npcs = spawn_npcs(os.path.join(mapdir, 'map-spawn.xml'), {'Nurse Joy', 'Mart'}, box)
    for name, x, y, z in npcs:
        town = min(towns, key=lambda t: np.hypot(towns[t][0] - x, towns[t][1] - y))
        bx = town_box.get(town, (x, y, x, y))
        town_box[town] = (min(bx[0], x), min(bx[1], y), max(bx[2], x), max(bx[3], y))
    for town, (tx, ty, size) in towns.items():
        bx = town_box.get(town, (tx, ty, tx, ty))
        town_box[town] = (bx[0] - TOWN_MARGIN, bx[1] - TOWN_MARGIN, bx[2] + TOWN_MARGIN, bx[3] + TOWN_MARGIN)

    # routes: each layout road (and sea lane) as its games' name or names
    def line(r):
        pts = []
        for p in r:
            if isinstance(p, str):
                if p in spots:
                    pts.append(spots[p])
            else:
                pts.append(tuple(p))
        return pts
    lines = collections.defaultdict(list)
    sea_names = set()
    for i, r in enumerate(layout['routes']):
        spec = ROUTES[region].get(i)
        if not spec:
            continue
        parts = [(spec, 1)] if isinstance(spec, str) else spec
        for name, pts in split(line(r), parts).items():
            lines[name] += [pts]
    for i, b in enumerate(layout['boats']):
        spec = SEA_ROUTES[region].get(i)
        if not spec:
            continue
        parts = [(spec, 1)] if isinstance(spec, str) else spec
        for name, pts in split(line(b), parts).items():
            lines[name] += [pts]
            sea_names.add(name)
    keys = list(lines)
    flat = []
    owner = []
    for k, name in enumerate(keys):
        for pts in lines[name]:
            if len(pts) > 1:
                flat.append(pts)
                owner.append(k + 1)
    seeds = raster_lines((h, w), x0, y0, flat)
    seeds = np.where(seeds > 0, np.array([0] + owner)[seeds], 0)
    dist, (iy, ix) = ndimage.distance_transform_edt(seeds == 0, return_indices=True)
    names = np.array([''] + keys, object)
    area_of = names[seeds[iy, ix]]
    on_sea = np.isin(area_of, list(sea_names))
    area_of[(land & ((dist > LAND_REACH) | on_sea)) | (~land & (dist > SEA_REACH))] = ''

    tnames = list(towns)
    town_seed = np.zeros((h, w), np.int32)
    for k, town in enumerate(tnames):
        bx = town_box[town]
        town_seed[max(bx[1] - y0, 0):bx[3] - y0 + 1, max(bx[0] - x0, 0):bx[2] - x0 + 1] = k + 1
    tdist, (ty, tx) = ndimage.distance_transform_edt(town_seed == 0, return_indices=True)
    near_town = np.array([''] + tnames, object)[town_seed[ty, tx]]
    around = land & (tdist <= AROUND) & ((dist > 20) | (area_of == ''))
    area_of[around] = 'Around ' + near_town[around]
    out = land & (area_of == '')
    area_of[out] = 'Outskirts of ' + near_town[out]
    area_of[~land & (area_of == '')] = sea

    yy, xx = np.mgrid[y0:y1 + 1, x0:x1 + 1]
    marks = [(n, tuple(v), LANDMARK_R) for n, v in layout['landmarks'].items()]
    marks += [(n, tuple(v), PLACE_R if n in BIG[region] else LANDMARK_R) for n, v in layout['names'].items()
              if n not in NOT_NAMES]
    marks += [(n, tuple(v), LANDMARK_R) for n, v in layout['anime_places'].items()]
    for name, (cx, cy), r in sorted(marks, key=lambda m: -m[2]):      # small places over big ones
        area_of[((xx - cx) ** 2 + (yy - cy) ** 2 <= r * r) & land] = name
    for town in tnames:
        bx = town_box[town]
        area_of[max(bx[1] - y0, 0):bx[3] - y0 + 1, max(bx[0] - x0, 0):bx[2] - x0 + 1] = town

    first, rooms = [], []
    for name, x, y, z in sorted(npcs, key=lambda n: n[0] != 'Nurse Joy'):
        if any(in_box(x, y, r) for r in rooms):
            continue
        r = room(tiles, x, y, z, ROOMS[name])
        if r:
            rooms.append(r)
            first.append(('Pokemon Center' if name == 'Nurse Joy' else 'Pokemon Mart', r[0], r[1], 0, r[2], r[3], GROUND_Z))
    for hid, pts in sorted(house_tiles.items()):
        xs, ys, zs = [p[0] for p in pts], [p[1] for p in pts], [p[2] for p in pts]
        if any(in_box(min(xs), min(ys), r) and in_box(max(xs), max(ys), r) for r in rooms):
            continue
        first.append(('House', min(xs), min(ys), min(zs), max(xs), max(ys), max(zs)))

    rows = list(first)
    for ax0, ay0, ax1, ay1, name in area_rects(area_of, AREA_CELL):
        rows.append((name, ax0 + x0, ay0 + y0, 0, min(ax1 + x0, x1), min(ay1 + y0, y1), 15))
    var = 'AREAS_' + region.upper()
    out_lines = ['-- Generated by scripts/mapper/build_region_areas.py; edit that, not this.',
                 '-- { x0, y0, z0, x1, y1, z1, name, track }: sounds_pokeverse.lua adds them in order, the first',
                 '-- containing the player wins.', '%s = {' % var]
    for name, ax0, ay0, az0, ax1, ay1, az1 in rows:
        name = name.replace('é', 'e')
        assert name.isascii() and '"' not in name, name
        track = track_of(name, sea)
        out_lines.append('    { %d, %d, %d, %d, %d, %d, "%s"%s },' % (ax0, ay0, az0, ax1, ay1, az1, name,
                                                                     ', "%s"' % track if track else ''))
    out_lines.append('}')
    with open(out_path, 'w', newline='\n') as f:
        f.write('\n'.join(out_lines) + '\n')
    counts = collections.Counter(r[0] for r in rows)
    print('wrote %s: %d areas, %d buildings, %d names' % (out_path, len(rows), len(first), len(counts)))
    print('  routes: %s' % ', '.join(sorted(n for n in counts if n.startswith('Route '))))
    return area_of


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--regions', default='sinnoh,unova')
    args = ap.parse_args()
    for region in args.regions.split(','):
        build(region, args.map, os.path.join(ENV, 'areas_%s.lua' % region))


if __name__ == '__main__':
    main()
