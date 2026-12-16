#!/usr/bin/env python3
"""The new regions' story caves, deeper: floors under the caves already on the map, Kanto's way.

    scripts/mapper/build_story_caves.py [--map mapper/map/dev.otbm] [--out ...] [--spawns ...]
                                        [--only CAVE ...] [--dry-run]

Kanto's story caves run two to six floors deep (Mt. Moon, Rock Tunnel, Cerulean Cave), 2,000 to
18,000 tiles each; the new regions' caves (region_caves.py) are one floor under the mountain they
are in, a few hundred tiles. Each cave here gets the floors its game has under that one: a hole
down in its far chamber (Kanto's hole in the cave dirt, with its earthen stairs under it), and under
it a floor of its own, a way wandering off through the rock with side passages and chambers, as
region_caves.build_cave makes them, then the next floor's hole in that floor's far chamber, and so
on. Nothing already on those floors is touched: a floor keeps its earth clear of what's there.

Each new floor has the Pokemon of the game's floor it stands for (PokeAPI's tables,
build_region_spawns.py), at Kanto's cave rate (20 per 1,000 tiles of open floor), at their species'
levels.
"""
import argparse
import os
import sys
import zlib

import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
import region_caves as C  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
DATA = os.path.join(ROOT, 'core', 'server', 'data')

# name: (region, the game's place, a tile of the cave's floor 8 near its way in, the game's floors
# for the new floors below, in order, and how far each floor's way runs, in 14-tile steps)
CAVES = {
    'Oreburgh Mine': ('Sinnoh', 'Oreburgh Mine', (1066, 3188), ['b1f'], 14),
    'Oreburgh Gate': ('Sinnoh', 'Oreburgh Gate', (907, 3195), ['b1f'], 10),
    'Ravaged Path': ('Sinnoh', 'Ravaged Path', (831, 3075), ['main'], 10),
    'Wayward Cave': ('Sinnoh', 'Wayward Cave', (1033, 3025), ['b1f'], 16),
    'Iron Island': ('Sinnoh', 'Iron Island', (816, 2852), ['b1f-left', 'b2f-left', 'b3f'], 12),
    # Mt. Coronet: under Route 211's cave (the mountain's middle), its basement and its high halls
    'Mt. Coronet': ('Sinnoh', 'Mt Coronet', (1157, 2854), ['b1f', '5f', '6f'], 16),
    'Twist Mountain': ('Unova', 'Twist Mountain', (307, 320), ['b1f-3f', 'b1f-3f'], 14),
    'Chargestone Cave': ('Unova', 'Chargestone Cave', (337, 467), ['b2f'], 12),
    'Seaside Cave': ('Unova', 'Seaside Cave', (1261, 376), ['b1f'], 10),
    'Wellspring Cave': ('Unova', 'Wellspring Cave', (1131, 611), ['main'], 9),
    'Mistralton Cave': ('Unova', 'Mistralton Cave', (400, 530), ['main', 'main'], 12),
    'Granite Cave': ('Hoenn', 'Granite Cave', (284, 1973), ['B2F'], 12),
    'Rusturf Tunnel': ('Hoenn', 'Rusturf Tunnel', (466, 1462), ['main'], 10),
    'Shoal Cave': ('Hoenn', 'Shoal Cave', (1670, 1365), ['Ice room'], 10),
    'Dark Cave': ('Johto', 'Dark Cave', (2637, 599), ['Route 45 side'], 12),
    'Mt. Mortar': ('Johto', 'Mt. Mortar', (2457, 362), ['B1F', '2F'], 12),
    'Ice Path': ('Johto', 'Ice Path', (2688, 358), ['B2F and B3F', 'B2F and B3F'], 10),
    'Tohjo Falls': ('Johto', 'Tohjo Falls', (2906, 643), ['main'], 10),
    # the end-game caves (the region's 8 badges): their game's deepest floors, all for strong trainers
    'Victory Road (Sinnoh)': ('Sinnoh', 'Victory Road', (1744, 2843), ['b1f', 'inside-b1f'], 16),
    'Turnback Cave': ('Sinnoh', 'Turnback Cave', (1450, 3042),
                      ['between-pillars-1-and-2', 'between-pillars-2-and-3', 'after-pillar-3'], 12),
    # (Giant Chasm's floor 9 is reached by its own way in from outside, not from floor 8)
    'Giant Chasm': ('Unova', 'Giant Chasm', (1279, 238, 9), ['forest-cave', 'main'], 14),
    'Mt. Silver Cave': ('Johto', 'Mt. Silver Cave', (2910, 461), ['2F', '3F'], 14),
    # (their floor 8 and way in: build_endgame_caves.py)
    'Stark Mountain': ('Sinnoh', 'Stark Mountain', (1557, 2641), ['inside', 'inside'], 14),
    'Victory Road (Unova)': ('Unova', 'Victory Road', (850, 130), ['7f', '7f'], 14),
}
END_GAME = {'Victory Road (Sinnoh)', 'Turnback Cave', 'Giant Chasm', 'Mt. Silver Cave', 'Stark Mountain',
            'Victory Road (Unova)'}
