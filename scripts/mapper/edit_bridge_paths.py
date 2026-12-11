#!/usr/bin/env python3
"""Runs a dirt path up to each end of the bridges edit_bridges.py lifted in Hoenn, whose paths
stopped short of them, on the dev map.

    scripts/mapper/edit_bridge_paths.py --out <folder>/map.otbm [--base mapper/map/dev.otbm]

From each end's ramp or stairs the path heads straight out for a few tiles, then to the nearest
dirt within PATH_REACH (an end with none is left as it is), as wide as the deck. It lays only on
grass (clearing what grows there) and redraws the borders round it. Run once.
"""
import argparse
import os
import shutil
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import autoborder  # noqa: E402
import build_johto as J  # noqa: E402
import johto_edit as E  # noqa: E402
import pvmap  # noqa: E402

# (where, box round the bridge, the floor its ends stand on): edit_bridges.py's lifted Hoenn bridges
BRIDGES = [
    ('Hoenn, river bridge (north)', (900, 1220, 950, 1250), 5),
    ('Hoenn, river bridge (middle)', (935, 1300, 990, 1335), 6),
    ('Hoenn, river bridge (south)', (920, 1395, 965, 1425), 7),
]
DECK = 9067
PATH_REACH = 30     # look this far out for a dirt road to join
STRAIGHT = 4        # tiles straight out from the end before it turns


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', default=os.path.join(J.ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--out', required=True)
    args = ap.parse_args()
    if os.path.abspath(args.base) == os.path.abspath(args.out):
        raise SystemExit('--out must not be the base map')
    brushes = autoborder.Brushes()
    data = open(args.base, 'rb').read()
    boxes = {n: (b[0] - PATH_REACH, b[1] - PATH_REACH, b[2] + PATH_REACH, b[3] + PATH_REACH) for n, b, _z in BRIDGES}
    read = E.read_boxes(data, boxes)
    rng = np.random.default_rng(83)
    dirt_items = [(i, w) for i, w in brushes['dirt'].items if w > 0]
    new_tiles, report = {}, []
    for name, box, z in BRIDGES:
        tiles = read[name]
        ids = lambda x, y, zz=z: E.ids_of(tiles.get((x, y, zz)))
        brush = lambda x, y: brushes.by_item.get(ids(x, y)[0]) if ids(x, y) else None
        deck = [(x, y) for (x, y, zz), t in tiles.items() if zz == z - 1 and E.ids_of(t)[:1] == [DECK]
                and box[0] <= x <= box[2] and box[1] <= y <= box[3]]
        assert deck, '%s: no deck' % name
        rows = sorted({y for x, y in deck})
        ua, ub = min(x for x, y in deck), max(x for x, y in deck)
        vc = (rows[0] + rows[-1]) / 2
        half = (rows[-1] - rows[0]) / 2 + 0.5
        bx0, by0, bx1, by1 = boxes[name]
        yy, xx = np.mgrid[by0:by1 + 1, bx0:bx1 + 1]
        path = np.zeros(xx.shape, bool)
        dirt = np.zeros(xx.shape, bool)
        grass = np.zeros(xx.shape, bool)
        for (x, y, zz), t in tiles.items():
            if zz != z:
                continue
            b = brush(x, y)
            if b is not None and b.name == 'dirt':
                dirt[y - by0, x - bx0] = True
            if b is not None and b.name in ('grass', 'jungle grass') and not t.house_id and (x, y, z - 1) not in tiles:
                grass[y - by0, x - bx0] = True
        joined = []
        for end, out in ((ua - 3, -1), (ub + 2, 1)):     # past the west ramp's tail, past the east stairs
            far = end + out * STRAIGHT
            seg = [((end, vc), (far, vc))]
            side = (xx - far) * out > 0
            cand = np.argwhere(dirt & side & (np.hypot(xx - far, yy - vc) <= PATH_REACH))
            if len(cand):
                iy, ix = min(cand, key=lambda p: np.hypot(p[1] + bx0 - far, p[0] + by0 - vc))
                seg.append(((far, vc), (ix + bx0, iy + by0)))
                joined.append('joins the dirt at %d,%d' % (ix + bx0, iy + by0))
            else:
                joined.append('has no road to join (left as it is)')
                continue
            for (ax, ay), (cx, cy) in seg:
                dx, dy = cx - ax, cy - ay
                t = np.clip(((xx - ax) * dx + (yy - ay) * dy) / max(dx * dx + dy * dy, 1e-9), 0, 1)
                d = np.hypot(xx - (ax + t * dx), yy - (ay + t * dy))
                path |= d <= half + 0.3 * rng.standard_normal(xx.shape).clip(-1, 1)
        path &= grass & ~dirt
        # the ramps' and stairs' own tiles and the deck's shade stay as they are
        ground = {}
        for iy, ix in np.argwhere(path):
            x, y = ix + bx0, iy + by0
            gravel = [int(rng.choice(J.GRAVEL))] if rng.random() < 0.06 else []
            ground[(x, y)] = (J.pick(rng, dirt_items), gravel)

        def brush_at(x, y):
            return brushes['dirt'] if (x, y) in ground else brush(x, y)

        redo = set(ground)
        for x, y in list(ground):
            redo |= {(x + dx, y + dy) for dx, dy in autoborder.NEIGHBOURS}
        edit = E.Edit(tiles)
        for x, y in redo:
            t = tiles.get((x, y, z))
            cur = E.ids_of(t)
            if not cur:
                continue
            center = brushes['dirt'] if (x, y) in ground else brushes.by_item.get(cur[0])
            if center is None or center.name not in ('grass', 'jungle grass', 'dirt'):
                continue
            rest = [i for i in cur[1:] if i not in brushes.border_item_ids]
            first = cur[0]
            if (x, y) in ground:
                first, rest = ground[(x, y)]
            nb = [brush_at(x + dx, y + dy) for dx, dy in autoborder.NEIGHBOURS]
            new = [first] + brushes.borders_for(center, nb) + rest
            if new != cur:
                edit.set((x, y, z), new)
        nt, remove = edit.tiles()
        assert not remove
        new_tiles.update(nt)
        report.append('%s: %d path tiles; west end %s, east end %s' % (name, len(ground), *joined))
    pvmap.write_map(data, args.out, new_tiles, set())
    for fname in ('map-spawn.xml', 'map-house.xml'):
        src = os.path.join(os.path.dirname(os.path.abspath(args.base)), fname)
        if os.path.exists(src) and os.path.dirname(os.path.abspath(args.out)) != os.path.dirname(src):
            shutil.copy(src, os.path.join(os.path.dirname(os.path.abspath(args.out)), fname))
    print('\n'.join(report))
    print('wrote %s: %d tiles changed' % (args.out, len(new_tiles)))


if __name__ == '__main__':
    main()
