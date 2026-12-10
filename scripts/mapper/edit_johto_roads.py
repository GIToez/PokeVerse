#!/usr/bin/env python3
"""Gives Johto Kanto's roads on the dev map: wider, with ragged edges, dirt patches round them and
through the wilderness, and stones along the foot of the cliffs (kanto_style.py).

    scripts/mapper/edit_johto_roads.py --out <folder>/map.otbm [--base mapper/map/dev.otbm]

Only open ground changes: grass on floor 7 with nothing on it but Kanto's decoration (trees, tufts,
ferns, flowers, stones), outside the towns (16 tiles round any house or paving), away from the
ramps, bridges, water and the hills' cliffs. Buildings, spawns, signs and everything else stay as
they are. The changed tiles and their neighbours get their borders worked out again. The spawn and
house files are copied beside the output unchanged.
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
import kanto_style as K  # noqa: E402
import pvmap  # noqa: E402

Z = 7
TOWN_REACH = 10      # tiles round a house or paving that count as town
ROAD_SMALLEST = 250  # a run of dirt this big (tiles) outside the towns is a road
NATURE = {'grass', 'dirt', 'sand', 'mountain', 'walkable sea', 'snow', 'lawn', 'cave floor',
          'dirt mountain ground', 'mountain top ground'}


def weights(*lists):
    return {i for lst in lists for i, _ in lst}


# What may be cleared off grass to lay dirt: Kanto's decoration, nothing else.
CLEARABLE = (weights(J.BIG_TREES, J.BUSHES, J.TUFTS, J.FERNS, J.FLOWERS, J.STONES, J.CONIFERS,
                     J.BROADLEAF, J.UNDERGROWTH, J.FOREST_FLOOR, J.WILDFLOWERS) | set(J.GRAVEL))
STONE_ITEMS = [(i, w) for i, w in J.STONES]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', default=os.path.join(J.ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--out', required=True)
    args = ap.parse_args()
    if os.path.abspath(args.base) == os.path.abspath(args.out):
        raise SystemExit('--out must not be the base map')
    brushes = autoborder.Brushes()
    data = open(args.base, 'rb').read()
    box = J.BOX
    f = J.Field(41, box)
    rng = np.random.default_rng(41)
    print('reading Johto')
    tiles = E.read_boxes(data, {'j': box})['j']
    shape = (f.h, f.w)
    name = np.full(shape, '', object)
    clear = np.zeros(shape, bool)      # grass with only decoration on it
    town = np.zeros(shape, bool)
    upper = np.zeros(shape, bool)
    special = np.zeros(shape, bool)    # ramps, bridges, pieces of big rocks
    deco_of = {}
    ramp_ids = set(J.RAMPS.values()) | {i + 1 for i in J.RAMPS.values()} | {J.RAMP_TOP}
    for (x, y, z), t in tiles.items():
        iy, ix = y - f.y0, x - f.x0
        ids = E.ids_of(t)
        if z < Z:
            if ids:
                upper[iy, ix] = True
            continue
        if z != Z or not ids:
            continue
        b = brushes.by_item.get(ids[0])
        name[iy, ix] = b.name if b is not None else '?'
        rest = [i for i in ids[1:] if i not in brushes.border_item_ids]
        deco_of[(x, y)] = rest
        if t.house_id or (b is not None and b.name not in NATURE):
            town[iy, ix] = True
        if b is None or any(i in ramp_ids or i in J.PIECE_OF for i in rest) or any(i in ramp_ids for i in ids):
            special[iy, ix] = True
        if b is not None and b.name == 'grass' and all(i in CLEARABLE for i in rest):
            clear[iy, ix] = True
    # paving, floors and bridges are town; grounds no brush knows (stairs, ramps, Pokémon Center
    # pieces) are kept clear of
    town = J.dilate(town, 2 * TOWN_REACH + 1)
    water = name == 'walkable sea'
    mountain = name == 'mountain'
    keep_off = town | J.dilate(special, 5) | J.dilate(water, 3) | upper
    open_ = clear & ~keep_off
    dirt = name == 'dirt'
    # the roads: long runs of dirt outside the towns (the old dirt patches are small)
    road = J.keep_parts(dirt & ~town, ROAD_SMALLEST)
    wide = K.widen(f, road) & open_
    road_d = J.distance(~(road | wide))
    patch = K.patches(f, road_d) & open_ & ~wide
    to_dirt = wide | patch
    print('roads: %d dirt tiles on the routes, %d widened, %d in patches' % (road.sum(), wide.sum(), patch.sum()))

    edit = E.Edit(tiles)
    dirt_items = [(i, w) for i, w in brushes['dirt'].items if w > 0]
    ground = {}
    for iy, ix in np.argwhere(to_dirt):
        x, y = ix + f.x0, iy + f.y0
        gravel = [int(rng.choice(J.GRAVEL))] if rng.random() < 0.06 else []
        ground[(x, y)] = (J.pick(rng, dirt_items), gravel)
    # stones along the foot of the cliffs, on open grass that has nothing on it
    foot = clear & ~to_dirt & J.dilate(mountain, 3) & ~mountain & ~town & ~J.dilate(special, 3)
    stones = {}
    for iy, ix in np.argwhere(foot):
        x, y = ix + f.x0, iy + f.y0
        if not deco_of.get((x, y)) and rng.random() < K.CLIFF_STONES:
            stones[(x, y)] = J.pick(rng, STONE_ITEMS)

    def brush_at(x, y):
        if (x, y) in ground:
            return brushes['dirt']
        t = tiles.get((x, y, Z))
        ids = E.ids_of(t)
        return brushes.by_item.get(ids[0]) if ids else None

    gravel_ids = set(brushes['mountain'].optional.items.values())
    redo = set(ground)
    for x, y in list(ground):
        redo |= {(x + dx, y + dy) for dx, dy in autoborder.NEIGHBOURS}
    changed = 0
    for x, y in redo | set(stones):
        t = tiles.get((x, y, Z))
        if t is None:
            continue
        ids = E.ids_of(t)
        center = brushes['dirt'] if (x, y) in ground else brushes.by_item.get(ids[0])
        if center is None or center.name not in NATURE:
            continue
        old_border = [i for i in ids[1:] if i in brushes.border_item_ids]
        rest = [i for i in ids[1:] if i not in brushes.border_item_ids]
        if (x, y) in ground:
            first, rest = ground[(x, y)][0], ground[(x, y)][1]
        else:
            first = ids[0]
            if (x, y) in stones:
                rest = rest + [stones[(x, y)]]
        nb = [brush_at(x + dx, y + dy) for dx, dy in autoborder.NEIGHBOURS]
        optional = any(i in gravel_ids for i in old_border)
        border = brushes.borders_for(center, nb, optional=optional)
        new = [first] + border + rest
        if new != ids:
            edit.set((x, y, Z), new)
            changed += 1
    new_tiles, remove = edit.tiles()
    pvmap.write_map(data, args.out, new_tiles, remove)
    base_dir, out_dir = os.path.dirname(os.path.abspath(args.base)), os.path.dirname(os.path.abspath(args.out))
    if base_dir != out_dir:
        for fname in ('map-spawn.xml', 'map-house.xml'):
            if os.path.exists(os.path.join(base_dir, fname)):
                shutil.copy(os.path.join(base_dir, fname), os.path.join(out_dir, fname))
    print('wrote %s: %d tiles changed (%d cliff stones)' % (args.out, changed, len(stones)))


if __name__ == '__main__':
    main()
