#!/usr/bin/env python3
"""The Ranger Club's booth, copied from Saffron into the towns of Johto, Sinnoh and Unova (and the Hoenn
towns that have none), next to each town's Pokemon Center, with a "Ranger Club" NPC in it.

    scripts/mapper/build_ranger_shacks.py [--map mapper/map/dev.otbm] [--out ...] [--only TOWN ...]
                                          [--preview DIR] [--dry-run]

- The booth is Saffron's (Dan Lambert's): a 4x4 wooden booth on the town's ground, a counter and its
  ranger inside, its red roof a floor up. Every Kanto city but Pallet has one; the other regions get
  one in every town but their starting town, as Kanto does.
- In each town it goes on grass on the town's outskirts (about as far out as its outer houses), a
  few steps off a path, never on a street or sidewalk, in the town's middle or in front of the
  Pokemon Center or any door, with the town still joined up round it: every house door and the
  booth's doorways reached from the town's middle.
- Writes build/ranger-shacks.json (town: the ranger's place) and, unless --dry-run, the map and the
  "Ranger Club" NPCs in map-spawn.xml.
"""
import argparse
import json
import os
import re
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
from walkcheck import Walker  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
DATA = os.path.join(ROOT, 'core', 'server', 'data')
SOURCE = (3940, 469, 7)        # Saffron's booth: its north-west corner
SIZE = 4
RANGER = (1, 2)                # where its ranger stands in it
FLOOR = 405                    # the booth's floor (its walls stand on the town's own ground)
ROOF = [(x, y) for x in range(SIZE) for y in range(1, SIZE)]     # its roof, a floor up
DOORWAYS = [((2, 0), (2, -1)), ((0, 2), (-1, 2)), ((3, 2), (4, 2)), ((2, 3), (2, 4))]   # (in it, outside)
SEARCH = 60
NPC = 'Ranger Club'
STARTERS = {'New Bark', 'Littleroot', 'Twinleaf', 'Nuvema'}
SKIP = {'Mandarin South 03'}
REGIONS = ('Johto', 'Hoenn', 'Sinnoh', 'Unova')
GRASS = {'grass', 'grass (alternate border)', 'lawn', 'jungle grass', 'dried grass', 'snow'}
_BR = []


def BRUSHES():
    if not _BR:
        import autoborder
        _BR.append(autoborder.Brushes())
    return _BR[0]


def towns_of(data):
    out = {}
    for ev, kind, depth, a, b, *r in pvmap.walk(data):
        if ev == 'open' and kind == pvmap.TOWN:
            p = pvmap.unescape(data[a:b])
            n = struct.unpack_from('<H', p, 4)[0]
            out[p[6:6 + n].decode('latin-1')] = struct.unpack_from('<HHB', p, 6 + n)
    return out