# A floor whose Pokemon are this strong (their species' lowest level, on average) is reached by
# Kanto's hole in the cave dirt with a rope spot under it (climb back with a rope); a floor below
# that has stairs, for new trainers
HIGH = 30
HOLE_DOWN, ROPE_SPOT = 8256, 384
GREY_ROPE_SPOT = 34867     # the grey caves' rope spot (384 in grey), under Johto's grey hole
JOHTO_HOLE, GREY_STAIRS = 6130, 7924
RATE = 20.0                # Pokemon per 1,000 tiles of open floor (Kanto's caves)
SEARCH = 230               # the map read round a cave


def walkable_floor(tiles, z, otb, cave_ground):
    out = set()
    for (x, y, zz), ids in tiles.items():
        if zz == z and ids and ids[0] in cave_ground and not any(otb.blocks(i) for i in ids):
            out.add((x, y))
    return out


def reach(start, floor):
    seen, todo = {start}, [start]
    while todo:
        x, y = todo.pop()
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                q = (x + dx, y + dy)
                if q in floor and q not in seen:
                    seen.add(q)
                    todo.append(q)
    return seen


def wander(start, steps, free, rng, box):
    """A way from `start` through the rock: `steps` legs of 14 tiles, each turned towards where
    there's most room on that floor (nothing there within 25 tiles)."""
    x, y = start
    pts = [(x, y), (x, y - 6)]
    x, y, a = x, y - 6, -np.pi / 2
    for _ in range(steps):
        best = None
        for _try in range(12):
            b = a + rng.normal(0, 0.8)
            nx, ny = x + np.cos(b) * 14, y + np.sin(b) * 14
            if not (box[0] + 40 <= nx <= box[2] - 40 and box[1] + 40 <= ny <= box[3] - 40):
                continue
            room = free(int(nx), int(ny))
            if best is None or room > best[0]:
                best = (room, b, nx, ny)
        if best is None or best[0] < 0.3:
            break
        _, a, x, y = best
        pts.append((int(round(x)), int(round(y))))
    return pts


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--out')
    ap.add_argument('--spawns', default=os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml'))
    ap.add_argument('--only', nargs='*')
    ap.add_argument('--seed', type=int, default=11)
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    import autoborder
    import build_region_spawns as BRS
    brushes = autoborder.Brushes()
    otb = pvmap.Otb(os.path.join(DATA, 'items', 'items.otb'))
    cave_b, rock_b = brushes['cave'], brushes['mountain top ground']
    cave_ground = {i for i, c in cave_b.items}
    rock_ground = {i for i, c in rock_b.items}
    from walkcheck import Walker
    data = open(args.map, 'rb').read()
    names = [c for c in CAVES if not args.only or c in args.only]
    boxes = {c: (max(CAVES[c][2][0] - SEARCH, 2), max(CAVES[c][2][1] - SEARCH, 2), CAVES[c][2][0] + SEARCH, CAVES[c][2][1] + SEARCH)
             for c in names}
    # one read over them all (read_boxes gives a tile to one box only, and the boxes overlap)
    whole = johto_edit.read_boxes(data, {'all': (min(b[0] for b in boxes.values()), min(b[1] for b in boxes.values()),
                                                 max(b[2] for b in boxes.values()), max(b[3] for b in boxes.values()))})['all']
    edit = johto_edit.Edit(whole)
    known = set(BRS.server_monsters())
    released = set()
    for game in (BRS.SN, BRS.UN, 'johto', 'hoenn'):
        for place in BRS.ENCOUNTERS[game].values():
            for sub in place.values():
                for method, table in sub.items():
                    if method != 'levels':
                        released |= {BRS.MONSTER_NAMES.get(n, n) for n in table} & known
    species = BRS.Species(released)
    import spawn_audit
    levels = spawn_audit.monster_levels()
    add = []
    report = {}            # (written to build/story-caves.json: each new floor's box and the hole over it)
    for name in names:
        region, place, anchor, subs, steps = CAVES[name]
        game = {'Sinnoh': BRS.SN, 'Unova': BRS.UN, 'Johto': 'johto', 'Hoenn': 'hoenn'}[region]
        rng = np.random.default_rng(args.seed + zlib.crc32(name.encode()))
        box = boxes[name]
        tiles = {k: edit.get(k) for k in set(whole) | set(edit.ids)
                 if box[0] <= k[0] <= box[2] and box[1] <= k[1] <= box[3]}
        tiles = {k: v for k, v in tiles.items() if v}
        # the way down: in the cave's floor-8 chamber farthest from where you come in
        # the cave's style: Kanto's brown cave dirt, or the grey mountain-top ground of the mapper's
        # own Johto and Hoenn caves
        az = anchor[2] if len(anchor) > 2 else 8      # (a cave whose lower floor is reached from outside: its own floor)
        under = [k for k in tiles if k[2] == az and tiles[k] and brushes.by_item.get(tiles[k][0]) in (cave_b, rock_b)]
        def open_at(k):
            return k in tiles and not any(otb.blocks(i) for i in tiles[k])
        under = [k for k in under if open_at(k) and sum(open_at((k[0] + dx, k[1] + dy, k[2]))
                                                         for dx, dy in ((0, 1), (0, -1), (1, 0), (-1, 0))) >= 3]
        first = min(under, key=lambda k: np.hypot(k[0] - anchor[0], k[1] - anchor[1]))
        mountain = brushes.by_item.get(tiles[first][0]) is rock_b
        floor_ids = rock_ground if mountain else cave_ground
        # the cave as it is: everything a trainer reaches from there on floor 8 and below, by its
        # own stairs, holes and ladders; new floors go under its deepest
        walker = Walker(tiles, otb)        # (first: open floor, nothing on it blocks)
        seen, order = {first}, [first]
        todo = [first]
        while todo:
            x, y, zz = todo.pop()
            for dx, dy in ((0, 1), (0, -1), (1, 0), (-1, 0)):
                q = walker.dest((x + dx, y + dy, zz))
                if q not in seen and q[2] >= 8 and box[0] <= q[0] <= box[2] and box[1] <= q[1] <= box[3] \
                        and walker.standable(q):
                    seen.add(q)
                    order.append(q)
                    todo.append(q)
        z = max(k[2] for k in seen)
        start = next((k[0], k[1]) for k in order if k[2] == z)
        got = {(k[0], k[1]) for k in seen if k[2] == z and tiles[k][0] in floor_ids}
        inner = {p for p in got if all((p[0] + dx, p[1] + dy) in got for dx in (-2, -1, 0, 1, 2)
                                       for dy in (-2, -1, 0, 1, 2))}
        if not inner:          # (a narrow cave: any floor with floor on every side)
            inner = {p for p in got if all((p[0] + dx, p[1] + dy) in got for dx in (-1, 0, 1) for dy in (-1, 0, 1))}
        if not inner:
            print('  %s: no room in its floor %d for a way down' % (name, z))
            continue
        hole = max(inner, key=lambda p: np.hypot(p[0] - start[0], p[1] - start[1]))
        made = []
        for nth, sub in enumerate(subs):
            present = np.zeros((box[3] - box[1] + 1, box[2] - box[0] + 1), bool)
            for (x, y, zz) in tiles:
                if zz == z + 1 and box[0] <= x <= box[2] and box[1] <= y <= box[3]:
                    present[y - box[1], x - box[0]] = True
            for k in edit.ids:
                if k[2] == z + 1 and box[0] <= k[0] <= box[2] and box[1] <= k[1] <= box[3]:
                    present[k[1] - box[1], k[0] - box[0]] = True
            near = ndimage.uniform_filter(present.astype(float), size=51)

            def free(x, y):
                if not (box[0] <= x <= box[2] and box[1] <= y <= box[3]):
                    return 0
                return 1 - near[y - box[1], x - box[0]]

            table = species.table(BRS.t(game, place, sub), 'land')
            high = sum(w * levels.get(n, (0, 0))[0] for n, w in table.items()) / max(sum(table.values()), 1e-9) >= HIGH
            # the stairs under the way down: right under it, or (the grey caves' stairs, Johto's own
            # hole) a tile north of it
            mouth = (hole[0], hole[1] - 1, 'south', GREY_STAIRS) if mountain and not high else \
                (hole[0], hole[1], 'south')
            # (a few tries: a way that runs its earth into a cave already there is tried again)
            new = None
            for attempt in range(6):
                pts = wander(hole, steps, free, rng, box)
                if len(pts) < 4:
                    continue
                xs, ys = [p[0] for p in pts], [p[1] for p in pts]
                cave = {'name': '%s (%s)' % (name, sub), 'mouths': [mouth], 'path': pts, 'style': 'mountain' if mountain else None,
                        'rooms': C._rooms(pts, rng) + [(pts[-1][0], pts[-1][1], 8)], 'size': 'big',
                        'box': (max(min(xs) - 34, box[0] + 2), max(min(ys) - 34, box[1] + 2),
                                min(max(xs) + 34, box[2] - 2), min(max(ys) + 34, box[3] - 2))}
                try:
                    new = C.build_cave(cave, brushes, present, rng, box, z=z + 1)
                    break
                except AssertionError as e:
                    import traceback
                    why = traceback.format_exc().strip().splitlines()[-3:]
            if new is None:
                print('  %s: no floor %d (%s)' % (name, z + 1, why if attempt is not None and 'why' in dir() else ''))
                break
            hx, hy = hole
            for k, t in new.items():
                edit.copy(k, t)
                tiles[k] = johto_edit.ids_of(t)
            if high:
                # a floor for strong trainers: a hole (Kanto's in the cave dirt, or Johto's grey one in a
                # grey cave), and under it a hole in the roof (a rope spot, grey in a grey cave) to climb back with a rope
                ids = edit.get((hx, hy, z))
                if mountain:
                    edit.set((hx, hy, z), [JOHTO_HOLE])
                else:
                    edit.set((hx, hy, z), ids[:1] + [i for i in ids[1:] if i in brushes.border_item_ids] + [HOLE_DOWN])
                spot = GREY_ROPE_SPOT if mountain else ROPE_SPOT
                edit.set((hx, hy, z + 1), [spot])
                tiles[(hx, hy, z + 1)] = [spot]
            elif mountain:
                # a floor new trainers reach, in a grey cave: Johto's own hole, the grey stone stairs a
                # tile north of it below (as the Whirl Islands' are)
                edit.set((hx, hy, z), [JOHTO_HOLE])
            else:
                # a floor new trainers reach: a way down with stairs, Kanto's ringed hole and its
                # earthen stairs under it
                edit.set((hx, hy, z), [C.HOLE])
                for (dx, dy), ring in C.HOLE_RING.items():
                    ids = edit.get((hx + dx, hy + dy, z))
                    edit.set((hx + dx, hy + dy, z), ids[:1] + [i for i in ids[1:] if i in brushes.border_item_ids] + [ring])
            # its Pokemon: the game's floor, at Kanto's cave rate
            mine = {(k[0], k[1]) for k in new}
            open_ = sorted(p for p in walkable_floor(tiles, z + 1, otb, floor_ids)
                           if p in mine and abs(p[0] - hx) + abs(p[1] - hy) > 4)
            n = int(round(len(open_) * RATE / 1000))
            if table and open_:
                names_, w = zip(*sorted(table.items()))
                w = np.array(w) / sum(w)
                for i in rng.choice(len(open_), size=min(n, len(open_)), replace=False):
                    add.append(((open_[i][0], open_[i][1], z + 1),
                                [('monster', str(rng.choice(names_, p=w)), 0, 0)]))
            made.append((z + 1, len(open_), n, sorted(table, key=lambda s: -table[s])[:5], 'rope' if high else 'stairs'))
            report.setdefault(name, {})[z + 1] = [min(k[0] for k in new), min(k[1] for k in new),
                                                  max(k[0] for k in new), max(k[1] for k in new), hx, hy]
            # the next floor's way down: in this floor's last chamber
            z += 1
            if nth < len(subs) - 1:
                fl = walkable_floor(tiles, z, otb, floor_ids) & mine
                inner = {p for p in fl if all((p[0] + dx, p[1] + dy) in fl for dx in (-2, -1, 0, 1, 2)
                                              for dy in (-2, -1, 0, 1, 2)) and abs(p[0] - hx) + abs(p[1] - hy) > 20}
                if not inner:
                    print('  %s: no room on floor %d for a way down' % (name, z))
                    break
                end = pts[-1]
                hole = min(inner, key=lambda p: np.hypot(p[0] - end[0], p[1] - end[1]))
        print('%-14s %s' % (name, '; '.join('floor %d (%s): %d tiles, %d Pokemon (%s)' % (zz, way, n_, k, ', '.join(sp))
                                             for zz, n_, k, sp, way in made)))
    import json
    os.makedirs(os.path.join(ROOT, 'build'), exist_ok=True)
    json.dump(report, open(os.path.join(ROOT, 'build', 'story-caves.json'), 'w'), indent=1, default=int)
    if args.dry_run:
        return
    new, remove = edit.tiles()
    pvmap.write_map(data, args.out or args.map, new, remove)
    src = open(args.spawns, encoding='latin-1').read()
    open(args.spawns, 'w', encoding='latin-1').write(johto_edit.edit_spawns(src, lambda *a: False, add))
    print('wrote', args.out or args.map)


if __name__ == '__main__':
    main()
