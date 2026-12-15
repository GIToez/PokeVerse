#!/usr/bin/env python3
"""The Whirl Islands' caves, as in the games: an entrance on each island, the caves joining up a
floor further down, and Lugia's chamber at the far end of them.

    scripts/mapper/build_whirl_caves.py [--map mapper/map/dev.otbm] [--out ...] [--spawns ...] [--dry-run]

- Cave entrances sit flush in the foot of a south-facing rock face, as every Kanto entrance does
  (459 + 8260 + 8202, the ramp 1392/1393 below). The main island keeps its cave on floor 8: its
  south-west entrance gets the game's entrance in place of the Johto hole; its north one, on the
  rock's north side where the rock drew over it, is filled in (the other two lead to the same caves). A way down is
  added in the cave's middle.
- The north-east islet gets the entrance copied whole from a working one, and a small chamber on
  floor 8 with its own way down.
- The ways down are the islands' own hole (6130), with grey stone stairs (7924) one tile north below.
- On floor 9, a cave (region_caves.build_cave, in the islands' grey mountain style) joins the ways
  down, with side passages and chambers, and runs on west to Lugia's chamber, a big round room with
  no wild Pokemon.

Run this before build_sea_hunts.py's Whirl Islands: the seabed keeps CAVE_GAP clear of the chambers
on floor 8, and the Depths chamber clear of this cave on floor 9.
"""
import argparse
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import autoborder  # noqa: E402
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
import region_caves as C  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
BOX = (1950, 575, 2100, 730)
# Kanto's cave entrance, facing south into a rock face: stairs down (459) under a rock (8260) with the
# entrance's edge (8202); below it Kanto's ramp up (1392, south) and its other half north of it (1393)
ENTRANCE = [459, 8260, 8202]
RAMP, RAMP_TOP = 1392, 1393
STONE_STAIRS = 7924         # grey stone stairs (southEx), under the ways down
HOLE = 6130                # Johto's hole, the main island's two entrances
SW_ENTRANCE = (2004, 659)
NORTH_ENTRANCE = (2030, 607)  # the main island's old north entrance, on the rock's north side
NORTH_PATH_BOX = (2027, 602, 2032, 606)   # its notch and the dirt path to it  # the main island's south-west entrance, in the foot of the rock face
MAIN_HOLE = (2010, 637)    # down from the main island's cave (floor 8)
# An islet's entrance is copied whole from a working one (Hoenn's at 656,1218, a cave entrance in a
# rock face below a rock top, as Kanto's are): its tiles from a row above it to a row in front of it,
# five wide, on floors 7 and 6. `hole` is where the entrance goes: under the islet's rock top's south
# edge, with the water two tiles south of it. Below it Kanto's ramp (1392) takes a trainer back out,
# and they come in on its top half (1393) one tile north. `down` is where the islet's chamber on
# floor 8 has its way down to floor 9.
# (The rock by the ship and the south-west rock have no rock face to set an entrance in.)
ENTRANCE_REF = (656, 1218)
ISLETS = {
    'north-east islet': {'hole': (2059, 606), 'down': (2054, 601)},
}
WATER = set(range(4608, 4626)) | {4664, 4665, 4666} | set(range(4820, 4826))
LUGIA = (1976, 640, 11)    # Lugia's chamber: middle and radius, floor 9
WILD = {'Zubat': 4, 'Golbat': 2, 'Seel': 2, 'Krabby': 2, 'Slowpoke': 1, 'Horsea': 1, 'Shellder': 1}
RATE = 15.0                # wild Pokemon per 1,000 tiles of cave floor (Kanto's caves: 14)


