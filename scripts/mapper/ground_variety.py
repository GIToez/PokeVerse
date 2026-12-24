"""Kanto's ground variety for the generated regions: soft lawn patches and scattered dirt patches.

    scripts/mapper/ground_variety.py --region hoenn sinnoh unova [--map mapper/map/dev.otbm]
    scripts/mapper/ground_variety.py --box x0 y0 x1 y1 --preview out.png [--dry-run]

build_region.py laid its darker lawn in square blocks and almost no bare ground, so its grass is one
flat green; Kanto's grass is broken up by irregular patches of dirt and darker lawn. Here, on every
floor, on open grass with nothing built within RESERVE tiles:

  * the lawn's and the light tall grass's square blocks go, and both come back as soft patches
    where a slow noise is high;
  * dirt patches of a few tiles, blotchy and a little stretched, where a quick noise is high
    never next to a road, a building or a cliff edge;
  * where grass meets sand or snow on one floor, the edge wanders up to EDGE_BAND tiles either way
    instead of following the generator's staircase.

All noise is tied to world coordinates. Changed tiles and their neighbours get RME's borders again;
whatever stands on them (trees, stones) stays.
"""
import argparse
import os
import sys

import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import autoborder  # noqa: E402
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
import restyle_terrain as RS  # noqa: E402
import reshape_terrain as RT  # noqa: E402

CHUNK = 192
PAD = 16
RESERVE = 3
LAWN_CUT = 1.15     # noise above this (std 1) is lawn: about 12% of the grass
DIRT_CUT = 1.45     # and above this dirt: about 7%
EDGE_BAND = 3       # how far a grass-sand or grass-snow edge may wander, tiles
TALL_CUT = 1.35     # and the light tall grass ("jungle grass"): about 9%
FLOORS = range(0, 8)


