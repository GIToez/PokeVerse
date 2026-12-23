"""Route 113's volcanic ash, as in the games: Mt. Chimney's ash lies over the route's grass.

    scripts/mapper/ash_route113.py [--map mapper/map/dev.otbm] [--preview out.png] [--dry-run]

Hoenn's generator laid Route 113 as ordinary green country. Here, on every floor, the open grass
within a ragged band round the route's line (build_hoenn_areas.ROUTES['113']) becomes ash (RME's
"white gravel", grey), bordered as the grass round it; its trees become dead trees and its bushes
dead bushes, and grass tufts and flowers go (nothing green grows through the ash). The band thins
out into speckled grass at its edge, and keeps off Fallarbor, roads and anything built.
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
import restyle_terrain as RS  # noqa: E402
import build_johto as J  # noqa: E402
import reshape_terrain as RT  # noqa: E402
from build_hoenn_areas import ROUTES  # noqa: E402

LINE = ROUTES['113']
WIDTH = 26          # the ash band's half-width round the route's line, tiles
RAGGED = 7          # how far its edge wanders
WEST = 585          # Fallarbor's east edge: no ash west of this
EAST_FADE = 735      # from here east the band narrows to nothing
FLOORS = range(3, 8)


def seg_dist(X, Y, pts):
    d = np.full(X.shape, np.inf)
    for (ax, ay), (bx, by) in zip(pts, pts[1:]):
        vx, vy = bx - ax, by - ay
        t = np.clip(((X - ax) * vx + (Y - ay) * vy) / float(vx * vx + vy * vy), 0, 1)
        d = np.minimum(d, np.hypot(X - ax - t * vx, Y - ay - t * vy))
    return d


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=RS.DEV)
    ap.add_argument('--preview')
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    B = autoborder.Brushes()
    D = RS.doodad_ids()
    data = open(args.map, 'rb').read()
    index = pvmap.area_index(data)
    xs, ys = [p[0] for p in LINE], [p[1] for p in LINE]
    box = (WEST - 2, min(ys) - WIDTH - RAGGED - 2, max(xs) + WIDTH + RAGGED + 2, max(ys) + WIDTH + RAGGED + 2)
    x0, y0, x1, y1 = box
    tiles = pvmap.read_areas(data, index, x0 - 1, y0 - 1, x1 + 1, y1 + 1, FLOORS)
    H, W = y1 - y0 + 1, x1 - x0 + 1
    Y, X = np.mgrid[y0:y1 + 1, x0:x1 + 1]
    d = seg_dist(X, Y, LINE)
    edge = WIDTH + RT.wnoise(x0, y0, H, W, 6, 51) * RAGGED
    # it thins out toward Route 111 (the wind blows the ash west from Mt. Chimney's side)
    edge -= np.clip(X - EAST_FADE, 0, None) * 0.9
    # past the band's edge the ash thins out in specks
    speck = RT.wnoise(x0, y0, H, W, 1.2, 52)
    ash_col = ((d < edge) | ((d < edge + 5) & (speck > 0.9 + (d - edge) * 0.25))) & (X >= WEST)
    ash_col &= ~((X < WEST + 8) & (RT.wnoise(x0, y0, H, W, 3, 53) < 0))

    grass = B['grass']
    gravel = B['white gravel']
    dead_trees = sorted(D['dead trees'])
    dead_bushes = sorted(D['dead bushes'])
    green_trees = set()
    for n in ('green trees', 'trees'):
        green_trees |= set(D.get(n, ()))
    green_trees |= {i for i, _ in J.BIG_TREES + J.BROADLEAF} - set(dead_trees)
    bushes = set(D.get('bushes', ())) | set(D.get('blueberry bushes', ()))
    greenery = set()
    for n in ('grass tufts', 'flowers', 'yellow flowers', 'grass things'):
        greenery |= set(D.get(n, ()))
    rng = np.random.default_rng(113)
    NATURE = set(RS.TREE_BRUSHES) | set(RS.VEGETATION_ON_ROCK) | {
        'small rocks', 'gray rocks', 'brown rocks', 'grass drift', 'herbs', 'leaves', 'tree stubs', 'dead bushes',
        'sunflowers', 'roses', 'royal flowers', 'gravel', 'loose gravel', 'small mushrooms', 'mossy rocks',
        'kamienie', 'grass tufts', 'flowers', 'yellow flowers', 'grass things'}
    deco = set().union(*(set(D.get(n, ())) for n in NATURE)) | RS.EXTRA_TREES | RS.EXTRA_SMALL | green_trees
    deco |= set(D.get('mossy stone', ())) | set(D.get('debris', ())) | set(range(6476, 6486))

    def brush(k):
        t = tiles.get(k)
        return B.by_item.get(t[0]) if t else None

    # the top tile of each column (the highest floor with a ground)
    tops = {}
    for (x, y, z) in tiles:
        if x0 <= x <= x1 and y0 <= y <= y1 and (tops.get((x, y), 99) > z):
            tops[(x, y)] = z
    new_ground = {}
    for (x, y), z in tops.items():
        if not ash_col[y - y0, x - x0]:
            continue
        k = (x, y, z)
        if brush(k) in (grass, B['jungle grass']) and not any(not (i in B.border_item_ids or i in deco) for i in tiles[k][1:]):
            new_ground[k] = gravel
    print('ash on %d tiles' % len(new_ground))

    def brush_new(k):
        return new_ground.get(k) or brush(k)

    changes = {}
    redo = set(new_ground)
    for (x, y, z) in list(new_ground):
        for dx, dy in autoborder.NEIGHBOURS:
            if (x + dx, y + dy, z) in tiles:
                redo.add((x + dx, y + dy, z))
    for k in redo:
        x, y, z = k
        b = brush_new(k)
        if b is None:
            continue
        old = tiles[k]
        if k in new_ground:
            ground = gravel.items[0][0]
        else:
            ground = old[0]
        keep = []
        for i in old[1:]:
            if i in B.border_item_ids:
                continue
            if k in new_ground:
                if i in green_trees:
                    i = int(rng.choice(dead_trees))
                elif i in bushes:
                    i = int(rng.choice(dead_bushes))
                elif i in greenery:
                    continue
            keep.append(i)
        nb = [brush_new((x + dx, y + dy, z)) for dx, dy in autoborder.NEIGHBOURS]
        ids = [ground] + B.borders_for(b, nb) + keep
        if ids != old:
            changes[k] = ids
    print('%d tiles change' % len(changes))

    if args.preview:
        from render import Renderer
        from PIL import Image
        r = Renderer(RS.ITEMS_OTB, os.path.join(RT.ROOT, 'core/client-legacy/data/things/data.dat'),
                     os.path.join(RT.ROOT, 'core/client-legacy/data/things/data.spr'))
        after = dict(tiles)
        after.update(changes)
        a = r.render_scaled(tiles, x0, y0, x1, y1, 7, True, 0.25)
        b = r.render_scaled(after, x0, y0, x1, y1, 7, True, 0.25)
        o = Image.new('RGB', (a.width, a.height * 2 + 12), 'white')
        o.paste(a.convert('RGB'), (0, 0))
        o.paste(b.convert('RGB'), (0, a.height + 12))
        o.save(args.preview)
        print('wrote', args.preview)
    if args.dry_run or not changes:
        return
    base = pvmap.read_areas_raw(data, index, set(changes))
    edit = johto_edit.Edit(base)
    for k, ids in changes.items():
        edit.set(k, ids)
    new_tiles, remove = edit.tiles()
    pvmap.write_map(data, args.map, new_tiles, remove)
    print('wrote %s' % args.map)


if __name__ == '__main__':
    main()
