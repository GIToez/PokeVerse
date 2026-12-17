#!/usr/bin/env python3
"""The villain teams' hideouts of the new regions' stories, copied from Kanto and made their own.

    scripts/mapper/build_story_buildings.py [--map mapper/map/dev.otbm] [--only NAME ...] [--dry-run]

Celadon's Rocket Hideout (B1F to B4F under the Game Corner, as build_johto.UNDERGROUND copies it to
Mahogany) is copied for each team below, on four empty floors under its town, with that team's
floor (the black marble becomes Magma's volcanic mud floor, Aqua's blue-grey tiles, Galactic's iron) so the
three don't look like Mahogany's or each other's. The ways in:
- Magma's and Aqua's: Kanto's cave entrance (459 + 8260 + 8202, as build_endgame_caves.py sets it)
  flush in the foot of a south-facing rock face, with Kanto's ramp under it (1392, its top 1393 a
  tile north) in place of the hideout's stairs up. Each hideout is placed so its stairs come under
  the rock face (faces found with every floor of the hideout free under them).
- Galactic's: a Veilstone building is the HQ's front; a warp (the magic forcefield, 1387, carrying
  where it goes) inside it leads down, as the games' Galactic HQ is crossed by warp panels, and the
  HQ's stairs up become the warp back. (Under Veilstone floors 8 to 10 are its sewer's.)

A rerun rewrites the copies and the panels in place (it never reads its own copies as the source).
The story NPCs inside are placed by build_story_quests.py.
"""
import argparse
import collections
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import pvmap  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
ROCK = 919
WARP = 1387                         # magic forcefield (type teleport in items.xml)
ENTRANCE = [459, 8260, 8202]        # Kanto's cave entrance, set in a rock face
RAMP, RAMP_TOP = 1392, 1393         # Kanto's ramp out under it
STATUE = 1477                       # the statue north of the hideout's stairs (in the way of the ramp)
KANTO_FLOOR = 407                   # the hideout's black marble
OLD_FLOORS = {31118, 31129, 13291}       # team floors tried before (a rerun replaces them)
STAIRS_UP = 3688                    # the hideout's stairs up to the Game Corner

# Celadon's Rocket Hideout, as build_johto.UNDERGROUND copies it: its stairs up (src), and each
# floor's box, the seed its tiles are joined to and a neighbour (the sewer) whose non-rock tiles stay
HIDEOUT_SRC = (3776, 488)
HIDEOUT_FLOORS = {8: ((3700, 462, 3810, 552), (3776, 488), (3700, 466)),
                  9: ((3700, 455, 3810, 552), (3769, 535), (3700, 466)),
                  10: ((3695, 460, 3805, 556), (3752, 475), None),
                  11: ((3715, 455, 3810, 556), (3752, 518), None)}
ARRIVE = (2, 1)                     # where the warp sets you down: beside the stairs' place

# name: where the copy's stairs go (x, y), the floor its B1F goes on, its floor tile, and its way in:
# ('cave', the rock tile the entrance goes in) or ('warp', the warp's tile in the building, the tile
# beside it the way back sets you down)
HIDEOUTS = {
    # at the foot of the cliff east of Jagged Pass, by Mt. Chimney
    'Magma Hideout': {'dst': (673, 1294), 'z': 8, 'floor': 11139, 'way': ('cave', (673, 1295))},
    # in the sea cliff on Lilycove's east shore (reached by Surf, as in the games)
    'Aqua Hideout': {'dst': (1437, 1401), 'z': 8, 'floor': 31130, 'way': ('cave', (1437, 1402))},
    # under Veilstone, in from the building on its north side
    'Galactic HQ': {'dst': (1600, 2990), 'z': 11, 'floor': 9200, 'way': ('warp', (1562, 2946, 7), (1562, 2947, 7))},
}