def npcs(spawns, names):
    for m in re.finditer(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"[^>]*>(.*?)</spawn>', spawns, re.S):
        for n in re.finditer(r'<npc name="([^"]*)" x="(-?\d+)" y="(-?\d+)" z="(\d+)"', m.group(4)):
            if n.group(1) in names:
                yield n.group(1), (int(m.group(1)) + int(n.group(2)), int(m.group(2)) + int(n.group(3)), int(n.group(4)))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--spawns', default=os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml'))
    ap.add_argument('--out')
    ap.add_argument('--only', nargs='*')
    ap.add_argument('--preview')
    ap.add_argument('--dry-run', action='store_true')
    ap.add_argument('--tidy', action='store_true',
                    help="only clear round the booths already placed (build/ranger-shacks.json)")
    args = ap.parse_args()
    from spawn_audit import region_of
    otb = pvmap.Otb(os.path.join(DATA, 'items', 'items.otb'))
    data = open(args.map, 'rb').read()
    spawns = open(args.spawns, encoding='latin-1').read()
    towns = towns_of(data)
    if args.tidy:
        return tidy(args, data)
    rangers = [p for _, p in npcs(spawns, {NPC}) if region_of(p[0], p[1]) in REGIONS]
    joys = [p for _, p in npcs(spawns, {'Nurse Joy'})]
    houses_xml = open(os.path.join(ROOT, 'mapper', 'map', 'map-house.xml')).read()
    entries = [(m.group(1), int(m.group(2)), int(m.group(3))) for m in
               re.finditer(r'name="([^"]+)" houseid="\d+" entryx="(\d+)" entryy="(\d+)"', houses_xml)]

    names = sorted(t for t, (x, y, z) in towns.items()
                   if region_of(x, y) in REGIONS and t not in STARTERS and t not in SKIP
                   and (not args.only or t in args.only)
                   and not any(abs(r[0] - x) <= 60 and abs(r[1] - y) <= 60 for r in rangers))
    sx, sy, sz = SOURCE
    src = johto_edit.read_boxes(data, {'s': (sx, sy, sx + SIZE - 1, sy + SIZE - 1)})['s']
    booth = {}      # (dx, dy, dz): ids  (its walls without the ground under them)
    for (x, y, z), t in src.items():
        ids = johto_edit.ids_of(t)
        if z == sz:
            ids = ids[1:] if ids[0] != FLOOR else ids
        elif z == sz - 1 and (x - sx, y - sy) in ROOF:
            pass
        else:
            continue
        booth[(x - sx, y - sy, z - sz)] = ids
    boxes = {}
    for t in names:
        x, y, z = towns[t]
        boxes[t] = (x - SEARCH - 20, y - SEARCH - 20, x + SEARCH + 20, y + SEARCH + 20)
    reads = johto_edit.read_boxes(data, boxes)
    whole = {}
    for r in reads.values():
        whole.update(r)
    edit = johto_edit.Edit(whole)
    report, add, placed = {}, [], {}
    for town in names:
        tx, ty, tz = towns[town]
        tiles = reads[town]
        roofed = lambda x, y: any((x, y, z) in t for z in range(tz - 3, tz))  # noqa: E731
        t = {k: johto_edit.ids_of(v) for k, v in tiles.items()}
        w = Walker(t, otb)
        box = boxes[town]
        start = (tx, ty, tz) if w.standable((tx, ty, tz)) else \
            min((k for k in t if k[2] == tz and w.standable(k)), key=lambda k: abs(k[0] - tx) + abs(k[1] - ty))
        reach = {(p[0], p[1]) for p in w.reach(start, box) if p[2] == tz}
        joy = min((j for j in joys if j[2] <= tz and abs(j[0] - tx) <= 40 and abs(j[1] - ty) <= 40),
                  key=lambda j: abs(j[0] - tx) + abs(j[1] - ty), default=None)
        anchor = (joy[0], joy[1]) if joy else (tx, ty)
        # the Pokemon Centers: the roofed ground round each Nurse Joy; their doors: the ground outside
        # that their floor opens onto. The booth keeps well away from both.
        pc, door_out = set(), set()
        for j in joys:
            if not (box[0] <= j[0] <= box[2] and box[1] <= j[1] <= box[3] and tz - 2 <= j[2] <= tz):
                continue
            todo = [(j[0], j[1])]
            pc.add(todo[0])
            while todo:
                x_, y_ = todo.pop()
                for ex, ey in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    q = (x_ + ex, y_ + ey)
                    if q not in pc and roofed(*q) and abs(q[0] - j[0]) <= 25 and abs(q[1] - j[1]) <= 25:
                        pc.add(q)
                        todo.append(q)
        door_out = {(x_ + ex, y_ + ey) for (x_, y_) in pc if (x_, y_) in reach
                    for ex, ey in ((1, 0), (-1, 0), (0, 1), (0, -1))
                    if (x_ + ex, y_ + ey) in reach and (x_ + ex, y_ + ey) not in pc}
        doors = [(e[1], e[2]) for e in entries if box[0] <= e[1] <= box[2] and box[1] <= e[2] <= box[3]]
        doors = [d for d in doors if d in reach or (d[0], d[1] + 1) in reach]

        near_joys = [j for j in joys if j[2] == tz and box[0] <= j[0] <= box[2] and box[1] <= j[1] <= box[3]]
        town_doors = [(e[1], e[2]) for e in entries if e[0].startswith(town)] or doors or [(tx, ty)]
        mx = sum(d[0] for d in town_doors) / len(town_doors)
        my = sum(d[1] for d in town_doors) / len(town_doors)
        dists = sorted(((d[0] - mx) ** 2 + (d[1] - my) ** 2) ** 0.5 for d in town_doors)
        radius = max(10.0, dists[int(len(dists) * 0.85)] if len(dists) > 1 else 12.0)

        def brush(x, y):
            ids = t.get((x, y, tz))
            b = BRUSHES().by_item.get(ids[0]) if ids else None
            return b.name if b else None

        def free(x, y):
            if (x, y) not in reach or tiles[(x, y, tz)].house_id or brush(x, y) not in GRASS:
                return False
            if any((x, y, z) in t for z in range(tz - 3, tz)):
                return False
            ids = t[(x, y, tz)]
            return not any(otb.blocks(i) for i in ids[1:])

        # the town's paths and streets: the walkable ground that isn't grass
        paths = {p for p in reach if brush(*p) not in GRASS}

        def joined(covered, outs):
            todo = [(start[0], start[1])]
            seen = set(todo)
            while todo:
                x_, y_ = todo.pop()
                for ex, ey in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    q = (x_ + ex, y_ + ey)
                    if q in reach and q not in covered and q not in seen:
                        seen.add(q)
                        todo.append(q)
            ok = lambda d: d in seen or (d[0], d[1] + 1) in seen  # noqa: E731
            return all(ok(d) for d in doors) and sum(o in seen for o in outs) >= 2 and outs[3] in seen

        def place(gap, inner, outer):
            cands = []
            for x0 in range(int(mx) - SEARCH, int(mx) + SEARCH):
                for y0 in range(int(my) - SEARCH, int(my) + SEARCH):
                    foot = [(x0 + a, y0 + b) for a in range(SIZE) for b in range(SIZE)]
                    if not all(free(*p) for p in foot):
                        continue
                    if any((x0 + a, y0 + b, tz - 1) in t for (a, b) in ROOF):
                        continue
                    # clear of the Pokemon Center and of every door: not in front of anything
                    if any(max(abs(p[0] - q[0]), abs(p[1] - q[1])) < 5 for p in foot for q in pc | door_out):
                        continue
                    # and from the Nurse Joys themselves (a Center whose roof isn't a floor up shows none)
                    if any(max(abs(p[0] - j[0]), abs(p[1] - j[1])) < 10 for p in foot for j in near_joys):
                        continue
                    if any(max(abs(p[0] - q[0]), abs(p[1] - q[1])) < 3 for p in foot for q in doors):
                        continue
                    # room round it: no building close by (three tiles if it can), ground to walk round it
                    near = [(x0 + a, y0 + b) for a in range(-gap, SIZE + gap) for b in range(-gap, SIZE + gap)
                            if not (0 <= a < SIZE and 0 <= b < SIZE)]
                    if any(roofed(*q) or (q[0], q[1], tz) in tiles and tiles[(q[0], q[1], tz)].house_id for q in near):
                        continue
                    ring1 = [(x0 + a, y0 + b) for a in range(-1, SIZE + 1) for b in range(-1, SIZE + 1)
                             if not (0 <= a < SIZE and 0 <= b < SIZE)]
                    if sum(q in reach for q in ring1) < len(ring1) - 3:
                        continue
                    around = [(x0 + a, y0 + b) for a in range(-3, SIZE + 3) for b in range(-3, SIZE + 3)
                              if not (0 <= a < SIZE and 0 <= b < SIZE)]
                    open_ = sum(1 for q in around if brush(*q) in GRASS and q in reach) / len(around)
                    outs = [(x0 + o[0], y0 + o[1]) for _, o in DOORWAYS]
                    front = outs[3]
                    road = min((max(abs(front[0] - q[0]), abs(front[1] - q[1])) for q in paths
                                if abs(front[0] - q[0]) <= 6 and abs(front[1] - q[1]) <= 6), default=99)
                    if road > 5 or road < 1:
                        continue
                    # on the town's outskirts: out about as far as its outer houses, not in its middle
                    d = ((x0 + 1.5 - mx) ** 2 + (y0 + 1.5 - my) ** 2) ** 0.5
                    if d < inner * radius or d > radius + outer:
                        continue
                    # out in the open: few buildings round it
                    wide = [(x0 + a, y0 + b) for a in range(-7, SIZE + 7) for b in range(-7, SIZE + 7)]
                    crowd = sum(1 for q in wide if roofed(*q)) / len(wide)
                    cands.append((abs(d - radius) + 1.5 * road + 12 * (1 - open_) + 40 * crowd, x0, y0, foot, outs))
            for c in sorted(cands)[:300]:
                if any(abs(c[1] - p[0]) < 12 and abs(c[2] - p[1]) < 12 for p in placed.values()):
                    continue
                if joined(set(c[3]), c[4]):
                    return c
            return None

        best = None
        for gap, inner, outer in ((3, 0.6, 12), (2, 0.6, 22), (1, 0.5, 28), (1, 0.25, 28)):
            best = place(gap, inner, outer)
            if best:
                break
        if best is None:
            print('%-16s no room for the booth' % town)
            continue
        _, x0, y0, foot, outs = best
        placed[town] = (x0, y0)
        for (a, b, dz), ids in booth.items():
            k = (x0 + a, y0 + b, tz + dz)
            if dz == 0:
                cur = edit.get(k)
                if ids and ids[0] == FLOOR:
                    edit.set(k, ids)
                else:
                    edit.set(k, cur[:1] + [i for i in cur[1:] if not otb.blocks(i) and i in _borders()] + ids)
            else:
                edit.set(k, ids)
        clear_around(edit, x0, y0, tz)
        ranger = (x0 + RANGER[0], y0 + RANGER[1], tz)
        report[town] = {'ranger': list(ranger), 'booth': [x0, y0, tz], 'pokemon_center': list(joy) if joy else None}
        add.append((ranger, [('npc', NPC, 0, 0)]))
        print('%-16s booth at (%d,%d,%d), %.0f tiles out (outer houses at %.0f)' % (
            town, x0, y0, tz, ((x0 + 1.5 - mx) ** 2 + (y0 + 1.5 - my) ** 2) ** 0.5, radius))
    os.makedirs(os.path.join(ROOT, 'build'), exist_ok=True)
    path = os.path.join(ROOT, 'build', 'ranger-shacks.json')
    every = json.load(open(path)) if args.only and os.path.exists(path) else {}
    every.update(report)
    json.dump(every, open(path, 'w'), indent=1)
    if args.preview:
        preview(args.preview, report, whole, edit)
    if args.dry_run:
        return
    out = args.out or args.map
    new, remove = edit.tiles()
    pvmap.write_map(data, out, new, remove)
    print('wrote', out)
    open(args.spawns, 'w', encoding='latin-1').write(johto_edit.edit_spawns(spawns, lambda *a: False, add))


