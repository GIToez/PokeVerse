#!/usr/bin/env python3
"""Gives the generated regions' land Kanto's look, without moving anything players use.

    scripts/mapper/restyle_terrain.py --box x0 y0 x1 y1 [--map mapper/map/dev.otbm] [--preview out.png]
        [--floor 7] [--scale 0.5] [--seed 5] [--dry-run]
    scripts/mapper/restyle_terrain.py --region unova|sinnoh|hoenn|johto ...

Johto, Hoenn, Sinnoh and Unova were laid out by scripts (build_region.py, build_johto.py) and look
it next to hand-made Kanto: every tree and stone sprinkled evenly over flat ground, snowy terraces
ringed by "snowy mountain" whose icy border reads as a strip of water along every cliff, rings of
cliff with nothing at their feet, vegetation growing out of solid rock. Here, for every floor of the
box, outside towns, houses and anything built (and two tiles round them):

  * snowy cliffs: the snowy-mountain ring round a walkable snowy terrace becomes Kanto's rock
    (mountain, with its edge and gravel borders), so the cliff faces are grey rock under snow, not ice;
  * nothing grows on solid rock: grass tufts, bushes and trees on mountain ground go;
  * the trees, rocks and small things on open ground are gathered into Kanto's clumps and glades:
    as many trees as before (the same kinds), but in woods with clearings between them instead of
    one every few tiles; stones and rubble along the feet and tops of the cliffs; tufts, flowers and
    snow drifts in patches;
  * the ground under all of it is re-bordered the way RME's auto-border does (autoborder.py).

Nothing that blocks is put on a spawn, an NPC, a road, the tiles next to anything built, or where
it would cut a walkable area in two: a placement that splits one is taken back. Kanto and the
Orange Islands are never touched.
"""
import argparse
import collections
import os
import re
import struct
import sys

import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import autoborder  # noqa: E402
import johto_edit  # noqa: E402
import pvmap  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
RME = os.path.join(ROOT, 'mapper', 'RME', 'data', '854')
DEV = os.path.join(ROOT, 'mapper', 'map', 'dev.otbm')
SPAWNS = os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml')
ITEMS_OTB = os.path.join(ROOT, 'core', 'server', 'data', 'items', 'items.otb')

# 079-weather.lua's boxes
REGIONS = {
    'johto': (1700, 20, 3048, 1270),
    'unova': (0, 0, 1750, 960),
    'sinnoh': (100, 2250, 2300, 3742),
    'hoenn': (48, 773, 2224, 2304),
}
NEVER = [(2641, 1311, 4647, 3486)]  # the Orange Islands (Kanto is outside every box)

NATURAL_GROUNDS = {'grass', 'snow', 'sand', 'dirt', 'mountain top ground', 'rocky ground', 'frozen mud',
                   'dried grass', 'mountain', 'snowy mountain', 'lawn', 'light dirt', 'white gravel'}
SOFT_GROUNDS = {'grass', 'rocky ground', 'snow', 'sand', 'mountain top ground', 'rocky ground', 'frozen mud', 'dried grass',
                'lawn', 'white gravel'}  # open ground decoration may go on (dirt is roads and patches)
ROCK_GROUNDS = {'mountain', 'snowy mountain'}

# decoration kinds, from doodads.xml (and PokeVerse's own pines)
TREE_BRUSHES = ('green trees', 'trees', 'dead trees', 'snowy dead trees', 'snowy alive trees', 'snowy trees')
ROCK_BRUSHES = ('gray rocks', 'snowy rocks', 'small snowy rocks', 'mossy rocks', 'brown rocks')
SMALL_BRUSHES = ('grass tufts', 'small rocks', 'flowers', 'yellow flowers', 'snow drift', 'grass things',
                 'small mushrooms', 'loose gravel', 'gravel')
