#!/usr/bin/env python3
"""End-game caves that had no cave on the map: a way in flush in a rock face, and a first floor
under it. build_story_caves.py then gives them their deeper floors.

    scripts/mapper/build_endgame_caves.py [--map mapper/map/dev.otbm] [--out ...] [--spawns ...]
                                          [--only CAVE ...] [--preview DIR] [--dry-run]

- The way in is Kanto's cave entrance (459 + 8260 + 8202), set in the rock tile at the foot of a
  south-facing rock face (rock on floor 7 with the rock top's ground over it on floor 6), with open
  ground in front, as the Whirl Islands' south-west entrance is. Under it Kanto's ramp (1392, south)
  takes a trainer back out, and they come in on its top half (1393) a tile north.
- Floor 8 is a cave in the grey mountain style of the rock around it (region_caves.build_cave),
  running off north under the rock from the ramp, with side passages and chambers, and its game's
  first floor of wild Pokemon, at Kanto's cave rate.

--preview DIR draws each way in, before and after, so it can be checked before it goes on the map.
"""
import argparse
import os
import sys
import zlib

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import autoborder  # noqa: E402
import build_story_caves as S  # noqa: E402
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
import region_caves as C  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
DATA = os.path.join(ROOT, 'core', 'server', 'data')
ENTRANCE = [459, 8260, 8202]
RAMP, RAMP_TOP = 1392, 1393
ROCK = 919
RATE = S.RATE

# name: (region, the game's place, its first floor's table, the rock tile the way in goes in, how
# far the way runs (14-tile steps))
CAVES = {
    # at the top of the dirt path up the south foot of the volcano (Route 227's end)
    'Stark Mountain': ('Sinnoh', 'Stark Mountain', 'entrance', (1557, 2644), 16),
    # in the rock face over the Pokemon League's ground, where Route 10 ends
    'Victory Road (Unova)': ('Unova', 'Victory Road', '7f', (850, 133), 16),
}


