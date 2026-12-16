#!/usr/bin/env python3
"""Professor Oak's lab, copied into the new regions' starting towns for their professors
(Elm, Birch, Rowan, Juniper), who give Oak's missions (lib/ps/config/questAliases.lua).

    scripts/mapper/build_labs.py [--map mapper/map/dev.otbm] [--out ...] [--only TOWN ...]
                                 [--preview DIR] [--dry-run]

- The lab is Pallet's: every tile under its roof, from its basement to its roof, a floor lower
  than in Pallet (Pallet stands a floor up, on 6; the new towns are on 7). Its activation tiles
  (Pallet's "talk to Oak first" check) are left out.
- In each town it goes where it fits nearest the town's middle: on open ground (grass, lawn, sand),
  clear of houses, roads and anything above or below it, a tile of open ground round it, its door
  facing open ground a trainer reaches from the town's middle. Trees and bushes on its spot go.
- Writes build/labs.json: each town's offset from Pallet's lab, so the NPCs (the professor where Oak
  stands, the seal teacher where Doroty stands) go to the same places in it.
"""
import argparse
import json
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import autoborder  # noqa: E402
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
from walkcheck import Walker  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
DATA = os.path.join(ROOT, 'core', 'server', 'data')
SOURCE_BOX = (3316, 796, 3346, 820)
ROOF_BOX = (3320, 801, 3343, 818)      # the lab's roof and upper floor lie in here (not the shed to its north)
OAK = (3337, 809, 6)
DOROTY = (3331, 807, 6)
ACTIVATION_TILE = 23563
SEARCH = 55
YARD_BRUSHES = ('grass', 'dirt', 'lawn', 'sand')
PEN = (3341, 801, 3352, 818)   # the pen beside the lab, in Pallet's coordinates (its fence round the edge)
TOWN_MARGIN = 30
TOWN_MARGIN_OF = {"Nuvema": 45}   # (Nuvema is three houses: its lab goes on its edge)
HOUSE_GAP = 2          # tiles between the lab or its pen and any other building
MAX_PATH_COVERED = 30  # path tiles the lab and its pen may cover (the town must still join up round it)   # the lab stands within this far of the town's houses' doors
HOUSE_ENTRIES = []  # (house, entry x, entry y) from map-house.xml
TOWNS = {   # town: (its middle, the professor)
    'New Bark': ((2717, 805), 'Professor Elm'),
    'Littleroot': ((513, 1832), 'Professor Birch'),
    'Sandgem': ((825, 3305), 'Professor Rowan'),
    'Nuvema': ((1256, 858), 'Professor Juniper'),
}
OPEN_BRUSHES = ('grass', 'sand', 'lawn', 'dirt')
PATH_COST = 6     # a dirt tile it covers costs this much: the towns' paths are dirt, so it keeps off them


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--out')
    ap.add_argument('--only', nargs='*')
    ap.add_argument('--preview')
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    otb = pvmap.Otb(os.path.join(DATA, 'items', 'items.otb'))
    brushes = autoborder.Brushes()
    data = open(args.map, 'rb').read()
    import re
    houses_xml = open(os.path.join(os.path.dirname(args.map), 'map-house.xml')).read() if \
        os.path.exists(os.path.join(os.path.dirname(args.map), 'map-house.xml')) else \
        open(os.path.join(ROOT, 'mapper', 'map', 'map-house.xml')).read()
    HOUSE_ENTRIES.extend((m.group(1), int(m.group(2)), int(m.group(3))) for m in
                         re.finditer(r'name="([^"]+)" houseid="\d+" entryx="(\d+)" entryy="(\d+)"', houses_xml))
    src = johto_edit.read_boxes(data, {'s': SOURCE_BOX})['s']
    x0, y0, x1, y1 = ROOF_BOX
    foot = {(x, y) for (x, y, z) in src if z <= 5 and x0 <= x <= x1 and y0 <= y <= y1}
    lab = {k: t for k, t in src.items() if (k[0], k[1]) in foot and 2 <= k[2] <= 7}
    # the doors: the lab's floor tiles a trainer steps out of it from (Oak's floor, to ground outside)
    ids = {k: johto_edit.ids_of(t) for k, t in src.items()}
    w = Walker(ids, otb)
    inside = {p for p in w.reach(OAK, SOURCE_BOX) if (p[0], p[1]) in foot and p[2] == 6}
    doors = sorted({(x, y) for (x, y, z) in inside
                    for dx, dy in ((0, 1), (0, -1), (1, 0), (-1, 0))
                    if (x + dx, y + dy) not in foot and w.standable((x + dx, y + dy, 6))})
    # the professor's yard: a fenced pen on the lab's east side, its east doors opening into it, for
    # the professor's Pokemon (Pallet's lab opens onto Oak's fenced reserve the same way)
    px0, py0, px1, py1 = PEN
    pen = {(x, y) for x in range(px0, px1 + 1) for y in range(py0, py1 + 1)} - foot
    fence = {}
    for x in range(px0, px1 + 1):
        for y in range(py0, py1 + 1):
            if (x, y) in foot:
                continue
            if (x, y) == (px0, py0):
                fence[(x, y)] = 1533
            elif y == py0:
                fence[(x, y)] = 1536
            elif (x, y) == (px1, py1):
                fence[(x, y)] = 1535
            elif y == py1:
                fence[(x, y)] = 1534 if x == px0 else 1536
            elif x in (px0, px1):
                fence[(x, y)] = 1534
    # its front door: the porch on its south side (the side doors open onto its yard)
    front = [d_ for d_ in doors if d_[1] >= max(p[1] for p in doors) - 1]
    print('lab: %d tiles round, %d tiles in all, doors %s, front %s' % (len(foot), len(lab), doors, front))
    names = [t for t in TOWNS if not args.only or t in args.only]
    report = {}
    edit = None
    reads = {}
    for town in names:
        (cx, cy), prof = TOWNS[town]
        reads[town] = johto_edit.read_boxes(data, {'t': (cx - SEARCH - 25, cy - SEARCH - 20, cx + SEARCH + 25, cy + SEARCH + 20)})['t']
    whole = {}
    for r in reads.values():
        whole.update(r)
    edit = johto_edit.Edit(whole)
    before = {}
    for town in names:
        (cx, cy), prof = TOWNS[town]
        t = {k: johto_edit.ids_of(v) for k, v in reads[town].items()}
        tw = Walker(t, otb)
        houses = {(k[0], k[1]) for k, v in reads[town].items() if v.house_id}
        # buildings and their roofs, and a margin round them: the lab keeps clear of them
        built = {(k[0], k[1]) for k, v in reads[town].items() if v.house_id or k[2] < 7}
        near_built = {(x + a, y + b) for (x, y) in built for a in range(-HOUSE_GAP, HOUSE_GAP + 1)
                      for b in range(-HOUSE_GAP, HOUSE_GAP + 1)}
        centre = min((k for k in t if k[2] == 7 and tw.standable(k)), key=lambda k: (k[0] - cx) ** 2 + (k[1] - cy) ** 2)
        reach = {(p[0], p[1]) for p in tw.reach(centre, (cx - SEARCH - 25, cy - SEARCH - 20, cx + SEARCH + 25, cy + SEARCH + 20)) if p[2] == 7}

        def ground_ok(x, y):
            ids_ = t.get((x, y, 7))
            if not ids_ or (x, y) in houses:
                return None
            b = brushes.by_item.get(ids_[0])
            if not b or not any(w_ in b.name for w_ in OPEN_BRUSHES) or 'road' in b.name:
                return None
            if any(t.get((x, y, z)) for z in range(0, 7)) or t.get((x, y, 8)):
                return None
            return (sum(1 for i in ids_[1:] if otb.blocks(i)), 1 if 'dirt' in b.name else 0)

        # the town's streets, and its houses' doors: the lab goes in among them, its front door on a
        # street, in line with the houses along it
        import build_region_ports as P
        PB, natural = P.brushes_and_nature()
        tbox = (cx - SEARCH - 25, cy - SEARCH - 20, cx + SEARCH + 25, cy + SEARCH + 20)
        tw0 = P.Town(reads[town], tbox, PB, 'dirt', (cx, cy), 7)
        street = {(gx + tbox[0], gy + tbox[1]) for gy, gx in zip(*np.nonzero(tw0.paved))}
        entries = [e for e in HOUSE_ENTRIES if e[0].startswith(town)]
        margin = TOWN_MARGIN_OF.get(town, TOWN_MARGIN)
        hx0, hx1 = min(e[1] for e in entries) - margin, max(e[1] for e in entries) + margin
        hy0, hy1 = min(e[2] for e in entries) - margin, max(e[2] for e in entries) + margin

        def street_near(p, covered=()):
            return min((max(abs(p[0] - q[0]), abs(p[1] - q[1])) for q in street if q not in covered
                        if abs(p[0] - q[0]) <= 12 and abs(p[1] - q[1]) <= 12), default=99)

        best = None
        cands = []
        lx, ly = OAK[0], OAK[1]
        # the town's walkable ground on its floor, and the houses' doors it must still reach
        walk2 = {(p[0], p[1]) for p in reach}
        doors_in = [(e[1], e[2]) for e in entries]

        def joined(covered, door):
            # every house door (the tile in front of it) and the lab's door reached from the town's middle
            todo = [(centre[0], centre[1])]
            seen_ = set(todo)
            while todo:
                x_, y_ = todo.pop()
                for ex_, ey_ in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    q = (x_ + ex_, y_ + ey_)
                    if q in walk2 and q not in covered and q not in seen_:
                        seen_.add(q)
                        todo.append(q)
            need = [door] + [d_ for d_ in doors_in if d_ in walk2 or (d_[0], d_[1] + 1) in walk2]
            return all(d_ in seen_ or (d_[0], d_[1] + 1) in seen_ for d_ in need)
        for dx in range(cx - SEARCH - lx, cx + SEARCH - lx + 1):
            for dy in range(cy - SEARCH - ly, cy + SEARCH - ly + 1):
                cost = paths = 0
                ok = True
                for (x, y) in foot | pen:
                    if (x + dx, y + dy) in near_built:
                        ok = False
                        break
                    g = ground_ok(x + dx, y + dy)
                    if g is None or (g[1] and (x, y) in pen):    # (no path runs through the pen)
                        ok = False
                        break
                    cost += g[0]
                    paths += g[1]
                    if paths > MAX_PATH_COVERED:
                        ok = False
                        break
                if not ok:
                    continue
                ring = {(x + ex, y + ey) for (x, y) in foot | pen for ex in (-1, 0, 1) for ey in (-1, 0, 1)} - \
                    (foot | pen)
                ring = {(x + dx, y + dy) for (x, y) in ring}
                if any(ground_ok(x, y) is None for x, y in ring):
                    continue
                if not all(hx0 <= x + dx <= hx1 and hy0 <= y + dy <= hy1 for (x, y) in foot | pen):
                    continue
                outs = [(x + dx, y + dy + 1) for (x, y) in front if (x, y + 1) not in foot]
                outs = [o for o in outs if o in reach]
                if not outs:
                    continue
                covered = {(x + dx, y + dy) for (x, y) in foot | pen}
                door = min(outs, key=lambda o: street_near(o, covered))
                near = street_near(door, covered)
                if near > 12:
                    continue
                # in line with the houses along the street: their doors' row
                rows = [abs(door[1] - 1 - e[2]) for e in entries if abs(e[1] - door[0]) <= 30]
                row = min(rows) if rows else 6
                score = 8 * near + 0.6 * np.hypot(door[0] - cx, door[1] - cy) + 3 * cost + 1.5 * paths + 1.5 * min(row, 6)
                cands.append((score, dx, dy, cost, door, near, paths))
        for c in sorted(cands)[:400]:
            covered = {(x + c[1], y + c[2]) for (x, y) in foot | pen}
            if joined(covered, c[4]):
                best = c
                break
        if best is None:
            print('%-11s no room for the lab (%d places tried)' % (town, len(cands)))
            continue
        _, dx, dy, cost, door = best[:5]
        before[town] = (dx, dy)
        # the lab's own ground round it (the dirt patch at its porch, the grass under its eaves) is laid
        # as the town's ground and blended in: the town's grass, Pallet's dirt as dirt, its borders redone
        # with the town round it; what stands on it (crates, the woodpile) comes along
        import build_region_ports as P
        PB, natural = P.brushes_and_nature()
        yard = {}
        for (x, y, z), tile in lab.items():
            k = (x + dx, y + dy, z + 1)
            ids = [i for i in johto_edit.ids_of(tile) if i != ACTIVATION_TILE]
            b = PB.by_item.get(ids[0]) if ids else None
            if z == 6 and b is not None and b.name in YARD_BRUSHES:
                cur = edit.get(k)
                here = PB.by_item.get(cur[0]) if cur else None
                if b.name == 'dirt':
                    brush, ground = b, ids[0]
                elif here is not None and here.name in YARD_BRUSHES:
                    brush, ground = here, cur[0]
                else:
                    brush, ground = b, ids[0]
                extras = [i for i in ids[1:] if i not in natural]
                edit.set(k, [ground] + extras, src=tile)
                yard[(k[0], k[1])] = brush
                continue
            edit.copy(k, tile)
            edit.set(k, ids, src=tile, flags=tile.flags)
        # the pen's fence; inside it the town's own ground, its trees and bushes kept
        for (x, y), item in fence.items():
            k = (x + dx, y + dy, 7)
            cur = edit.get(k)
            edit.set(k, cur[:1] + [i for i in cur[1:] if i in brushes.border_item_ids] + [item])
        # a dirt path from its door to the town's paths, as Pallet's lab has
        box = (cx - SEARCH - 25, cy - SEARCH - 20, cx + SEARCH + 25, cy + SEARCH + 20)
        tw = P.Town(reads[town], box, PB, 'dirt', (cx, cy), 7)
        Wd, Hd = tw.size
        block = np.zeros((Hd, Wd), bool)
        for (x, y) in foot | pen:
            if (x + dx, y + dy) not in yard:
                block[y + dy - box[1], x + dx - box[0]] = True
        paved = tw.pave(edit, door, block, natural, square=1, more=yard, seed=sum(map(ord, town)))
        report[town] = {'path': paved, 'offset': [dx, dy + 0, 1], 'professor': prof,
                        'professor_pos': [OAK[0] + dx, OAK[1] + dy, OAK[2] + 1],
                        'seal_pos': [DOROTY[0] + dx, DOROTY[1] + dy, DOROTY[2] + 1],
                        'door_outside': [door[0], door[1], 7]}
        print('%-11s lab at %+d,%+d from Pallet\'s (%d trees and bushes cleared, %d path tiles covered, street %d from its door), %s at %s, door out at %s' % (
            town, dx, dy, cost, best[6], best[5], prof, report[town]['professor_pos'], door))
    os.makedirs(os.path.join(ROOT, 'build'), exist_ok=True)
    json.dump(report, open(os.path.join(ROOT, 'build', 'labs.json'), 'w'), indent=1)
    if args.preview:
        from PIL import Image, ImageDraw, ImageFont
        from render import Renderer
        R = Renderer(os.path.join(DATA, 'items', 'items.otb'),
                     os.path.join(ROOT, 'core/client-legacy/data/things/data.dat'),
                     os.path.join(ROOT, 'core/client-legacy/data/things/data.spr'))
        font = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 15)
        os.makedirs(args.preview, exist_ok=True)
        for town, (dx, dy) in before.items():
            bx = (ROOF_BOX[0] + dx - 12, ROOF_BOX[1] + dy - 10, PEN[2] + dx + 12, ROOF_BOX[3] + dy + 10)
            keys = [k for k in set(whole) | set(edit.ids) if bx[0] - 3 <= k[0] <= bx[2] + 3 and bx[1] - 3 <= k[1] <= bx[3] + 3]
            old = {k: johto_edit.ids_of(whole[k]) for k in keys if k in whole}
            new = {k: edit.get(k) for k in keys}
            shots = [('before', old, 7, True), ('after', new, 7, True), ('inside', new, 7, False)]
            ims = []
            for label, tiles, z, up in shots:
                im = R.render(tiles, *bx, z, upper=up).convert('RGB')
                im = im.resize((im.width // 2, im.height // 2))
                c = Image.new('RGB', (im.width, im.height + 22), (24, 26, 32))
                c.paste(im, (0, 22))
                ImageDraw.Draw(c).text((4, 3), '%s lab %s' % (town, label), fill='white', font=font)
                ims.append(c)
            o = Image.new('RGB', (sum(i.width + 10 for i in ims), ims[0].height), (14, 15, 18))
            x = 0
            for i in ims:
                o.paste(i, (x, 0))
                x += i.width + 10
            o.save(os.path.join(args.preview, town.replace(' ', '-') + '.png'))
    if args.dry_run:
        return
    new, remove = edit.tiles()
    pvmap.write_map(data, args.out or args.map, new, remove)
    print('wrote', args.out or args.map)


if __name__ == '__main__':
    main()