BUSH_BRUSHES = ('bushes', 'dead bushes', 'blueberry bushes')
EXTRA_TREES = {8139, 7023, 2698, 7022, 7021, 7020, 2697}   # PokeVerse's snowy pines and firs
EXTRA_SMALL = {6609, 6610, 6611}                            # snow drifts
VEGETATION_ON_ROCK = ('grass tufts', 'bushes', 'flowers', 'yellow flowers', 'grass things', 'green trees',
                      'trees', 'snowy alive trees', 'snowy trees', 'dead bushes', 'blueberry bushes')

# Kanto's look, measured round Mt. Moon and Viridian Forest
WOOD_SCALE = 9.0        # size of the woods' noise, tiles
WOOD_SHARE = 0.30       # share of open ground inside woods
TREE_IN_WOOD = 0.42     # chance of a tree on a tile in a wood (before matching the old count)
SMALL_SCALE = 4.0
SMALL_SHARE = 0.22
SMALL_IN_PATCH = 0.30
DENSER = [False]        # set by --denser
GREEN_GROUNDS = ('grass', 'lawn', 'jungle grass', 'dirt')
FALLEN = {2711}         # RME's "green trees" fallen log: not for a line of trees
KANTO_TUFTS = 0.2        # with --denser, the least share of open grass with a tuft or flower
KANTO_TREES = 0.05       # trees and bushes per open grass tile in Kanto
TREE_BOOST = 1.0        # (KANTO_TREES and KANTO_TUFTS give Kanto's density; a boost would compound run after run)
SMALL_BOOST = 1.0
CLIFF_LINE = 0.4        # with --denser, this share of the tiles along a cliff gets a tree too
CLIFF_HUG = 6.0         # trees this many times likelier along a cliff's top and foot (Kanto's)
CLIFF_HUG_REACH = 2
ROCK_NEAR_CLIFF = 0.16  # chance of a stone on open ground next to a cliff
ROCK_ELSEWHERE = 0.004
BUILT_MARGIN = 2
ROCKY_REACH = 4         # on the floors above the ground, grass this close to a cliff may be bare rock
ROCKY_SHARE = 0.45      # ... where the patch noise says so (Kanto's rocky ledges round Mt. Moon)
ROCKY_LEDGES = False    # tried: the patches came out as thin grey slivers along the cliffs
CONVERT_SNOW_CLIFFS = False  # tried: Kanto's snow cliffs (the Seafoam Islands) are snowy mountain too
SNOW_SPECK_SHARE = 0.3  # specks on snow: this share of the small things' density (more reads as gravel)
SNOW_SPECKS = (6715, 6716, 6717, 6718)  # 'floating ice': the grey specks Kanto scatters over its snow
SNOWY = ('snow', 'frozen mud', 'ice')

FOUR = ((0, -1), (-1, 0), (1, 0), (0, 1))
EIGHT = autoborder.NEIGHBOURS


def doodad_ids():
    s = open(os.path.join(RME, 'doodads.xml'), encoding='utf-8', errors='ignore').read()
    out = {}
    for m in re.finditer(r'<brush name="([^"]+)"[^>]*type="(?:doodad|carpet)"(.*?)</brush>', s, re.S):
        ids = [int(i) for i in re.findall(r'<item id="(\d+)"', m.group(2))]
        out.setdefault(m.group(1), [])
        out[m.group(1)] += ids
    return out


DECORATION_LAYOUTS = os.path.join(ROOT, 'core', 'server', 'data', 'lib', 'ps', 'config', 'decorationLayouts.lua')