_B = None


def around(x0, y0, z):
    """The ground round the booth that is kept clear: a tile all round it, two in front of its doorways."""
    out = {(x0 + a, y0 + b, z) for a in range(-1, SIZE + 1) for b in range(-1, SIZE + 1)
           if not (0 <= a < SIZE and 0 <= b < SIZE)}
    for (ia, ib), (oa, ob) in DOORWAYS:
        out.add((x0 + oa + (oa - ia), y0 + ob + (ob - ib), z))
    return out


_NAMES = {}


def item_names():
    if not _NAMES:
        xml = open(os.path.join(DATA, 'items', 'items.xml'), encoding='latin-1').read()
        for m in re.finditer(r'<item (?:id="(\d+)"|fromid="(\d+)" toid="(\d+)")[^>]*?name="([^"]*)"', xml):
            a = int(m.group(1) or m.group(2))
            b = int(m.group(1) or m.group(3))
            for i in range(a, b + 1):
                _NAMES[i] = m.group(4).lower()
    return _NAMES


LITTER = {'stone', 'stones', 'small stone', 'small stones', 'snowy stone', 'pebbles', 'debris', 'branches',
          'mushrooms', 'brown mushroom', 'snow drift'}
BOULDERS = {'rocks'}     # cleared too where they stand on grass (not on a cliff or a shore)