def cave_box(points, pad):
    xs, ys = [p[0] for p in points], [p[1] for p in points]
    return (max(BOX[0] + 2, min(xs) - pad), max(BOX[1] + 2, min(ys) - pad),
            min(BOX[2] - 2, max(xs) + pad), min(BOX[3] - 2, max(ys) + pad))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--out', default=None)
    ap.add_argument('--spawns', default=os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml'))
    ap.add_argument('--seed', type=int, default=11)
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    data = open(args.map, 'rb').read()
    base = johto_edit.read_boxes(data, {'w': BOX})['w']
    edit = johto_edit.Edit(base)
    brushes = autoborder.Brushes()
    rng = np.random.default_rng(args.seed)
    h, w = BOX[3] - BOX[1] + 1, BOX[2] - BOX[0] + 1

    def present(z):
        g = np.zeros((h, w), bool)
        for (x, y, zz) in base:
            if zz == z:
                g[y - BOX[1], x - BOX[0]] = True
        return g

    def put(tiles):
        for k, t in tiles.items():
            edit.set(k, johto_edit.ids_of(t))
        return [k for k in tiles]

    for k in [(x, y, z) for x, y in [ISLETS[i]['hole'] for i in ISLETS] for z in (8, 9)] + \
            [(MAIN_HOLE[0], MAIN_HOLE[1], 9)]:
        assert k not in base, 'not empty: %s' % (k,)

    # floor 8: a small chamber under each islet, its stairs up under the surface hole
    floor8 = present(8)
    downs = [MAIN_HOLE]
    built8 = {}
    for name, s in ISLETS.items():
        hx, hy = s['hole']
        dx, dy = s['down']
        cave = {'name': name, 'mouths': [(hx, hy, 'south')], 'path': [(hx, hy), (dx, dy)],
                'rooms': [(dx, dy, 3.0)], 'size': 'simple', 'style': 'mountain', 'box': cave_box([(hx, hy), (dx, dy)], 12)}
        tiles = C.build_cave(cave, brushes, floor8, rng, BOX, z=8)
        for (x, y, z) in tiles:
            floor8[y - BOX[1], x - BOX[0]] = True
        built8.update(tiles)
        downs.append((dx, dy))
    put(built8)
    ref = johto_edit.read_boxes(data, {'r': (ENTRANCE_REF[0] - 2, ENTRANCE_REF[1] - 2,
                                             ENTRANCE_REF[0] + 2, ENTRANCE_REF[1] + 2)})['r']
    rx, ry = ENTRANCE_REF
    assert ENTRANCE[2] in johto_edit.ids_of(ref[(rx, ry, 7)]), 'no entrance at the reference'
    for name, s in ISLETS.items():
        hx, hy = s['hole']
        for dx in range(-2, 3):
            assert edit.get((hx + dx, hy - 1, 6)), 'no rock top over the %s entrance' % name
            for dy in (-1, 0, 1):
                k = (hx + dx, hy + dy, 7)
                assert edit.get(k), 'no ground at %s' % (k,)
                edit.set(k, johto_edit.ids_of(ref[(rx + dx, ry + dy, 7)]))
            for dy in (0, 1):
                k6 = (rx + dx, ry + dy, 6)
                edit.set((hx + dx, hy + dy, 6), johto_edit.ids_of(ref[k6]) if k6 in ref else [])
        edit.set((hx, hy, 8), edit.get((hx, hy, 8))[:1] + [RAMP])
        edit.set((hx, hy - 1, 8), edit.get((hx, hy - 1, 8))[:1] + [RAMP_TOP])
        # the islet's rocky shore runs along the water in front: open a gap in it, so a trainer
        # surfing up can reach the ground in front of the entrance
        for dx in (-1, 0, 1):
            k = (hx + dx, hy + 2, 7)
            ids = edit.get(k)
            if ids and ids[0] in WATER:
                edit.set(k, ids[:1])

    # the main island's south-west entrance is a Johto hole in the foot of its rock face: give it the
    # game's own cave entrance (as in Kanto, e.g. 4199,231,6), flush in the face, with the ramp below.
    sx, sy = SW_ENTRANCE
    assert HOLE in edit.get((sx, sy, 7)), 'no entrance at %d,%d' % (sx, sy)
    edit.set((sx, sy, 7), ENTRANCE)
    old = edit.get((sx, sy - 1, 8))
    assert 22702 in old
    edit.set((sx, sy - 1, 8), old[:1] + [RAMP_TOP])
    edit.set((sx, sy, 8), edit.get((sx, sy, 8))[:1] + [RAMP])

    # the main island's north entrance was a hole cut a tile into the north side of the rock, at the
    # end of a dirt path: on that side the rock draws over it (every Kanto entrance faces south), so
    # it was never seen. It goes: the notch and the path become grass along the rock's foot, the hole
    # rock, its ladder below plain floor. The south-west entrance and the north-east islet's lead
    # into the same caves.
    nx_, ny_ = NORTH_ENTRANCE
    assert HOLE in edit.get((nx_, ny_, 7)), 'no entrance at %d,%d' % (nx_, ny_)
    edit.set((nx_, ny_, 7), [919])
    old = edit.get((nx_, ny_, 8))
    assert 22673 in old
    edit.set((nx_, ny_, 8), old[:1])
    bx0, by0, bx1, by1 = NORTH_PATH_BOX
    dirt = brushes['dirt']
    for y in range(by0, by1 + 1):
        for x in range(bx0, bx1 + 1):
            ids = edit.get((x, y, 7))
            if ids and brushes.by_item.get(ids[0]) is dirt:
                edit.set((x, y, 7), [106] + [i for i in ids[1:] if i not in brushes.border_item_ids])
    # the borders again round it: lawn against sand, and the boulders along the rock's foot (as the
    # mapper's own grass beside the rock has them)
    for y in range(by0 - 1, by1 + 2):
        for x in range(bx0 - 1, bx1 + 2):
            ids = edit.get((x, y, 7))
            if not ids or ids[0] == 919:
                continue
            center = brushes.by_item.get(ids[0])
            rest = [i for i in ids[1:] if i not in brushes.border_item_ids and not 4456 <= i <= 4479]
            nb = []
            for dx, dy in autoborder.NEIGHBOURS:
                n = edit.get((x + dx, y + dy, 7))
                nb.append(brushes.by_item.get(n[0]) if n and n[0] != 919 else center)
            rock = lambda dx, dy: (edit.get((x + dx, y + dy, 7)) or [0])[0] == 919
            edit.set((x, y, 7), [ids[0]] + brushes.borders_for(center, nb) + C.mountain_border(rock) + rest)

    # the ways down to floor 9: the Whirl Islands' own hole (6130), as the mapper joined the island's
    # floors, with grey stone stairs (7924, as under Kanto's mountain entrances, e.g. 3397,976,8) one
    # tile north below it: the stone twin of Johto's wooden 22702, which doesn't belong in a grey cave
    for dx, dy in downs:
        edit.set((dx, dy, 8), [HOLE])

    # floor 9: the cave joining the stairs under the three holes, on west to Lugia's chamber
    lx, ly, lr = LUGIA
    stairs9 = [(x, y - 1) for x, y in downs]   # the hole's stone stairs, one tile north below it
    (mx, my), (nx, ny) = stairs9
    # each stairs is come at from the north: dropping in lands one tile north of Kanto's stairs
    path = [(nx, ny), (nx, ny - 5), (nx - 16, ny + 4), (mx + 8, my - 12), (mx, my - 6), (mx, my),
            (mx, my - 6), (mx - 6, my + 12), (mx - 14, my + 26), (lx + 10, ly + 22), (lx + 6, ly + 10),
            (lx, ly)]
    cave = {'name': 'Whirl Islands (lower floor)', 'mouths': [(x, y, 'south', STONE_STAIRS) for x, y in stairs9],
            'path': path, 'rooms': C._rooms(path, rng) + [(lx, ly, lr)], 'size': 'normal', 'style': 'mountain',
            'box': cave_box(path + [(lx - lr, ly - lr), (lx + lr, ly + lr)], 26)}
    tiles9 = C.build_cave(cave, brushes, present(9), rng, BOX, z=9)
    put(tiles9)

    # wild Pokemon on the cave's open floor, none in Lugia's chamber or by the stairs
    otb = C.pvmap_blocks
    open9 = [(x, y) for (x, y, z), t in tiles9.items()
             if not any(otb(i) for i in edit.get((x, y, z)))
             and (x - lx) ** 2 + (y - ly) ** 2 > (lr + 3) ** 2
             and all(abs(x - a) + abs(y - b) > 4 for a, b in stairs9)]
    names = list(WILD)
    p = np.array([WILD[n] for n in names], float)
    p /= p.sum()
    count = int(round(RATE * len(open9) / 1000))
    picks = [open9[i] for i in rng.permutation(len(open9))[:count]]
    add = [((x, y, 9), [('monster', str(rng.choice(names, p=p)), 0, 0)]) for x, y in picks]
    print('floor 8 chambers: %d tiles; floor 9 cave: %d tiles, %d open, %d Pokemon; stairs %s' % (
        len(built8), len(tiles9), len(open9), len(add), stairs9))
    if args.dry_run:
        return
    new, remove = edit.tiles()
    pvmap.write_map(data, args.out or args.map, new, remove)
    src = open(args.spawns, encoding='latin-1').read()
    open(args.spawns, 'w', encoding='latin-1').write(johto_edit.edit_spawns(src, lambda *a: False, add))
    print('wrote', args.out or args.map)


if __name__ == '__main__':
    main()