def check_face(edit, x, y):
    """The way in must go in the foot of a south-facing rock face: rock here, open ground in front
    (the rock top's ground over it on floor 6 where the rock has one)."""
    here, front = edit.get((x, y, 7)), edit.get((x, y + 1, 7))
    assert here and here[0] == ROCK, 'no rock at %d,%d,7: %s' % (x, y, here)
    assert front and front[0] != ROCK, 'no ground in front of %d,%d: %s' % (x, y, front)
    assert not edit.get((x, y + 1, 6)), 'a rock top over the ground in front of %d,%d' % (x, y)
    for k in ((x, y, 8), (x, y - 1, 8)):
        assert not edit.get(k), 'floor 8 not empty at %s' % (k,)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--out')
    ap.add_argument('--spawns', default=os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml'))
    ap.add_argument('--only', nargs='*')
    ap.add_argument('--seed', type=int, default=11)
    ap.add_argument('--preview')
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    import build_region_spawns as BRS
    import spawn_audit
    brushes = autoborder.Brushes()
    otb = pvmap.Otb(os.path.join(DATA, 'items', 'items.otb'))
    rock_ground = {i for i, c in brushes['mountain top ground'].items}
    data = open(args.map, 'rb').read()
    names = [c for c in CAVES if not args.only or c in args.only]
    known = set(BRS.server_monsters())
    released = set()
    for game in (BRS.SN, BRS.UN, 'johto', 'hoenn'):
        for place in BRS.ENCOUNTERS[game].values():
            for sub in place.values():
                for method, table in sub.items():
                    if method != 'levels':
                        released |= {BRS.MONSTER_NAMES.get(n, n) for n in table} & known
    species = BRS.Species(released)
    levels = spawn_audit.monster_levels()
    add, report = [], {}
    whole = {}
    for name in names:
        ex, ey = CAVES[name][3]
        whole.update(johto_edit.read_boxes(data, {'a': (max(ex - S.SEARCH, 2), max(ey - S.SEARCH, 2), ex + S.SEARCH, ey + S.SEARCH)})['a'])
    edit = johto_edit.Edit(whole)
    before = {}
    for name in names:
        region, place, sub, (ex, ey), steps = CAVES[name]
        game = {'Sinnoh': BRS.SN, 'Unova': BRS.UN, 'Johto': 'johto', 'Hoenn': 'hoenn'}[region]
        rng = np.random.default_rng(args.seed + zlib.crc32(name.encode()))
        box = (max(ex - S.SEARCH, 2), max(ey - S.SEARCH, 2), ex + S.SEARCH, ey + S.SEARCH)
        check_face(edit, ex, ey)
        before[name] = {k: edit.get(k) for k in whole if abs(k[0] - ex) <= 8 and abs(k[1] - ey) <= 8}
        present = np.zeros((box[3] - box[1] + 1, box[2] - box[0] + 1), bool)
        for (x, y, z) in whole:
            if z == 8 and box[0] <= x <= box[2] and box[1] <= y <= box[3]:
                present[y - box[1], x - box[0]] = True
        for (x, y, z) in edit.ids:
            if z == 8 and box[0] <= x <= box[2] and box[1] <= y <= box[3]:
                present[y - box[1], x - box[0]] = True
        from scipy import ndimage
        near = ndimage.uniform_filter(present.astype(float), size=51)

        def free(x, y):
            if not (box[0] <= x <= box[2] and box[1] <= y <= box[3]):
                return 0
            return 1 - near[y - box[1], x - box[0]]

        new = None
        for attempt in range(8):
            pts = S.wander((ex, ey), steps, free, rng, box)
            if len(pts) < 4:
                continue
            xs, ys = [p[0] for p in pts], [p[1] for p in pts]
            cave = {'name': name, 'mouths': [(ex, ey, 'south')], 'path': pts, 'style': 'mountain',
                    'rooms': C._rooms(pts, rng) + [(pts[-1][0], pts[-1][1], 8)], 'size': 'big',
                    'box': (max(min(xs) - 34, box[0] + 2), max(min(ys) - 34, box[1] + 2),
                            min(max(xs) + 34, box[2] - 2), min(max(ys) + 34, box[3] - 2))}
            try:
                new = C.build_cave(cave, brushes, present, rng, box, z=8)
                break
            except AssertionError as e:
                why = str(e)
        assert new is not None, '%s: no cave (%s)' % (name, why)
        new = {k: t for k, t in new.items() if k[2] == 8}
        for k, t in new.items():
            edit.copy(k, t)
        # the way in, flush in the rock face; the ramp out under it
        edit.set((ex, ey, 7), ENTRANCE)
        # the ground in front keeps the rock's edge only as its flat half (as in front of the Whirl
        # Islands' entrance), and nothing on it: the edge's boulders (4468-4479), a tree or a log
        # would block the way and hide the entrance
        for dx, dy in [(dx, dy) for dx in (-1, 0, 1) for dy in (1, 2)]:
            ids = edit.get((ex + dx, ey + dy, 7))
            edit.set((ex + dx, ey + dy, 7), ids[:1] + [i for i in ids[1:] if 4456 <= i <= 4467 or
                                                       (i in brushes.border_item_ids and not 4468 <= i <= 4479)])
        edit.set((ex, ey, 8), edit.get((ex, ey, 8))[:1] + [RAMP])
        edit.set((ex, ey - 1, 8), edit.get((ex, ey - 1, 8))[:1] + [RAMP_TOP])
        table = species.table(BRS.t(game, place, sub), 'land')
        open_ = sorted((x, y) for (x, y, z) in new
                       if edit.get((x, y, z)) and edit.get((x, y, z))[0] in rock_ground
                       and not any(otb.blocks(i) for i in edit.get((x, y, z)))
                       and abs(x - ex) + abs(y - ey) > 6)
        n = int(round(len(open_) * RATE / 1000))
        if table and open_:
            sp, w = zip(*sorted(table.items()))
            w = np.array(w) / sum(w)
            for i in rng.choice(len(open_), size=min(n, len(open_)), replace=False):
                add.append(((open_[i][0], open_[i][1], 8), [('monster', str(rng.choice(sp, p=w)), 0, 0)]))
        avg = sum(w_ * levels.get(s, (0, 0))[0] for s, w_ in table.items()) / max(sum(table.values()), 1e-9)
        report[name] = [min(k[0] for k in new), min(k[1] for k in new), max(k[0] for k in new), max(k[1] for k in new), ex, ey]
        print('%-22s floor 8: %d tiles, %d open, %d Pokemon (%s), lowest level %.0f on average; way in %d,%d' % (
            name, len(new), len(open_), n, ', '.join(sorted(table, key=lambda s: -table[s])[:5]), avg, ex, ey))
    import json
    json.dump(report, open(os.path.join(ROOT, 'build', 'endgame-caves.json'), 'w'), indent=1, default=int)
    if args.preview:
        from PIL import Image, ImageDraw, ImageFont
        from render import Renderer
        R = Renderer(os.path.join(DATA, 'items', 'items.otb'),
                     os.path.join(ROOT, 'core/client-legacy/data/things/data.dat'),
                     os.path.join(ROOT, 'core/client-legacy/data/things/data.spr'))
        font = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 15)
        os.makedirs(args.preview, exist_ok=True)
        for name in names:
            ex, ey = CAVES[name][3]
            keys = set(before[name]) | {k for k in edit.ids if abs(k[0] - ex) <= 8 and abs(k[1] - ey) <= 8}
            after = {k: edit.get(k) for k in keys}
            shots = [('before', before[name], 7), ('after', after, 7), ('inside, floor 8', after, 8)]
            ims = []
            for label, tiles, z in shots:
                im = R.render(tiles, ex - 6, ey - 6, ex + 6, ey + 5, z, upper=z == 7).convert('RGB')
                c = Image.new('RGB', (im.width, im.height + 22), (24, 26, 32))
                c.paste(im, (0, 22))
                ImageDraw.Draw(c).text((4, 3), '%s %s' % (name, label), fill='white', font=font)
                ims.append(c)
            o = Image.new('RGB', (sum(i.width + 10 for i in ims), ims[0].height), (14, 15, 18))
            x = 0
            for i in ims:
                o.paste(i, (x, 0))
                x += i.width + 10
            o.save(os.path.join(args.preview, name.replace(' ', '-').replace('(', '').replace(')', '') + '.png'))
    if args.dry_run:
        return
    new, remove = edit.tiles()
    pvmap.write_map(data, args.out or args.map, new, remove)
    src = open(args.spawns, encoding='latin-1').read()
    open(args.spawns, 'w', encoding='latin-1').write(johto_edit.edit_spawns(src, lambda *a: False, add))
    print('wrote', args.out or args.map)


if __name__ == '__main__':
    main()
