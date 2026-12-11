#!/usr/bin/env python3
"""Gives every bridge outside Kanto Kanto's look (Nugget Bridge, Silence Bridge) on the dev map.

    scripts/mapper/edit_bridges.py --out <folder>/map.otbm [--base mapper/map/dev.otbm]

Kanto's bridges: a wooden deck (9067) railed along both sides (5315 / 5316), the north side's rail
on a lip (434) and a lip under the south side (435), one floor up on pillars in the water, reached
by wooden stairs or ramps at the ends. Each bridge in BRIDGES is one of:

- 'raised': already one floor up; restyled where it stands (shape, stairs and ends kept).
- 'flat':   a short bridge in a town street; restyled where it stands, on the street's floor (a
            hill and ramps in the street would be in the way).
- 'raise':  a flat route bridge, lifted one floor: wooden ramps up at its west end (3679, there
            are no wooden stairs up eastwards) and wooden stairs at its east end (5260, like
            Nugget Bridge's), then restyled.

Kanto is never touched (its box is refused), nor are the bamboo catwalks between cliffs, which
are Kanto's too, nor the piers out to the boats. Everything that isn't part of a bridge stays as
it is.
"""
import argparse
import os
import shutil
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import autoborder  # noqa: E402
import build_johto as J  # noqa: E402
import pvmap  # noqa: E402

KANTO = (3150, 0, 4800, 1150)

# (where, box x0, y0, x1, y1 round the bridge, its floor, how)
BRIDGES = [
    ('Johto, the moat bridge', (2494, 531, 2504, 541), 7, 'flat'),
    ('Johto, river bridge east of the hills', (2901, 704, 2916, 713), 6, 'raised'),
    ('Johto, river bridge by the woods', (2792, 784, 2809, 794), 7, 'raise'),
    ('Johto, town bridge', (2521, 811, 2533, 819), 7, 'flat'),
    ('Johto, town bridge', (2518, 831, 2531, 841), 7, 'flat'),
    ('Johto, town bridge', (2406, 1034, 2419, 1046), 7, 'flat'),
    ('Hoenn, river bridge (north)', (910, 1230, 937, 1240), 5, 'raise'),
    ('Hoenn, river bridge (middle)', (949, 1313, 974, 1323), 6, 'raise'),
    ('Hoenn, river bridge (south)', (933, 1404, 948, 1414), 7, 'raise'),
    ('Hoenn, crater lake bridge', (1078, 1213, 1113, 1222), 6, 'raised'),
]

DECK_OLD = {6210, 20727, 20730, 20731, 20732} | set(range(14844, 14853))
EDGE_OLD = ({6211, 6212, 6213, 6214, 6215, 6216, 6217, 6218, 6219, 6220, 3758, 3761, 3768, 3769, 3772, 3773,
             21249} | set(range(20790, 20811)) | set(range(21036, 21045)) | set(range(14865, 14881)))
CORE_EDGE = {6211, 6212} | set(range(14865, 14881)) | set(range(20790, 20811))   # makes a tile part of a bridge
DECK, LIP_N, LIP_S = 9067, 434, 435
RAIL_H, RAIL_V = 5315, 5316
PILLARS_H, PILLARS_V = (5322, 5325), (5330, 5328)
PILLAR_EVERY = 6
STAIR_TOP = J.RAMP_TOP            # 459
RAMP_EAST, STAIRS_WEST = 3679, 5260
GOES_UP = {459, 3679, 3681, 3683, 3685, 5258, 5259, 5260, 1388, 1390, 1392, 1394}
WATER = J.WATER_IDS
SIDES = {'n': (0, -1), 's': (0, 1), 'w': (-1, 0), 'e': (1, 0)}