def joined(start, cells):
    taken, queue = {start}, collections.deque([start])
    while queue:
        x, y = queue.popleft()
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                n = (x + dx, y + dy)
                if n in cells and n not in taken:
                    taken.add(n)
                    queue.append(n)
    return taken


def warp_node(to):
    props = struct.pack('<H', WARP) + bytes([pvmap.A_TELE_DEST]) + struct.pack('<HHB', *to)
    return bytes([pvmap.START, pvmap.ITEM]) + pvmap.escape(props) + bytes([pvmap.END])


def ids_of(t):
    return ([t.ground] if t.ground is not None else []) + pvmap.child_item_ids(t.children)


def without(children, drop):
    return b''.join(b for b in pvmap.split_items(children)
                    if struct.unpack_from('<H', pvmap.unescape(b[2:6]), 0)[0] not in drop)


def hideout_source(data):
    """{(dx, dy, floor): RawTile} relative to the stairs up, floors 8-11."""
    import autoborder
    rock = {i for i, _ in autoborder.Brushes()['mountain'].items}
    boxes = [b for b, _, _ in HIDEOUT_FLOORS.values()]
    raw = pvmap.read_region_raw(None, min(b[0] for b in boxes), min(b[1] for b in boxes),
                                max(b[2] for b in boxes), max(b[3] for b in boxes), set(HIDEOUT_FLOORS), data)
    out = {}
    for z, ((x0, y0, x1, y1), seed, neighbour) in HIDEOUT_FLOORS.items():
        inside = {(x, y) for (x, y, zz) in raw if zz == z and x0 <= x <= x1 and y0 <= y <= y1}
        if neighbour is not None:
            def ground(p):
                ids = ids_of(raw[(*p, z)])
                return ids[0] if ids else None
            inside -= joined(neighbour, {p for p in inside if ground(p) not in rock})
        inside = joined(seed, inside)
        for x, y in inside:
            out[(x - HIDEOUT_SRC[0], y - HIDEOUT_SRC[1], z)] = raw[(x, y, z)]
    return out


def retile(t, floor):
    """The tile with the Kanto floor swapped for the team's (the ground, or an item ground)."""
    if t.ground == KANTO_FLOOR:
        return pvmap.RawTile(0, t.flags, floor, t.children)
    if t.ground is None:
        blobs = pvmap.split_items(t.children)
        if blobs and struct.unpack_from('<H', pvmap.unescape(blobs[0][2:6]), 0)[0] == KANTO_FLOOR:
            return pvmap.RawTile(0, t.flags, floor, b''.join(blobs[1:]))
    return pvmap.RawTile(0, t.flags, t.ground, t.children)