def pick(brush, x, y):
    """One of the brush's grounds by its weights (never a weight-0 one: those are edge pieces),
    the same for a tile every run."""
    items = [(i, w) for i, w in brush.items if w > 0] or brush.items[:1]
    total = sum(w for _, w in items) or 1
    r = ((x * 73856093) ^ (y * 19349663)) % 1000003 / 1000003.0 * total
    for i, w in items:
        r -= w
        if r < 0:
            return i
    return items[-1][0]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=RS.DEV)
    ap.add_argument('--region', choices=sorted(RS.REGIONS), nargs='*')
    ap.add_argument('--box', type=int, nargs=4)
    ap.add_argument('--preview')
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    B = autoborder.Brushes()
    D = RS.doodad_ids()
    ok_items = set(B.border_item_ids) | RS.EXTRA_TREES | RS.EXTRA_SMALL | set(RS.SNOW_SPECKS)
    for ids in D.values():
        ok_items |= set(ids)
    data = open(args.map, 'rb').read()
    index = pvmap.area_index(data)
    boxes = [tuple(args.box)] if args.box else [RS.REGIONS[r] for r in args.region]
    changes = {}
    done = set()
    for rbox in boxes:
        for cy in range(rbox[1], rbox[3] + 1, CHUNK):
            for cx in range(rbox[0], rbox[2] + 1, CHUNK):
                cx1, cy1 = min(cx + CHUNK - 1, rbox[2]), min(cy + CHUNK - 1, rbox[3])
                if (cx, cy) in done or any(a <= cx1 and cx <= c and b <= cy1 and cy <= d for a, b, c, d in RS.NEVER):
                    continue
                done.add((cx, cy))
                x0, y0, x1, y1 = cx - PAD, cy - PAD, cx1 + PAD, cy1 + PAD
                H, W = y1 - y0 + 1, x1 - x0 + 1
                t = pvmap.read_areas(data, index, x0 - 1, y0 - 1, x1 + 1, y1 + 1, FLOORS)
                if not t:
                    continue
                lawn_n = RT.wnoise(x0, y0, H, W, 5, 71) + 0.35 * RT.wnoise(x0, y0, H, W, 1.5, 72)
                tall_n = RT.wnoise(x0, y0, H, W, 4, 75) + 0.35 * RT.wnoise(x0, y0, H, W, 1.3, 76)
                # dirt: blotchy, a little stretched along a diagonal like Kanto's
                dn = ndimage.gaussian_filter(RT.wnoise(x0, y0, H, W, 1.0, 73), (1.6, 2.6))
                dn = dn / (dn.std() + 1e-9) + 0.4 * RT.wnoise(x0, y0, H, W, 1.2, 74)
                for z in FLOORS:
                    name = np.full((H, W), '', dtype=object)
                    clean = np.zeros((H, W), bool)
                    any_tile = False
                    for (x, y, zz), ids in t.items():
                        if zz == z and x0 <= x <= x1 and y0 <= y <= y1 and ids:
                            b = B.by_item.get(ids[0])
                            name[y - y0, x - x0] = b.name if b else '?'
                            clean[y - y0, x - x0] = b is not None and not any(i not in ok_items for i in ids[1:])
                            any_tile = True
                    if not any_tile:
                        continue
                    green = np.isin(name, ('grass', 'lawn', 'jungle grass')) & clean
                    if not green.any():
                        continue
                    new = name.copy()
                    # grass against sand or snow: the staircase line wanders into a natural edge
                    for other in ('sand', 'snow'):
                        o = (name == other) & clean
                        if not o.any():
                            continue
                        band = (ndimage.distance_transform_edt(~o) <= EDGE_BAND) & (ndimage.distance_transform_edt(o) <= EDGE_BAND)
                        band &= (green | o) & ~ndimage.binary_dilation((name != '') & ~clean, structure=RT.disk(RESERVE))
                        band &= ~ndimage.binary_dilation(np.isin(name, ('', 'mountain', 'snowy mountain')), structure=np.ones((3, 3)))
                        soft = ndimage.gaussian_filter(o.astype(float), 2.0) + RT.wnoise(x0, y0, H, W, 1.8, 77 + len(other)) * 0.2
                        new[band & (soft > 0.5)] = other
                        new[band & (soft <= 0.5) & o] = 'grass'
                    edged = new != name
                    built = (name != '') & ~clean
                    free = green & ~ndimage.binary_dilation(built, structure=RT.disk(RESERVE))
                    # keep off cliff edges: grass whose neighbour on this floor is missing or rock
                    rockish = np.isin(name, ('', 'mountain', 'snowy mountain'))
                    free &= ~ndimage.binary_dilation(rockish, structure=np.ones((3, 3)))
                    free &= ~edged
                    new[free & np.isin(name, ('lawn', 'jungle grass'))] = 'grass'
                    lawn = free & (lawn_n > LAWN_CUT)
                    lawn = ndimage.binary_opening(lawn, structure=RT.disk(1))
                    new[lawn] = 'lawn'
                    tall = free & ~lawn & (tall_n > TALL_CUT)
                    tall = ndimage.binary_opening(tall, structure=RT.disk(1))
                    new[tall] = 'jungle grass'
                    dirt = free & (dn > DIRT_CUT)
                    dirt = ndimage.binary_opening(dirt, structure=np.ones((2, 2)))
                    new[dirt] = 'dirt'
                    changed = new != name
                    if not changed.any():
                        continue
                    redo = ndimage.binary_dilation(changed, structure=np.ones((3, 3))) & clean

                    def brush(ix, iy):
                        if 0 <= ix < W and 0 <= iy < H and new[iy, ix] not in ('', '?'):
                            return B[new[iy, ix]]
                        k = (ix + x0, iy + y0, z)
                        return B.by_item.get(t[k][0]) if t.get(k) else None
                    for iy, ix in zip(*np.nonzero(redo)):
                        x, y = ix + x0, iy + y0
                        if not (cx <= x <= cx1 and cy <= y <= cy1):
                            continue
                        b = brush(ix, iy)
                        old = t[(x, y, z)]
                        ground = old[0]
                        if changed[iy, ix]:
                            ground = pick(b, x, y)
                        keep = [i for i in old[1:] if i not in B.border_item_ids]
                        nb = []
                        for dx, dy in autoborder.NEIGHBOURS:
                            n = brush(ix + dx, iy + dy)
                            if n is None and z < 7:
                                n = B['mountain']   # a cliff top's open side, as the generators bordered it
                            nb.append(n)
                        alt = B.borders_for(b, nb, optional=True)
                        had = sorted(i for i in old[1:] if i in B.border_item_ids)
                        border = alt if had == sorted(alt) else B.borders_for(b, nb)
                        ids = [ground] + border + keep
                        if ids != old:
                            changes[(x, y, z)] = ids
            print('rows from %d: %d tiles change so far' % (cy, len(changes)), flush=True)
    print('%d tiles change' % len(changes))
    if args.preview and args.box:
        from render import Renderer
        from PIL import Image
        x0, y0, x1, y1 = args.box
        r = Renderer(RS.ITEMS_OTB, os.path.join(RT.ROOT, 'core/client-legacy/data/things/data.dat'),
                     os.path.join(RT.ROOT, 'core/client-legacy/data/things/data.spr'))
        tiles = pvmap.read_areas(data, index, x0 - 2, y0 - 2, x1 + 10, y1 + 10, range(0, 8))
        aft = dict(tiles)
        aft.update(changes)
        a = r.render_scaled(tiles, x0, y0, x1, y1, 7, True, 0.35)
        b = r.render_scaled(aft, x0, y0, x1, y1, 7, True, 0.35)
        o = Image.new('RGB', (a.width * 2 + 12, a.height), 'white')
        o.paste(a.convert('RGB'), (0, 0))
        o.paste(b.convert('RGB'), (a.width + 12, 0))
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