class T:
    """A tile being edited: its RawTile's house and flags, ground id and item nodes (kept byte for
    byte, attributes and all), and the ids of those items."""

    def __init__(self, raw=None):
        self.house, self.flags = (raw.house_id, raw.flags) if raw else (0, 0)
        self.ground = raw.ground if raw else None
        self.nodes = pvmap.split_items(raw.children) if raw else []
        self.ids = [pvmap.child_item_ids(n)[0] for n in self.nodes]
        if self.ground is None and self.ids and self.ids[0] not in EDGE_OLD | GOES_UP:
            # a ground stored as the first item
            self.ground = self.ids.pop(0)
            self.nodes.pop(0)
        self.orig, self.was = raw, self.all()

    def all(self):
        return ([self.ground] if self.ground else []) + self.ids

    def has(self, ids):
        return bool(set(self.all()) & ids)

    def keep(self, test):
        kept = [(i, n) for i, n in zip(self.ids, self.nodes) if test(i)]
        self.ids, self.nodes = [i for i, _ in kept], [n for _, n in kept]

    def add(self, *ids):
        for i in ids:
            self.ids.append(i)
            self.nodes.append(pvmap.item_node(i))

    def empty(self):
        return self.ground is None and not self.ids

    def raw(self):
        return pvmap.RawTile(self.house, self.flags, self.ground, b''.join(self.nodes))


def is_bridge(t):
    return t is not None and t.has(DECK_OLD | CORE_EDGE)


