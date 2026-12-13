"""The western seas as one open world, fenced only at their outer edge.

Kanto, Johto, Hoenn and the Orange Islands already share one fence round the outside (the lines
between them came out with Johto, build_johto.py). This brings Unova and Sinnoh in the same way:

- the lines between Hoenn and Unova (y 960, moved there when Unova was built), between Hoenn
  and Sinnoh (y 2289), round the box of sea south of Johto (x 2167, y 1340), the Orange Islands'
  west side (x 2640) and the stub south and west of Johto's coast fence's end come out, so one flies and surfs from region to region (the boats are the
  easy way, free);
- the gaps where the map had nothing (between Sinnoh and the Orange Islands, west of Hoenn) are
  filled with sea, so the western world is one rectangle of sea out to the map's edges;
- the open sea that joins them is fenced where the map ends: every tile of it beside a tile the
  map doesn't have (a flyer's own Fly makes a tile where there is none) gets the invisible wall
  on every floor from the ground up, with a buoy on the sea, like Kanto's and Johto's fences, and
  so does the map's own edge round them (Unova's north and west, Sinnoh's south); Unova's north
  fence runs on to Johto's coast fence.

Run once after build_region.py, on its output:

    python3 scripts/mapper/edit_world_fence.py --base /tmp/c3/map.otbm --out /tmp/w/map.otbm

Never touches Kanto: the flood starts in the west and stops at the fences round Johto, Kanto and
the Orange Islands, and the script refuses to write a tile in Kanto's box.
"""
import argparse
import os
import shutil
import struct

import numpy as np
from scipy import ndimage

import autoborder
import build_johto as J
import pvmap

Z = 7
FLY_BARRIER = J.FLY_BARRIER
W, H = 2700, 3742                       # the western world: everything west of the Orange Islands' fence
OPEN_LINES = [('row', 960, 78, 1711),   # Hoenn | Unova
              ('col', 78, 961, 2289),   # Hoenn's west side (the sea west of it is filled in, below)
              ('row', 2289, 78, 2167),  # Hoenn | Sinnoh
              ('col', 2167, 1340, 2288),  # the box of sea south of Johto, between Hoenn and the
              ('row', 1340, 2167, 2639),  # Orange Islands
              ('col', 2640, 1340, 3528),  # the Orange Islands' west side (its south side, y 3529, stays)
              ('col', 1712, 508, 809),    # the line running south from the end of Johto's coast fence,
              ('row', 809, 1421, 1711)]   # and on west (buoys left on the sea when Unova was built)
# Fences that close the open world off: (x, y0, y1) columns. Unova's north fence on to the west end
# of Johto's coast fence (x 1712, y 507), and the Orange Islands' south side on to the map's end
# below Sinnoh (the strip of sea south of it, outside, is left out).
CLOSE = [(1712, 0, 506), (2640, 3530, 3541)]
# Stray walls to take out: a three-sided bracket of wall high up (floor 2) over the sea north of
# the Orange Islands, left from something long gone: (x0, y0, x1, y1).
STRAY = [(2945, 1465, 3025, 1572)]
SEEDS = {'Unova': (900, 20), 'Hoenn': (1000, 1900), 'Sinnoh': (1000, 3700)}
KANTO = (3150, 0, 4800, 1150)
VOID_SMALLEST = 400
FILL_FROM_Y, FILL_TO_X = 961, 2640   # the gaps filled with sea: south of Unova, west of the Orange Islands' fence