def clear_around(edit, x0, y0, z):
    """Nothing in front of its doorways or against its walls: no rocks, bushes, trees or tufts, only the
    ground and its borders; and no rocks or litter within three tiles of it either."""
    gone = []
    names = item_names()
    near = around(x0, y0, z)
    for a in range(-3, SIZE + 3):
        for b in range(-3, SIZE + 3):
            k = (x0 + a, y0 + b, z)
            cur = edit.get(k)
            if k in near or not cur or (0 <= a < SIZE and 0 <= b < SIZE):
                continue
            ground = BRUSHES().by_item.get(cur[0])
            on_grass = ground is not None and ground.name in GRASS
            keep = cur[:1] + [i for i in cur[1:] if names.get(i, '') not in LITTER
                              and not (on_grass and names.get(i, '') in BOULDERS)]
            if keep != cur:
                gone += [i for i in cur[1:] if i not in keep]
                edit.set(k, keep)
    for k in sorted(around(x0, y0, z)):
        cur = edit.get(k)
        if not cur:
            continue
        keep = cur[:1] + [i for i in cur[1:] if i in _borders()]
        if keep != cur:
            gone += [i for i in cur[1:] if i not in keep]
            edit.set(k, keep)
    return gone


def _borders():
    global _B
    if _B is None:
        import autoborder
        _B = autoborder.Brushes().border_item_ids
    return _B