def spawn_points(path):
    """Tiles nothing blocking may go on: every spawned monster and NPC, and every spot the holiday
    decorations put a prop on (decorationLayouts.lua)."""
    pts = set()
    for m in re.finditer(r'x = (\d+), y = (\d+), z = (\d+)', open(DECORATION_LAYOUTS).read()):
        pts.add((int(m.group(1)), int(m.group(2)), int(m.group(3))))
    s = open(path, encoding='utf-8').read()
    for m in re.finditer(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"[^>]*>(.*?)</spawn>', s, re.S):
        cx, cy, cz = int(m.group(1)), int(m.group(2)), int(m.group(3))
        for mm in re.finditer(r'<(?:monster|npc) name="[^"]+" x="(-?\d+)" y="(-?\d+)"(?: z="(\d+)")?', m.group(4)):
            pts.add((cx + int(mm.group(1)), cy + int(mm.group(2)), int(mm.group(3)) if mm.group(3) else cz))
    return pts


class Noise:
    def __init__(self, rng, shape):
        self.rng, self.shape = rng, shape

    def field(self, scale):
        n = ndimage.gaussian_filter(self.rng.standard_normal(self.shape), scale)
        return (n - n.mean()) / (n.std() + 1e-9)


def restyle(tiles, box, rng, spawns, B, otb, D):
    """tiles: {(x, y, z): [ids]}; returns {(x, y, z): [ids]} of the tiles that change."""
    x0, y0, x1, y1 = box
    W, H = x1 - x0 + 1, y1 - y0 + 1
    tree_ids = set(EXTRA_TREES)
    for n in TREE_BRUSHES:
        tree_ids.update(D.get(n, ()))
    rock_ids = set()
    for n in ROCK_BRUSHES:
        rock_ids.update(D.get(n, ()))
    small_ids = set(EXTRA_SMALL)
    for n in SMALL_BRUSHES:
        small_ids.update(D.get(n, ()))
    bush_ids = set()
    for n in BUSH_BRUSHES:
        bush_ids.update(D.get(n, ()))
    deco_ids = tree_ids | rock_ids | small_ids | bush_ids
    # what is gathered and laid out again: trees, bushes and the small things; blocking rocks and
    # border pieces stay where they are (the generator built cliff faces with some of them)
    movable = (tree_ids | bush_ids | small_ids | {i for i in rock_ids if not otb.blocks(i)}) - B.border_item_ids
    veg_on_rock = set(EXTRA_TREES)
    for n in VEGETATION_ON_ROCK:
        veg_on_rock.update(D.get(n, ()))
    border_ids = B.border_item_ids
    snowy_trees = set(EXTRA_TREES)
    for n in ('snowy dead trees', 'snowy alive trees', 'snowy trees'):
        snowy_trees.update(D.get(n, ()))
    grass_small = set()
    for n in ('grass tufts', 'flowers', 'yellow flowers', 'grass things', 'royal flowers', 'sunflowers'):
        grass_small.update(D.get(n, ()))
    snow_rocks = list(D.get('snowy rocks', [7000]))
    gray_rocks = [i for i in D.get('gray rocks', []) if otb.blocks(i)] or [1285]
    small_rocks = [i for i in D.get('small rocks', []) if not otb.blocks(i)] or [3610]

    def brush_of(gid):
        return B.by_item.get(gid)

    out = {}
    changed_ground = set()
    floors = sorted({k[2] for k in tiles})
    for z in floors:
        # grids for this floor
        ground = np.full((H, W), None, object)
        items = {}
        built = np.zeros((H, W), bool)
        covered = np.zeros((H, W), bool)
        for (x, y, zz), ids in tiles.items():
            if not (x0 <= x <= x1 and y0 <= y <= y1):
                continue
            if zz == z - 1 and ids:
                covered[y - y0, x - x0] = True
            if zz != z or not ids:
                continue
            ix, iy = x - x0, y - y0
            b = brush_of(ids[0])
            ground[iy, ix] = b
            items[(ix, iy)] = ids
            others = [i for i in ids[1:] if i not in border_ids and i not in deco_ids]
            if b is None or b.name not in NATURAL_GROUNDS or others:
                built[iy, ix] = True
        present = np.array([[ground[iy, ix] is not None for ix in range(W)] for iy in range(H)])
        if not present.any():
            continue
        near_built = ndimage.binary_dilation(built, iterations=BUILT_MARGIN) | covered
        name = np.array([[g.name if g is not None else '' for g in row] for row in ground])
        rockg = np.isin(name, list(ROCK_GROUNDS))
        soft = np.isin(name, list(SOFT_GROUNDS))
        new_ground = {}

        # 1. snowy cliffs become rock: the snowy-mountain ring round walkable ground
        walk_ground = present & ~rockg & ~np.isin(name, ['', 'void'])
        ring = (name == 'snowy mountain') & ndimage.binary_dilation(walk_ground, structure=np.ones((3, 3)))
        ring &= ~near_built
        if CONVERT_SNOW_CLIFFS:
            mountain = B['mountain']
            for iy, ix in zip(*np.nonzero(ring)):
                new_ground[(ix, iy)] = mountain
        rockg_after = rockg.copy()

        def g_after(ix, iy):
            if (ix, iy) in new_ground:
                return new_ground[(ix, iy)]
            if 0 <= ix < W and 0 <= iy < H:
                return ground[iy, ix]
            return None

        # 1b. the hills' ledges: on the floors above the ground, the grass along the cliffs turns to
        # bare rock in patches, as Kanto's ledges round Mt. Moon
        if ROCKY_LEDGES and z < 7:
            rocky_noise = Noise(rng, (H, W)).field(3.5)
            near_cliff = ndimage.distance_transform_edt(~rockg) <= ROCKY_REACH
            want = (name == 'grass') & near_cliff & ~near_built & (rocky_noise > np.quantile(rocky_noise, 1 - ROCKY_SHARE))
            rocky = B['rocky ground']
            for iy, ix in zip(*np.nonzero(want)):
                if any(otb.blocks(i) for i in items.get((ix, iy), [])[1:]):
                    continue
                new_ground[(ix, iy)] = rocky
                name[iy, ix] = 'rocky ground'

        # 2. decoration: gather what's there, then lay it out again in clumps
        cliff = ndimage.binary_dilation(rockg_after, structure=np.ones((3, 3))) & ~rockg_after
        eligible = soft & ~near_built
        old_trees = collections.Counter()
        old_small = collections.Counter()
        biome_trees = collections.defaultdict(collections.Counter)  # ground name -> tree ids
        new_items = {}
        for (ix, iy), ids in items.items():
            gname = name[iy, ix]
            if rockg_after[iy, ix] and not near_built[iy, ix]:
                keep = [i for i in ids[1:] if i not in veg_on_rock]
                if len(keep) != len(ids) - 1:
                    new_items[(ix, iy)] = [ids[0]] + keep
                continue
            if not eligible[iy, ix]:
                continue
            for i in ids[1:]:
                if i not in movable or (gname not in SNOWY and i not in tree_ids and i not in bush_ids):
                    continue
                if i in tree_ids or i in bush_ids:
                    old_trees[gname] += 1
                    biome_trees[gname][i] += 1
                else:
                    old_small[gname] += 1
            new_items[(ix, iy)] = [ids[0]] + [i for i in ids[1:] if i not in movable or
                                              (gname not in SNOWY and i not in tree_ids and i not in bush_ids)]

        noise = Noise(rng, (H, W))
        wood = noise.field(WOOD_SCALE)
        patch = noise.field(SMALL_SCALE)
        wood_cut = np.quantile(wood[eligible], 1 - WOOD_SHARE) if eligible.any() else 0
        patch_cut = np.quantile(patch[eligible], 1 - SMALL_SHARE) if eligible.any() else 0
        blocked_now = np.zeros((H, W), bool)   # blocking things left on tiles we don't redecorate
        for (ix, iy), ids in items.items():
            if (ix, iy) in new_items:
                ids = new_items[(ix, iy)]
            g = g_after(ix, iy)
            if any(otb.blocks(i) for i in ids) or (g is not None and g.name in ROCK_GROUNDS):
                blocked_now[iy, ix] = True
        walk_before = present & ~blocked_now
        no_block = np.zeros((H, W), bool)
        for (x, y, zz) in spawns:
            if zz == z and x0 <= x <= x1 and y0 <= y <= y1:
                no_block[y - y0, x - x0] = True
        no_block |= (name == 'dirt') | (name == 'light dirt')
        no_block = ndimage.binary_dilation(no_block, iterations=1) & ~(name == 'dirt') | no_block

        # the tiles along a cliff: next to rock on this floor (a cliff's foot) or next to nothing
        # (a raised top's edge)
        edge_of = rockg_after | ~present
        hug = (ndimage.distance_transform_edt(~edge_of) <= CLIFF_HUG_REACH) & present & ~rockg_after
        hug_ok = hug & (rng.random((H, W)) < 0.5)   # half the tiles right at the rock may hold a tree too
        placed = {}
        block = blocked_now.copy()
        walk = walk_before.copy()

        def keeps_ways_open(ix, iy):
            """A blocker here can't cut a way through: the open tiles round it (4-connected along
            the ring of 8 neighbours) stay one group (a "simple point")."""
            ring_ = [(ix - 1, iy - 1), (ix, iy - 1), (ix + 1, iy - 1), (ix + 1, iy), (ix + 1, iy + 1), (ix, iy + 1),
                     (ix - 1, iy + 1), (ix - 1, iy)]
            open_ = [0 <= x_ < W and 0 <= y_ < H and walk[y_, x_] and not block[y_, x_] for x_, y_ in ring_]
            # runs of open tiles round the ring (trainers walk diagonally too): one run means the
            # blocker only bites into the edge of the open ground, two would split it
            runs = sum(1 for i in range(8) if open_[i] and not open_[i - 1])
            if all(open_):
                runs = 1
            groups = runs
            sides = sum(open_[i] for i in (1, 3, 5, 7))
            return groups <= 1 and sides >= 2

        tree_plan = dict(old_trees)
        if DENSER[0]:
            for gname in GREEN_GROUNDS:
                if (name == gname).any():
                    tree_plan.setdefault(gname, 0)
        for gname, count in tree_plan.items():
            cand = eligible & (name == gname) & ~no_block & ~(cliff & ~hug_ok)
            if not cand.any():
                continue
            weights = np.where(wood > wood_cut, 1.0, 0.04) * cand
            weights *= np.clip(wood - wood.min(), 0.05, None)
            # Kanto's cliffs are lined with trees along their tops and feet
            weights = np.where(hug, np.maximum(weights, 0.3) * CLIFF_HUG, weights) * cand
            ys, xs = np.nonzero(weights)
            p = weights[ys, xs] / weights[ys, xs].sum()
            order = rng.choice(len(ys), size=len(ys), replace=False, p=p)
            kinds = list(biome_trees[gname].keys())
            if not kinds:   # (a rebuilt hilltop: the trees of the green ground round it)
                for g in GREEN_GROUNDS:
                    biome_trees[gname].update(biome_trees.get(g, {}))
                kinds = list(biome_trees[gname].keys()) or sorted(D.get('green trees', ()))[:4]
            # snowy trees on snow and green ones elsewhere (the generator mixed them)
            fit = [k for k in kinds if (k in snowy_trees) == (gname in SNOWY)]
            if fit:
                kinds = fit
            elif gname in SNOWY:
                kinds = [2698, 7023, 8139]
            kw = np.array([biome_trees[gname][k] if k in biome_trees[gname] else 1 for k in kinds], float)
            kw /= kw.sum()
            if gname in GREEN_GROUNDS and DENSER[0]:
                # Kanto's green country is denser; and a hill whose top was rebuilt lost its trees,
                # so at least Kanto's share of the open ground gets one (KANTO_TREES)
                count = max(int(round(count * TREE_BOOST)), int(round(cand.sum() * KANTO_TREES)))
            n = 0
            for j in order:
                if n >= count:
                    break
                ix, iy = xs[j], ys[j]
                if block[iy, ix] or not keeps_ways_open(ix, iy):
                    continue
                placed[(ix, iy)] = int(rng.choice(kinds, p=kw))
                block[iy, ix] = True
                n += 1

        if DENSER[0]:
            # and Kanto's line of trees along the cliffs, over and above the count
            # (a tile already closed by the cliff's gravel border can take a tree: it closes nothing)
            edge_closed = np.zeros((H, W), bool)
            for (ix, iy), ids in items.items():
                if block[iy, ix] and (ix, iy) not in placed and not otb.blocks(ids[0]) and all(
                        i in border_ids or not otb.blocks(i) for i in ids[1:]):
                    edge_closed[iy, ix] = True
            line = hug & eligible & ~no_block & np.isin(name, GREEN_GROUNDS) & (~block | edge_closed)
            green_kinds = collections.Counter()
            standing = (set(D.get('green trees', ())) | set(D.get('bushes', ()))) - FALLEN   # no logs
            for g in GREEN_GROUNDS:
                green_kinds.update({k: v for k, v in biome_trees.get(g, {}).items() if k in standing})
            kinds = list(green_kinds) or sorted(D.get('green trees', ()))[:4]
            kw = np.array([green_kinds.get(k, 1) for k in kinds], float)
            kw /= kw.sum()
            ys, xs = np.nonzero(line & (rng.random((H, W)) < CLIFF_LINE))
            if os.environ.get('RESTYLE_DEBUG'):
                print('  line %d, hug&eligible %d, ~no_block %d, green %d, ~block %d, kinds %s, ways %d' % (
                    line.sum(), (hug & eligible).sum(), (hug & eligible & ~no_block).sum(),
                    (hug & eligible & np.isin(name, GREEN_GROUNDS)).sum(), (hug & ~block).sum(), kinds[:3],
                    sum(keeps_ways_open(ix, iy) for ix, iy in zip(xs, ys))))
            for ix, iy in zip(xs, ys):
                if not edge_closed[iy, ix] and (block[iy, ix] or not keeps_ways_open(ix, iy)):
                    continue
                placed[(ix, iy)] = int(rng.choice(kinds, p=kw))
                block[iy, ix] = True
        if os.environ.get('RESTYLE_DEBUG'):
            ph = sum(1 for (ix, iy) in placed if hug[iy, ix])
            print('z%d hug %d (eligible %d, cliff %d, near_built %d) placed %d, in hug %d' % (
                z, hug.sum(), (hug & eligible).sum(), (hug & cliff).sum(), (hug & near_built).sum(), len(placed), ph))
        desert_kinds = {i: 1 for n in ('sand dune', 'sand pile', 'sand gravel', 'small rocks') for i in D.get(n, ())}
        small_kinds = collections.defaultdict(collections.Counter)
        for (ix, iy), ids in items.items():
            for i in ids[1:]:
                if (i in small_ids or i in rock_ids) and not otb.blocks(i):
                    small_kinds[name[iy, ix]][i] += 1
        small_plan = dict(old_small)
        green_small = collections.Counter()
        for g in GREEN_GROUNDS:
            green_small.update(small_kinds.get(g, {}))
        if DENSER[0]:
            for g in GREEN_GROUNDS:
                if (name == g).any():
                    small_plan.setdefault(g, 0)
        for gname, count in small_plan.items():
            kinds = small_kinds.get(gname) or (green_small if gname in GREEN_GROUNDS else None)
            if not kinds and gname in GREEN_GROUNDS and DENSER[0]:
                kinds = collections.Counter({i: 1 for i in D.get('grass tufts', ())})
            cand = eligible & (name == gname)
            if gname in SNOWY:
                # Kanto's snow: clusters of grey specks, no grass tufts or flowers on it
                kinds = collections.Counter({i: 1 for i in SNOW_SPECKS})
            elif gname == 'sand' and desert_kinds:
                # the desert: drifts, sand piles and pebbles, so it isn't a bare yellow floor
                kinds = collections.Counter(desert_kinds)
            if not kinds or not cand.any():
                continue
            ks = list(kinds.keys())
            kw = np.array([kinds[k] for k in ks], float)
            kw /= kw.sum()
            ys, xs = np.nonzero(cand)
            for ix, iy in zip(xs, ys):
                if (ix, iy) in placed:
                    continue
                chance = SMALL_IN_PATCH if patch[iy, ix] > patch_cut else 0.01
                if gname in SNOWY:
                    chance *= SNOW_SPECK_SHARE
                elif gname in GREEN_GROUNDS and DENSER[0]:
                    # Kanto's grass has tufts all over, thicker in patches
                    chance = min(1.0, max(chance * SMALL_BOOST, KANTO_TUFTS))
                if rng.random() < chance:
                    placed[(ix, iy)] = int(rng.choice(ks, p=kw))
        # stones and rubble along the cliffs
        ys, xs = np.nonzero(cliff & eligible & ~no_block)
        for ix, iy in zip(xs, ys):
            # in patches along the cliff, not a dotted line all the way round
            if (ix, iy) in placed or patch[iy, ix] < 0 or rng.random() > 2 * ROCK_NEAR_CLIFF:
                continue
            pool = SNOW_SPECKS if name[iy, ix] in SNOWY else small_rocks
            placed[(ix, iy)] = int(rng.choice(pool))

        for (ix, iy), item in placed.items():
            base = new_items.get((ix, iy), items[(ix, iy)])
            new_items[(ix, iy)] = base + [item]

        # 3. borders, as RME's auto-border draws them, wherever two natural grounds meet (and round
        # any ground changed above)
        touched = set()
        for (ix, iy) in new_ground:
            for dx in (-1, 0, 1):
                for dy in (-1, 0, 1):
                    touched.add((ix + dx, iy + dy))
        natural = present & np.isin(name, list(NATURAL_GROUNDS)) & ~near_built
        for iy, ix in zip(*np.nonzero(natural)):
            g = ground[iy, ix]
            for dx, dy in EIGHT:
                n_ = g_after(ix + dx, iy + dy)
                if n_ is not None and n_ is not g:
                    touched.add((ix, iy))
                    break
        for (ix, iy) in touched:
            if not (0 <= ix < W and 0 <= iy < H) or near_built[iy, ix]:
                continue
            ids = new_items.get((ix, iy), items.get((ix, iy)))
            if not ids:
                continue
            center = g_after(ix, iy)
            if center is None:
                continue
            nb = [g_after(ix + dx, iy + dy) for dx, dy in EIGHT]
            first = center.items[0][0] if (ix, iy) in new_ground else ids[0]
            if (ix, iy) in new_ground:
                first = int(rng.choice([i for i, _ in center.items], p=np.array([w for _, w in center.items], float) / sum(w for _, w in center.items)))
            border = B.borders_for(center, nb, optional=center.name not in ROCK_GROUNDS and any(n is not None and n.name in ROCK_GROUNDS for n in nb))
            old_border = [i for i in ids[1:] if i in border_ids]
            if (ix, iy) not in new_ground:
                # only what's missing is added: the generator's extra gravel and edges stay
                missing = [i for i in border if i not in old_border]
                if not missing:
                    continue
                border = old_border + missing
            rest = [i for i in ids[1:] if i not in border_ids]
            if (ix, iy) in new_ground:
                rest = [i for i in rest if i not in grass_small]   # no tufts or flowers on bare rock
            new_items[(ix, iy)] = [first] + border + rest
            if (ix, iy) in new_ground:
                changed_ground.add((ix + x0, iy + y0, z))

        for (ix, iy), ids in new_items.items():
            if ids != items.get((ix, iy)):
                out[(ix + x0, iy + y0, z)] = ids
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=DEV)
    ap.add_argument('--box', type=int, nargs=4)
    ap.add_argument('--region', choices=sorted(REGIONS))
    ap.add_argument('--floors', default='0-7')
    ap.add_argument('--seed', type=int, default=5)
    ap.add_argument('--preview', help='write a before/after picture here instead of the map')
    ap.add_argument('--floor', type=int, default=7, help='the floor the preview looks at (floors above drawn over it)')
    ap.add_argument('--scale', type=float, default=0.5)
    ap.add_argument('--denser', action='store_true',
                    help="Kanto's density in the green country: at least KANTO_TREES trees and KANTO_TUFTS tufts per open tile, "
                         'and a line of trees along the cliffs (CLIFF_LINE)')
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    DENSER[0] = args.denser
    box = tuple(args.box) if args.box else REGIONS[args.region]
    f0, f1 = (int(a) for a in args.floors.split('-'))
    B = autoborder.Brushes()
    otb = pvmap.Otb(ITEMS_OTB)
    D = doodad_ids()
    spawns = spawn_points(SPAWNS)
    data = open(args.map, 'rb').read()
    rng = np.random.default_rng(args.seed)

    # work in chunks; each band of chunks is read from the map in one pass
    CH = 192
    all_changes = {}
    index = pvmap.area_index(data)
    for cy in range(box[1], box[3] + 1, CH):
        band = pvmap.read_areas(data, index, box[0] - 1, cy - 1, box[2] + 1, min(cy + CH, box[3] + 1), range(f0, f1 + 1))
        for cx in range(box[0], box[2] + 1, CH):
            sub = (cx, cy, min(cx + CH - 1, box[2]), min(cy + CH - 1, box[3]))
            if any(a <= sub[0] and sub[2] <= c and b_ <= sub[1] and sub[3] <= d for a, b_, c, d in NEVER):
                continue
            tiles = {k: v for k, v in band.items() if sub[0] - 1 <= k[0] <= sub[2] + 1 and sub[1] - 1 <= k[1] <= sub[3] + 1}
            if not any(k[2] == 7 for k in tiles):
                continue
            changes = restyle(tiles, sub, rng, spawns, B, otb, D)
            for k, v in changes.items():
                if any(a <= k[0] <= c and b_ <= k[1] <= d for a, b_, c, d in NEVER):
                    continue
                all_changes[k] = v
        print('rows %d-%d: %d tiles change so far' % (cy, cy + CH - 1, len(all_changes)), flush=True)
    print('%d tiles change in all' % len(all_changes))

    if args.preview:
        from render import Renderer
        from PIL import Image
        r = Renderer(ITEMS_OTB, os.path.join(ROOT, 'core/client-legacy/data/things/data.dat'),
                     os.path.join(ROOT, 'core/client-legacy/data/things/data.spr'))
        before = pvmap.read_region(None, box[0] - 2, box[1] - 2, box[2] + 10, box[3] + 10, range(0, args.floor + 1), data=data)
        after = dict(before)
        after.update(all_changes)
        a = r.render_scaled(before, box[0], box[1], box[2], box[3], args.floor, True, args.scale)
        b = r.render_scaled(after, box[0], box[1], box[2], box[3], args.floor, True, args.scale)
        o = Image.new('RGB', (a.width * 2 + 12, a.height), 'white')
        o.paste(a.convert('RGB'), (0, 0))
        o.paste(b.convert('RGB'), (a.width + 12, 0))
        o.save(args.preview)
        print('wrote', args.preview)
        return
    if args.dry_run or not all_changes:
        return
    base = johto_edit.read_boxes(data, {'box': (box[0], box[1], box[2], box[3])})['box']
    edit = johto_edit.Edit(base)
    for k, ids in all_changes.items():
        edit.set(k, ids)
    tiles, remove = edit.tiles()
    pvmap.write_map(data, args.map, tiles, remove)
    print('wrote %s' % args.map)


if __name__ == '__main__':
    main()