def scan(data):
    """What the western world has on floor 7 (any tile), and where its walls are (any floor)."""
    mapped = np.zeros((H, W), bool)
    walls = np.zeros((H, W), bool)
    area = cur = None
    for ev, t, depth, a, b, _ in pvmap.walk(data):
        if ev != 'open':
            continue
        if t == pvmap.TILE_AREA:
            area = struct.unpack_from('<HHB', pvmap.unescape(data[a:b]), 0)
        elif t in (pvmap.TILE, pvmap.HOUSETILE):
            p = pvmap.unescape(data[a:b])
            x, y, z = area[0] + p[0], area[1] + p[1], area[2]
            cur = (x, y, z) if x < W and y < H else None
            if cur and z == Z:
                mapped[y, x] = True
            if cur and z <= Z and pvmap.parse_tile_props(p, t == pvmap.HOUSETILE)[4] == FLY_BARRIER:
                walls[y, x] = True
        elif t == pvmap.ITEM and cur and cur[2] <= Z:
            if struct.unpack_from('<H', pvmap.unescape(data[a:b]), 0)[0] == FLY_BARRIER:
                walls[cur[1], cur[0]] = True
    return mapped, walls


def strip(tile, z):
    """The tile without its wall (and its buoy on the ground floor): a RawTile, or None if nothing's left."""
    blobs = pvmap.split_items(tile.children)
    kept = [b for b in blobs if pvmap.child_item_ids(b)[0] != FLY_BARRIER
            and not (z == Z and pvmap.child_item_ids(b)[0] in J.BUOYS)]
    if tile.ground is None and not kept:
        return None
    return pvmap.RawTile(tile.house_id, tile.flags, tile.ground, b''.join(kept))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', required=True)
    ap.add_argument('--out', required=True)
    args = ap.parse_args()
    data = open(args.base, 'rb').read()
    brushes = autoborder.Brushes()
    sea = {i for name in ('sea', 'walkable sea') for i, _ in brushes.by_name[name].items}
    print('reading the western world')
    mapped, walls = scan(data)

    # the lines between the regions come out
    opened = set()
    for kind, at, a, b in OPEN_LINES:
        opened |= {(x, at) for x in range(a, b + 1)} if kind == 'row' else {(at, y) for y in range(a, b + 1)}
    for x0, y0, x1, y1 in STRAY:
        opened |= {(x, y) for x in range(x0, x1 + 1) for y in (y0, y1)}
        opened |= {(x, y) for y in range(y0, y1 + 1) for x in (x0, x1)}
    old = pvmap.read_tiles_raw(None, [(x, y, z) for x, y in opened for z in range(Z + 1)], data=data)
    new_tiles, drop = {}, []
    for pos, t in old.items():
        if FLY_BARRIER not in pvmap.child_item_ids(t.children) and t.ground != FLY_BARRIER:
            continue
        if t.ground == FLY_BARRIER:
            t = pvmap.RawTile(t.house_id, t.flags, None, t.children)
        s = strip(t, pos[2])
        if s is None:
            drop.append(pos)
        else:
            new_tiles[pos] = s
    for x, y in opened:
        if x < W and y < H:
            walls[y, x] = False
    for x, y0, y1 in CLOSE:
        walls[y0:y1 + 1, x] = True
    print('opened %d tiles of the lines between Hoenn, Unova and Sinnoh' % len(opened))

    # the gaps where the map has nothing (between Sinnoh and the Orange Islands, west of Hoenn)
    # filled with sea, so the western world is one rectangle of sea to the map's edges
    vlab, _ = ndimage.label(~mapped)
    sizes = np.bincount(vlab.ravel())
    rim = set(np.unique(np.concatenate([vlab[0], vlab[-1], vlab[:, 0], vlab[:, -1]]))) - {0}
    yy, xx = np.mgrid[0:H, 0:W]
    fill = np.isin(vlab, [i for i in np.nonzero(sizes > VOID_SMALLEST)[0] if i in rim]) & (vlab > 0)
    fill &= (yy >= FILL_FROM_Y) & (xx < FILL_TO_X)
    sea_items = [(i, w) for i, w in brushes['sea'].items if w > 0]
    frng = np.random.default_rng(7)
    for y, x in zip(*np.nonzero(fill)):
        new_tiles[(int(x), int(y), Z)] = pvmap.RawTile(0, 0, None, pvmap.item_node(J.pick(frng, sea_items)))
    mapped |= fill
    print('filled %d empty tiles with sea' % fill.sum())

    # the open sea the regions now share, and its edge where the map ends
    lab, _ = ndimage.label(mapped & ~walls)
    ids = {lab[y, x] for x, y in SEEDS.values()}
    assert 0 not in ids, 'a seed is off the map or on a wall: %s' % SEEDS
    assert len(ids) == 1, 'Unova, Hoenn and Sinnoh are not joined: %s' % ids
    world = lab == ids.pop()
    # the void: where the map has nothing, in big stretches (not a missing tile here and there)
    vlab, n = ndimage.label(~mapped)
    sizes = np.bincount(vlab.ravel())
    # (and only out past the world's edge, joined to the map's border: not the unmapped hearts of
    # Hoenn's mountains, inside its land)
    rim = set(np.unique(np.concatenate([vlab[0], vlab[-1], vlab[:, 0], vlab[:, -1]]))) - {0}
    void = np.isin(vlab, [i for i in np.nonzero(sizes > VOID_SMALLEST)[0] if i in rim])
    edge = world & ndimage.binary_dilation(void, structure=np.ones((3, 3)))
    # and along the map's own north, west and south edges, like everywhere else the map ends
    edge[0, :] |= world[0, :]
    edge[:, 0] |= world[:, 0]
    edge[-1, :] |= world[-1, :]
    # only round Unova, Hoenn and Sinnoh's seas and the sea south of Johto: Johto's own fence (north
    # of y 960, east of x 1711) is done
    yy, xx = np.mgrid[0:H, 0:W]
    edge &= (xx < 1712) | (yy >= 960)
    for cx, cy0, cy1 in CLOSE:
        for y in range(cy0, cy1 + 1):
            if mapped[y, cx]:
                edge[y, cx] = True
    cells = [(int(x), int(y)) for y, x in zip(*np.nonzero(edge))]
    kx0, ky0, kx1, ky1 = KANTO
    assert not any(kx0 <= x <= kx1 and ky0 <= y <= ky1 for x, y in cells), 'the fence would touch Kanto'
    print('fence: %d tiles where the western world ends' % len(cells))

    cellset = set(cells)
    old = pvmap.read_tiles_raw(None, [(x, y, z) for x, y in cells for z in range(Z + 1)], data=data)
    wall = pvmap.item_node(FLY_BARRIER)
    on_land = 0
    for x, y in cells:
        for z in range(Z + 1):
            pos = (x, y, z)
            t = new_tiles.get(pos) or old.get(pos)
            if t is None:
                new_tiles[pos] = pvmap.RawTile(0, 0, None, wall)
            elif FLY_BARRIER in pvmap.child_item_ids(t.children) or t.ground == FLY_BARRIER:
                continue
            elif z < Z:
                new_tiles[pos] = pvmap.RawTile(t.house_id, t.flags, t.ground, t.children + wall)
            else:
                first = t.ground if t.ground is not None else pvmap.child_item_ids(t.children)[0]
                if first not in sea:
                    on_land += 1
                    new_tiles[pos] = pvmap.RawTile(t.house_id, t.flags, t.ground, t.children + wall)
                    continue
                ns = (x, y - 1) in cellset or (x, y + 1) in cellset
                ew = (x - 1, y) in cellset or (x + 1, y) in cellset
                buoy = J.BUOY_NS if ns and not ew else J.BUOY_EW if ew and not ns else J.BUOY
                new_tiles[pos] = pvmap.RawTile(t.house_id, t.flags, t.ground,
                                               t.children + pvmap.item_node(buoy) + wall)
    if on_land:
        print('  %d of its ground-floor tiles are on land (the wall alone there)' % on_land)
    pvmap.write_map(data, args.out, new_tiles, set(drop) - set(new_tiles))
    base_dir, out_dir = os.path.dirname(os.path.abspath(args.base)), os.path.dirname(os.path.abspath(args.out))
    if base_dir != out_dir:
        for name in ('map-spawn.xml', 'map-house.xml'):
            src = os.path.join(base_dir, name)
            if os.path.exists(src):
                shutil.copy(src, os.path.join(out_dir, name))
    print('wrote %s' % args.out)


if __name__ == '__main__':
    main()