def tidy(args, data):
    report = json.load(open(os.path.join(ROOT, 'build', 'ranger-shacks.json')))
    boxes = {t: (r['booth'][0] - 14, r['booth'][1] - 11, r['booth'][0] + SIZE + 13, r['booth'][1] + SIZE + 10)
             for t, r in report.items()}
    reads = johto_edit.read_boxes(data, boxes)
    whole = {}
    for r in reads.values():
        whole.update(r)
    edit = johto_edit.Edit(whole)
    for town, r in sorted(report.items()):
        gone = clear_around(edit, *r['booth'])
        if gone:
            print('%-16s cleared %s' % (town, ' '.join(map(str, gone))))
    if args.preview:
        preview(args.preview, report, whole, edit)
    if not args.dry_run:
        new, remove = edit.tiles()
        pvmap.write_map(data, args.out or args.map, new, remove)
        print('wrote', args.out or args.map)


def preview(folder, report, whole, edit):
    from PIL import Image, ImageDraw, ImageFont
    from render import Renderer
    R = Renderer(os.path.join(DATA, 'items', 'items.otb'),
                 os.path.join(ROOT, 'core/client-legacy/data/things/data.dat'),
                 os.path.join(ROOT, 'core/client-legacy/data/things/data.spr'))
    font = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 13)
    os.makedirs(folder, exist_ok=True)
    for town, r in report.items():
        x0, y0, z = r['booth']
        bx = (x0 - 13, y0 - 10, x0 + SIZE + 12, y0 + SIZE + 9)
        keys = [k for k in set(whole) | set(edit.ids) if bx[0] - 3 <= k[0] <= bx[2] + 3 and bx[1] - 3 <= k[1] <= bx[3] + 3]
        old = {k: johto_edit.ids_of(whole[k]) for k in keys if k in whole}
        new = {k: edit.get(k) for k in keys}
        ims = []
        for label, tiles, up in (('before', old, True), ('after', new, True), ('inside', new, False)):
            im = R.render(tiles, *bx, z, upper=up).convert('RGB')
            im = im.resize((im.width * 2 // 3, im.height * 2 // 3))
            c = Image.new('RGB', (im.width, im.height + 18), (24, 26, 32))
            c.paste(im, (0, 18))
            ImageDraw.Draw(c).text((4, 2), '%s %s' % (town, label), fill='white', font=font)
            ims.append(c)
        o = Image.new('RGB', (sum(i.width + 8 for i in ims), ims[0].height), (14, 15, 18))
        x = 0
        for i in ims:
            o.paste(i, (x, 0))
            x += i.width + 8
        o.save(os.path.join(folder, town.replace(' ', '-') + '.png'))


if __name__ == '__main__':
    main()