def convert(name, box, zb, how, tiles, borders, rng, report):
    x0, y0, x1, y1 = box
    assert x1 < KANTO[0] or x0 > KANTO[2] or y0 > KANTO[3], '%s: Kanto is not to be changed' % name
    inside = lambda x, y: x0 <= x <= x1 and y0 <= y <= y1
    at = lambda x, y, z: tiles.get((x, y, z))
    zr = zb - 1 if how == 'raise' else zb
    old = {(x, y) for (x, y, z), t in tiles.items() if z == zb and inside(x, y) and is_bridge(t)}
    assert old, '%s: no bridge at %d,%d floor %d' % (name, x0, y0, zb)
    deck = {(x, y) for (x, y) in old if tiles[(x, y, zb)].has(DECK_OLD)}

    if how == 'raise':
        # Square its ends (Kanto's are square): every deck row runs the full length.
        rows = sorted({y for x, y in deck})
        xa, xb = min(x for x, y in deck), max(x for x, y in deck)
        for y in rows:
            for x in range(xa, xb + 1):
                if (x, y) not in deck:
                    t = at(x, y, zb)
                    assert t is not None and t.ground not in WATER, '%s: %d,%d' % (name, x, y)
                    t.add(6210)       # a placeholder plank, lifted and restyled below
                    deck.add((x, y))
                    old.add((x, y))
        # Lift it: the bridge's own items go up a floor, the water or bank under it stays.
        for (x, y) in sorted(old):
            t = tiles[(x, y, zb)]
            assert (x, y, zr) not in tiles, '%s: floor %d is taken at %d,%d' % (name, zr, x, y)
            up = T()
            up.add(*[i for i in t.all() if i in DECK_OLD | EDGE_OLD])
            tiles[(x, y, zr)] = up
            if t.ground in DECK_OLD | EDGE_OLD:
                # what lay under it: the water or ground of the tiles beside it across the bridge
                near = [at(x, y + d, zb) for d in (-1, 1, -2, 2, -3, 3, -4, 4)]
                near = [n.ground for n in near if n is not None and n.ground and n.ground not in DECK_OLD | EDGE_OLD]
                wet = [g for g in near[:2] if g in WATER]
                t.ground = int(rng.choice(sorted(WATER & set(range(4820, 4826))))) if wet else near[0]
            t.keep(lambda i: i not in DECK_OLD | EDGE_OLD)
            if (x, y) in deck:
                t.keep(lambda i: i in borders)        # nothing left standing under the deck
        rows = sorted({y for x, y in deck})
        for y in rows:
            xs = [x for x, yy in deck if yy == y]
            w, e = min(xs) - 1, max(xs) + 1
            for x, item in ((w, RAMP_EAST), (e, STAIRS_WEST)):
                g = at(x, y, zb)
                assert g is not None and g.ground and g.ground not in WATER, \
                    '%s: the %s end at %d,%d is not on land' % (name, 'west' if x == w else 'east', x, y)
                assert (x, y, zr) not in tiles, '%s: floor %d is taken at %d,%d' % (name, zr, x, y)
                g.keep(lambda i: i in borders)
                g.add(item)
                top = T()
                top.add(STAIR_TOP)
                tiles[(x, y, zr)] = top
        report.append('%s: lifted to floor %d, ramps up at the west end, stairs at the east end' % (name, zr))
    else:
        report.append('%s: restyled on floor %d' % (name, zr))

    # Restyle: strip the old bridge, then Kanto's deck, rails, lips and pillars.
    for (x, y) in old:
        t = tiles[(x, y, zr)]
        t.keep(lambda i: i not in DECK_OLD | EDGE_OLD)
        if t.ground in DECK_OLD | EDGE_OLD:
            t.ground = None
    for (x, y) in deck:
        t = tiles[(x, y, zr)]
        t.ground = DECK
        t.keep(lambda i: i not in borders)

    def walkable(x, y):
        if (x, y) in deck:
            return True
        t = at(x, y, zr)
        if t is None:
            return False
        if t.has(GOES_UP):
            return True
        return t.ground is not None and t.ground not in WATER

    def side_tile(x, y):
        t = at(x, y, zr)
        if t is None:
            t = tiles[(x, y, zr)] = T()
        return t

    under = {}
    for (x, y) in sorted(deck):
        for s, (dx, dy) in SIDES.items():
            nx, ny = x + dx, y + dy
            if walkable(nx, ny):
                continue
            if s == 'n':
                side_tile(nx, ny).add(LIP_N, RAIL_H)
                under[(nx, ny)] = 'h'
            elif s == 's':
                tiles[(x, y, zr)].add(RAIL_H)
                side_tile(nx, ny).add(LIP_S)
                under[(x, y)] = 'h'
            elif s == 'w':
                side_tile(nx, ny).add(RAIL_V)
                under[(nx, ny)] = 'v'
            else:
                tiles[(x, y, zr)].add(RAIL_V)
                under[(x, y)] = 'v'
    if zr < 7:
        pillars = 0
        for (x, y), d in under.items():
            if d == 'h' and (x - x0) % PILLAR_EVERY not in (2, 3):
                continue
            b = at(x, y, zr + 1)
            if b is None or b.ground not in WATER or b.ids:
                continue
            b.add(PILLARS_H[(x - x0) % PILLAR_EVERY - 2] if d == 'h' else PILLARS_V[y % 2])
            pillars += 1
        report[-1] += ', %d pillars' % pillars
    report[-1] += ' (%d deck tiles)' % len(deck)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', default=os.path.join(J.ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--out', required=True)
    args = ap.parse_args()
    if os.path.abspath(args.base) == os.path.abspath(args.out):
        raise SystemExit('--out must not be the base map')
    data = open(args.base, 'rb').read()
    borders = autoborder.Brushes().border_item_ids
    rng = np.random.default_rng(57)
    want = {(x, y, z) for _n, (x0, y0, x1, y1), zb, _h in BRIDGES
            for x in range(x0 - 1, x1 + 2) for y in range(y0 - 1, y1 + 2) for z in range(zb - 1, zb + 2)}
    tiles = {p: T(r) for p, r in pvmap.read_tiles_raw(None, want, data=data).items()}
    before, report = set(tiles), []
    for name, box, zb, how in BRIDGES:
        convert(name, box, zb, how, tiles, borders, rng, report)
    new_tiles = {p: t.raw() for p, t in tiles.items() if not t.empty() and (t.orig is None or t.all() != t.was)}
    remove = {p for p, t in tiles.items() if t.empty() and p in before}
    pvmap.write_map(data, args.out, new_tiles, remove)
    for base in ('map-spawn.xml', 'map-house.xml'):
        src = os.path.join(os.path.dirname(args.base), base)
        if os.path.exists(src):
            shutil.copy(src, os.path.join(os.path.dirname(args.out), base))
    print('\n'.join(report))
    print('wrote %s: %d tiles changed, %d removed' % (args.out, len(new_tiles), len(remove)))


if __name__ == '__main__':
    main()