def build(name, spec, source, data):
    dx0, dy0 = spec['dst']
    dz = spec['z'] - 8
    tiles = {}
    for (dx, dy, z), t in source.items():
        tiles[(dx0 + dx, dy0 + dy, z + dz)] = retile(t, spec['floor'])
    # the stairs up become the way back out
    stairs = [k for k, t in tiles.items() if k[2] == spec['z'] and STAIRS_UP in ids_of(t)]
    for k in stairs:
        t = tiles[k]
        tiles[k] = pvmap.RawTile(0, t.flags, t.ground, without(t.children, {STAIRS_UP}))
    top, ramp = (dx0, dy0, spec['z']), (dx0, dy0 + 1, spec['z'])
    if spec['way'][0] == 'cave':
        for k, item in ((ramp, RAMP), (top, RAMP_TOP)):
            t = tiles[k]
            tiles[k] = pvmap.RawTile(0, t.flags, t.ground, t.children + pvmap.item_node(item))
        k = (dx0, dy0 - 1, spec['z'])
        t = tiles[k]
        tiles[k] = pvmap.RawTile(0, t.flags, t.ground, without(t.children, {STATUE}))
        arrive = top
    else:
        t = tiles[top]
        tiles[top] = pvmap.RawTile(0, t.flags, t.ground, t.children + warp_node(spec['way'][2]))
        arrive = (dx0 + ARRIVE[0], dy0 + ARRIVE[1], spec['z'])
    return tiles, stairs, arrive


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--only', nargs='*')
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    data = open(args.map, 'rb').read()
    source = hideout_source(data)
    print('Rocket Hideout: %d tiles on floors 8-11' % len(source))
    new = {}
    for name, spec in HIDEOUTS.items():
        if args.only and name not in args.only:
            continue
        tiles, stairs, arrive = build(name, spec, source, data)
        # the floors must be empty but for an earlier run's copy (same place, same shape)
        xs, ys, zs = zip(*tiles)
        old = pvmap.read_region_raw(None, min(xs), min(ys), max(xs), max(ys), set(zs), data)
        # where something is already there, the copy's bare earth round its rooms gives way to it;
        # anything else of the copy may not land on it
        for k in [k for k in tiles if k in old and ids_of(tiles[k]) == [ROCK]]:
            del tiles[k]
        floors = {KANTO_FLOOR} | {h['floor'] for h in HIDEOUTS.values()} | OLD_FLOORS

        def same(a, b):        # an earlier run's copy: the same but for the team floor it had
            a, b = ids_of(a), ids_of(b)
            return a == b or (a[:1] and b[:1] and a[0] in floors and b[0] in floors and a[1:] == b[1:])
        clash = [k for k in tiles if k in old and not same(old[k], tiles[k])]
        if clash:
            sys.exit('%s: %d tiles already there, e.g. %s' % (name, len(clash), clash[:3]))
        new.update(tiles)
        way = spec['way']
        if way[0] == 'cave':
            ex, ey = way[1]
            near = pvmap.read_region_raw(None, ex - 1, ey, ex + 1, ey + 2, {6, 7}, data)
            here, front = near.get((ex, ey, 7)), near.get((ex, ey + 1, 7))
            assert here is not None and (ids_of(here)[:1] == [ROCK] or ids_of(here) == ENTRANCE), '%s: no rock face at %s' % (name, way[1])
            assert front is not None and ids_of(front)[:1] != [ROCK] and (ex, ey + 1, 6) not in near, name
            new[(ex, ey, 7)] = pvmap.RawTile(here.house_id, here.flags, None,
                                              b''.join(pvmap.item_node(i) for i in ENTRANCE))
            # the ground in front: no boulder or plant hiding the way in (the rock edge's flat
            # half stays, as build_endgame_caves.py leaves it)
            import autoborder
            borders = autoborder.Brushes().border_item_ids
            for dx in (-1, 0, 1):
                for dy in (1, 2):
                    t = near.get((ex + dx, ey + dy, 7))
                    if t is None:
                        continue
                    keep = [b for b in pvmap.split_items(t.children)
                            if (lambda i: 4456 <= i <= 4467 or (i in borders and not 4468 <= i <= 4479))(
                                struct.unpack_from('<H', pvmap.unescape(b[2:6]), 0)[0])]
                    if t.ground is None and pvmap.split_items(t.children):
                        keep = [pvmap.split_items(t.children)[0]] + [b for b in keep if b != pvmap.split_items(t.children)[0]]
                    new[(ex + dx, ey + dy, 7)] = pvmap.RawTile(t.house_id, t.flags, t.ground, b''.join(keep))
        else:
            at = way[1]
            raw = pvmap.read_tiles_raw(args.map, [at], data=data)
            t = raw[at]
            new[at] = pvmap.RawTile(t.house_id, t.flags, t.ground, without(t.children, {WARP}) + warp_node(arrive))
        print('%s: %d tiles, floors %d-%d, stairs %s, arrive %s' % (name, len(tiles), min(zs), max(zs), stairs, arrive))
    if not args.dry_run:
        pvmap.write_map(data, args.map, new)


if __name__ == '__main__':
    main()
