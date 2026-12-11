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
    ('Johto, the moat bridge', (2494, 531, 2504, 541), 7, 'flat-ns'),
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
    old_deck = {(x, y) for (x, y) in old if tiles[(x, y, zb)].has(DECK_OLD)}

    # Work along the bridge (u, the way across) and across it (v): u = x for a west-east bridge.
    xs, ys = [x for x, y in old_deck], [y for x, y in old_deck]
    ns = how.endswith('-ns')
    how = how.replace('-ns', '')
    P = (lambda u, v: (v, u)) if ns else (lambda u, v: (u, v))
    us = [y for x, y in old_deck] if ns else [x for x, y in old_deck]
    vs = [x for x, y in old_deck] if ns else [y for x, y in old_deck]
    ua, ub = min(us), max(us)
    if how == 'flat':
        # A town street's bridge is as wide as the street, square across the river.
        def ground(u, v):
            t = at(*P(u, v), zb)
            return None if t is None or (P(u, v) in old and t.ground in DECK_OLD | EDGE_OLD) else t.ground
        seen = [ground(u, v) for v in set(vs) for u in (ua - 1, ua - 2, ua - 3, ub + 1, ub + 2, ub + 3)]
        seen = [g for g in seen if g is not None and g not in WATER]
        street = {max(set(seen), key=seen.count)}             # the street's paving
        v_ok = lambda v: ground(ua - 1, v) in street and ground(ub + 1, v) in street
        va, vb = min(vs), max(vs)
        while v_ok(va - 1) and va > min(vs) - 6:
            va -= 1
        while v_ok(vb + 1) and vb < max(vs) + 6:
            vb += 1
    else:
        va, vb = min(vs), max(vs)
    deck = {P(u, v) for u in range(ua, ub + 1) for v in range(va, vb + 1)}

    # Strip the old bridge; whatever lay under it (water, or the bank) shows again.
    for (x, y) in sorted(old | deck):
        t = at(x, y, zb)
        assert t is not None, '%s: nothing at %d,%d,%d' % (name, x, y, zb)
        lift = [i for i in t.all() if i in DECK_OLD | EDGE_OLD]
        if how == 'raise' and (x, y) in deck:
            assert (x, y, zr) not in tiles, '%s: floor %d is taken at %d,%d' % (name, zr, x, y)
            tiles[(x, y, zr)] = T()
        if t.ground in DECK_OLD | EDGE_OLD or (t.ground is None and how != 'raised' and lift):
            near = []          # the nearest tiles across the bridge's line that aren't bridge
            for d in (1, 2, 3, 4, 5, 6):
                for side in (-1, 1):
                    q_at = (x + (side * d if ns else 0), y + (0 if ns else side * d))
                    q = at(*q_at, zb)
                    if q is not None and q.ground and q.ground not in DECK_OLD | EDGE_OLD and q_at not in old:
                        near.append(q)
            if not near or any(q.ground in WATER for q in near[:2]):
                t.ground = int(rng.choice(sorted(WATER & set(range(4820, 4826)))))
            else:
                # the bank: its ground and shore edges, as on the nearest bank tile along the river
                t.ground = near[0].ground
                t.keep(lambda i: i not in borders)
                t.add(*[i for i in near[0].ids if i in borders])
        t.keep(lambda i: i not in DECK_OLD | EDGE_OLD)
        if how == 'raise' and (x, y) in deck:
            t.keep(lambda i: i in borders)        # nothing left standing under the deck

    if how == 'raise':
        for v in range(va, vb + 1):
            for u, item, tail in ((ua - 1, RAMP_EAST, RAMP_EAST + 1), (ub + 1, STAIRS_WEST, None)):
                x, y = P(u, v)
                g = at(x, y, zb)
                assert g is not None and g.ground and g.ground not in WATER, \
                    '%s: the end at %d,%d is not on land' % (name, x, y)
                assert (x, y, zr) not in tiles, '%s: floor %d is taken at %d,%d' % (name, zr, x, y)
                g.keep(lambda i: i in borders)
                g.add(item)
                if tail:
                    q = at(x - 1, y, zb)
                    assert q is not None and q.ground and q.ground not in WATER, '%s: %d,%d' % (name, x - 1, y)
                    q.keep(lambda i: i in borders)
                    q.add(tail)
                top = T()
                top.add(STAIR_TOP)
                tiles[(x, y, zr)] = top
        report.append('%s: lifted to floor %d, a wooden ramp up at the west end, stairs at the east end'
                      % (name, zr))
    else:
        report.append('%s: restyled on floor %d' % (name, zr))

    # Kanto's deck, railed along both sides, with its lips and pillars.
    for (x, y) in deck:
        t = at(x, y, zr)
        if t is None:
            t = tiles[(x, y, zr)] = T()
        ups = [i for i in t.ids if i == STAIR_TOP]
        t.ground = DECK
        t.keep(lambda i: False)
        t.add(*ups)

    def side_tile(x, y):
        t = at(x, y, zr)
        if t is None:
            t = tiles[(x, y, zr)] = T()
        return t

    under = {}
    for u in range(ua, ub + 1):
        if ns:
            side_tile(va - 1, u).add(RAIL_V)
            at(vb, u, zr).add(RAIL_V)
            under[(va - 1, u)] = under[(vb, u)] = 'v'
        else:
            side_tile(u, va - 1).add(LIP_N, RAIL_H)
            at(u, vb, zr).add(RAIL_H)
            side_tile(u, vb + 1).add(LIP_S)
            under[(u, va - 1)] = under[(u, vb)] = 'h'
    if zr < 7:
        pillars = 0
        for (x, y), d in under.items():
            if d == 'h' and (x - ua) % PILLAR_EVERY not in (2, 3):
                continue
            b = at(x, y, zr + 1)
            if b is None or b.ground not in WATER or b.ids:
                continue
            b.add(PILLARS_H[(x - ua) % PILLAR_EVERY - 2] if d == 'h' else PILLARS_V[y % 2])
            pillars += 1
        report[-1] += ', %d pillars' % pillars
    report[-1] += ' (%d by %d)' % (ub - ua + 1, vb - va + 1)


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
