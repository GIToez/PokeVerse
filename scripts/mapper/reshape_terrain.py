#!/usr/bin/env python3
"""Rebuilds the generated regions' hills with Kanto's tiles, and freezes the snow's lakes.

    scripts/mapper/reshape_terrain.py --region unova johto hoenn sinnoh [--map mapper/map/dev.otbm]
    scripts/mapper/reshape_terrain.py --box x0 y0 x1 y1 [--preview out.png] [--out other.otbm] [--dry-run]

build_region.py drew the snowy hills' cliffs in "snowy mountain", whose icy edge reads as a strip
of water along every terrace, and left the deserts' hills thin rings of rock on bare sand. Here,
chunk by chunk (CHUNK tiles, worked with OVERLAP of their neighbours so the seams agree), for the
snow country, the inland sand and the green country (GREEN) (nothing built on it, no stairs or ramps within RESERVE tiles):

  * the heights stay exactly as they were (TILES_ONLY: the layout is the one players know); with
    RESHAPE_HEIGHTS=1 the older experiments come back (tiny hills levelled, Kanto-style ledges,
    RESHAPE_NEW_LAYOUT=1 for hills on every second floor);
  * every floor is rebuilt: the hill's rock (Kanto's "mountain", with its cliff face and gravel
    borders) under its top, a line of rock along each cliff (a broader rocky foot only here and
    there: APRON), RME's borders all round; the generator's flat grey rock tops become the ground
    round them;
  * on the snow, frozen lakes in the flat hollows and frozen streams winding between them (ice,
    with the snow's edge over it), clear of the cliffs, anything built and the spawns.

All noise is tied to world coordinates, so the result doesn't depend on the chunking. Spawned
monsters left on nothing go to their column's new top, or the nearest tile one can stand on (caves
below are untouched). restyle_terrain.py lays the trees and stones out again afterwards.
"""
import argparse
import os
import re
import sys

import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import autoborder  # noqa: E402
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
import restyle_terrain as RS
import build_johto as J
import fix_cliff_gravel  # noqa: E402
import walkcheck  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
Z = 7
RESERVE = 3          # tiles round stairs, ramps and anything built that keep their height
SMOOTH = 2           # radius of the tiers' smoothing
KEEP_LAYOUT = os.environ.get('RESHAPE_NEW_LAYOUT') != '1'   # heights as they are (the user liked the layout); only the tiles redone
DESERT_INLAND = 14   # sand this far from water is desert
CHUNK = 160          # tiles per side of a chunk
OVERLAP = 12         # each chunk is worked with this much of its neighbours round it
CTX = 12             # and read with this much more
RAISE = os.environ.get('RESHAPE_RAISE') == '1'   # the generator's hills raised, its bare-rock bands made ridges (raise_heights)
SAME_FLOOR_REACH = 16  # how far a raised column looks for its plateau's ground (compose)
LEDGE_MIN_WALK = 3   # a ledge between two cliffs is at least this wide, or merged into one wall
STEP_BLOCK = 2       # cliffs step every this many tiles or more (blocky_steps)
MTN_LEDGE = 1.5      # tiles per floor where a rock band climbs into a ridge
MTN_MAX = 4          # floors a ridge rises above the ground round it
TILES_ONLY = os.environ.get('RESHAPE_HEIGHTS') != '1'   # (without RAISE) heights untouched: only the tiles are redone
KANTO_SLOPES = not TILES_ONLY and os.environ.get('RESHAPE_FLAT_SLOPES') != '1'   # Kanto's narrow ledges (kanto_slopes)
RELIEF = 1.8         # Kanto's hills stand higher than the generator's
MAX_LEVEL = 5
LEDGE = 1.2          # tiles per floor where a hill climbs
STEP = 2             # floors per cliff
HEIGHT_BLUR = 3.0    # how far the height is smoothed before it is stepped, tiles
LAKE_FROM_CLIFF = 4  # frozen water keeps this far off a cliff
LAKE_SCALE = 9
LAKE_CUT = 1.45
LAKE_SMALLEST = 25
RIVER_SCALE = 14
RIVER_WIDTH = 0.11
RIVER_SMALLEST = 30
HILL_MIN = 90         # tiles: a smaller hill (or pit) is levelled
HILL_CORE = 3.5      # and so is one with no tile this deep inside it
SMALLEST = 40        # tiles: a smaller plateau or pit is levelled
APRON = -99          # the rock band's width at a cliff's foot, tiles (below 0: only here and there,
                     # Kanto's cliffs are a line of rock, not a grey band)
GREEN = ['grass', 'lawn', 'dirt', 'mountain', 'mountain top ground', 'jungle grass', 'dried grass', 'earth']
APRON_WANDER = 0.9
WOBBLE = 1.3         # how far the new edges wander from the smoothed line, tiles
MARGIN = 4           # the box's outer tiles keep their height
NATURAL = RS.NATURAL_GROUNDS | {'ice'}
FILL = {True: 'snowy mountain', False: 'mountain'}   # the rock under a tier: snowy where the tier is snow


def wnoise(x0, y0, H, W, sigma, salt):
    """Smooth noise (std about 1) tied to world coordinates, so the chunks of a region agree where
    they meet: hashed white noise per tile, blurred."""
    pad = int(3 * sigma) + 2
    yy, xx = np.mgrid[y0 - pad:y0 + H + pad, x0 - pad:x0 + W + pad].astype(np.uint64)
    h = (xx * np.uint64(0x9E3779B1) + yy * np.uint64(0x85EBCA77) + np.uint64(salt) * np.uint64(0xC2B2AE3D))
    h ^= h >> np.uint64(15)
    h *= np.uint64(0x2C1B3C6D)
    h ^= h >> np.uint64(12)
    h *= np.uint64(0x297A2D39)
    h ^= h >> np.uint64(15)
    u = (h & np.uint64(0xFFFFFF)).astype(float) / float(0x1000000)
    w = (u - 0.5) * np.sqrt(12.0)
    f = ndimage.gaussian_filter(w, sigma)
    f /= 1.0 / (2.0 * np.sqrt(np.pi) * sigma)
    return f[pad:pad + H, pad:pad + W]


def disk(r):
    y, x = np.ogrid[-r:r + 1, -r:r + 1]
    return x * x + y * y <= r * r + 0.5


_INDEX = {}


def read(data, box):
    x0, y0, x1, y1 = box
    if id(data) not in _INDEX:
        _INDEX.clear()
        _INDEX[id(data)] = pvmap.area_index(data)
    return pvmap.read_areas(data, _INDEX[id(data)], x0, y0, x1, y1, range(0, Z + 1))


def levels(tiles, box, B, fc_ids, deco_ok):
    """(level, top ground brush name, fixed) per column of the box."""
    x0, y0, x1, y1 = box
    W, H = x1 - x0 + 1, y1 - y0 + 1
    level = np.zeros((H, W), int)
    top = np.full((H, W), '', object)
    fixed = np.zeros((H, W), bool)
    for iy in range(H):
        for ix in range(W):
            x, y = ix + x0, iy + y0
            col = [(z, tiles.get((x, y, z))) for z in range(0, Z + 1)]
            col = [(z, ids) for z, ids in col if ids]
            if not col:
                fixed[iy, ix] = True
                continue
            ztop, ids = col[0]
            level[iy, ix] = Z - ztop
            b = B.by_item.get(ids[0])
            top[iy, ix] = b.name if b else '?'
            for z, ids_ in col:
                g = B.by_item.get(ids_[0])
                if g is None or g.name not in NATURAL or any(i in fc_ids for i in ids_) or \
                        any(i not in deco_ok for i in ids_[1:]):
                    fixed[iy, ix] = True
                    break
            if Z - ztop > 0 and not (x, y, Z) in tiles:
                fixed[iy, ix] = True   # a floor over nothing (a bridge, a roof): not a hill
    return level, top, fixed


def reshape(level, fixed, rng, origin=(0, 0)):
    if TILES_ONLY:
        return level.copy()
    H, W = level.shape
    keep = ndimage.binary_dilation(fixed, structure=disk(RESERVE))
    keep[:MARGIN, :] = keep[-MARGIN:, :] = True
    keep[:, :MARGIN] = keep[:, -MARGIN:] = True
    top = int(level.max())
    # fewer, taller cliffs: the ground's height smoothed and put on every STEP-th floor, so a cliff
    # is STEP floors of rock (Kanto's are 2 to 4) instead of a ring of one-floor terraces
    if KEEP_LAYOUT:
        q = level.copy()
    else:
        h = ndimage.gaussian_filter(level.astype(float), HEIGHT_BLUR)
        q = np.clip(np.round(h / STEP) * STEP, 0, top).astype(int)
    # no lone pillars or pits: a step smaller than SMALLEST tiles goes with what is round it
    for _ in range(2):
        for j in range(1, top + 1):
            for m, fill in ((q >= j, j - 1), (q < j, j)):
                lab, n = ndimage.label(m)
                if n:
                    size = ndimage.sum(m, lab, index=np.arange(1, n + 1))
                    small = np.isin(lab, np.nonzero(size < SMALLEST)[0] + 1)
                    q = np.where(small, fill if fill < j else np.maximum(q, j), q)
    q = np.where(keep, level, q)
    tiers = {j: q >= j for j in range(1, top + 1)}
    new = {}
    for j in range(1, top + 1):
        m = tiers[j]
        s = ndimage.binary_closing(m, structure=disk(SMOOTH))
        s = ndimage.binary_opening(s, structure=disk(SMOOTH))
        sd = ndimage.distance_transform_edt(s) - ndimage.distance_transform_edt(~s)
        noise = wnoise(origin[0], origin[1], H, W, 4, 10 + j) * WOBBLE
        s = sd + noise > 0
        # never more than a floor's change: a tier stays within a tile or two of where it was
        s = np.where(keep, level >= j, s)
        new[j] = s
    for j in range(2, top + 1):
        new[j] &= new[j - 1]
    out = np.zeros_like(level)
    for j in range(1, top + 1):
        out += new[j]
    out = np.where(keep, level, out)
    out = np.clip(out, level - STEP - 1, level + STEP + 1)
    # every hill solid and big enough to read as one: a raised part too small or too thin (no
    # tile HILL_CORE deep inside it) is levelled to what is round it, a pit too small is filled,
    # until nothing changes; so no ring of cliff round a few raised tiles
    for _ in range(6):
        before = out.copy()
        for j in range(int(out.max()), 0, -1):
            for up in (True, False):
                m = (out >= j) if up else (out < j)
                lab, n = ndimage.label(m)
                if not n:
                    continue
                idx = np.arange(1, n + 1)
                size = ndimage.sum(m, lab, index=idx)
                core = ndimage.maximum(ndimage.distance_transform_edt(m), lab, index=idx)
                bad = (size < HILL_MIN) | (core < HILL_CORE)
                touch_keep = ndimage.maximum(keep, lab, index=idx) > 0
                bad &= ~touch_keep
                sel = np.isin(lab, idx[bad])
                out = np.where(sel, j - 1 if up else np.maximum(out, j), out)
        if (out == before).all():
            break
    if KANTO_SLOPES:
        out = kanto_slopes(out, keep, level, origin)
    return out


def raise_heights(level, rock, fixed, origin):
    """The heights the generator meant: its hills stand RELIEF times higher (at most MAX_LEVEL
    floors), and its flat bands of bare rock, which were never raised at all, are raised too.
    A band round a hilltop is the hill's side (it takes the hilltop's height); only a band with
    nothing higher round it becomes a ridge. Both climb in Kanto's narrow ledges (kanto_slopes), so a high cliff reads as one tall wall."""
    H, W = level.shape
    keep = ndimage.binary_dilation(fixed, structure=disk(RESERVE))
    keep[:MARGIN, :] = keep[-MARGIN:, :] = True
    keep[:, :MARGIN] = keep[:, -MARGIN:] = True
    rock = rock & ~keep
    lab, n = ndimage.label(rock)
    if n:   # (a lone rock tile or two is no mountain)
        size = ndimage.sum(rock, lab, index=np.arange(1, n + 1))
        rock = np.isin(lab, np.nonzero(size >= 6)[0] + 1)
    base = np.clip(np.round(level * RELIEF), 0, MAX_LEVEL).astype(int)
    # the rock band is the hill's side: it takes the height of the highest ground it touches (the
    # hilltop it rings), so the hill reaches out over it and its cliff stands where the bare rock
    # lay, then climbs in ledges from the foot (below)
    fill = np.where(rock, -1, base)
    for _ in range(64):
        grown = ndimage.grey_dilation(fill, size=(3, 3))
        new = np.where(rock & (fill < 0), grown, fill)
        if (new == fill).all():
            break
        fill = new
    # a band with nothing higher round it (bare rock on flat ground) becomes a ridge of its own
    inside = ndimage.distance_transform_edt(rock)
    ridge = np.clip(np.ceil(inside / MTN_LEDGE), 0, MTN_MAX).astype(int)
    flat = rock & (fill <= ndimage.grey_dilation(np.where(rock, 0, base), size=(3, 3)))
    target = np.where(rock, np.maximum(fill, 0), base)
    target = np.where(flat, np.minimum(np.maximum(fill, 0) + ridge, MAX_LEVEL), target)
    target = np.where(keep, level, target)
    tier = target >= 1
    result = tier.astype(int)
    width = LEDGE + np.clip(wnoise(origin[0], origin[1], H, W, 3, 21) * 0.8 + 0.5, 0, 1.6)
    for L in range(2, int(target.max()) + 1):
        tier = (target >= L) & (ndimage.distance_transform_edt(tier) > width)
        result += tier
    result = blocky_steps(result, keep, origin)
    result = walkable_ledges(result, keep)
    return np.where(keep, level, result).astype(int)


def walkable_ledges(height, keep):
    """Room to walk: every ledge is at least LEDGE_MIN_WALK tiles wide. Where a cliff stands closer
    than that to the cliff below it, it is pushed back (the ground there stays at the ledge's
    floor), so each cliff stays one floor tall and there is always a path along its foot."""
    h = height.copy()
    for L in range(2, int(h.max()) + 1):
        lower = h < L - 1                     # the ground below the ledge's own cliff
        if not lower.any():
            continue
        near = ndimage.distance_transform_edt(~lower) <= LEDGE_MIN_WALK
        push = near & (h >= L) & ~keep
        h = np.where(push, L - 1, h)
    return h


def blocky_steps(height, keep, origin):
    """Kanto's cliffs step every 2 tiles or more: a cliff's boulders are 2 tiles wide, and on a
    staircase of 1-tile steps each one is drawn over (cut in half) by the next step up. Every
    floor's outline is squared off onto a grid of STEP_BLOCK-tile cells, the grid fixed to world
    coordinates so neighbouring chunks agree (a cell is raised when half of it or more is)."""
    H, W = height.shape
    k = STEP_BLOCK
    ox, oy = (-origin[0]) % k, (-origin[1]) % k
    out = np.zeros_like(height)
    prev = None
    for L in range(1, int(height.max()) + 1):
        m = np.pad(height >= L, ((oy, k), (ox, k)), mode='edge').astype(float)
        hh, ww = (m.shape[0] // k) * k, (m.shape[1] // k) * k
        cells = m[:hh, :ww].reshape(hh // k, k, ww // k, k).mean(axis=(1, 3)) >= 0.5
        big = np.repeat(np.repeat(cells, k, axis=0), k, axis=1)[oy:oy + H, ox:ox + W]
        if prev is not None:
            big &= prev
        prev = big
        out += big
    return np.where(keep, height, out)


def kanto_slopes(out, keep, level, origin):
    """Kanto's mountains: higher (RELIEF times the generator's heights) and climbing in narrow
    ledges, one floor every LEDGE to LEDGE+1 tiles inward from the foot, so a drop of several floors
    reads on screen as one tall rock wall with grass ledges on it (on screen each floor is drawn a
    tile up and left of the one below), not as rings of one-floor terraces far apart."""
    H, W = out.shape
    target = np.where(keep, out, np.clip(np.round(out * RELIEF), 0, MAX_LEVEL)).astype(int)
    width = LEDGE + np.clip(wnoise(origin[0], origin[1], H, W, 3, 21) * 0.8 + 0.5, 0, 1.6)
    tier = target >= 1
    result = tier.astype(int)
    for L in range(2, int(target.max()) + 1):
        inside = ndimage.distance_transform_edt(tier)
        tier = (target >= L) & (inside > width)
        result += tier
    return np.where(keep, level, result)


def frozen_water(nl, snowy, open_, fixed, spawn_cols, rng, origin=(0, 0)):
    """Frozen lakes in the snow's flat hollows and frozen streams winding between them: ice with
    the snow's edge over it, on one level each (they never run over a cliff), clear of the cliffs'
    feet, anything built and the spawns."""
    H, W = nl.shape
    ok = snowy & open_ & ~ndimage.binary_dilation(fixed, structure=disk(3)) & ~ndimage.binary_dilation(spawn_cols, structure=disk(1))
    flat = np.zeros((H, W), float)
    for j in range(int(nl.max()) + 1):
        lvl = nl == j
        flat = np.where(lvl, ndimage.distance_transform_edt(lvl), flat)
    ok &= flat >= LAKE_FROM_CLIFF

    salt = iter(range(30, 40))

    def field(sigma):
        return wnoise(origin[0], origin[1], H, W, sigma, next(salt))
    lake = (field(LAKE_SCALE) + 0.35 * field(LAKE_SCALE / 3) > LAKE_CUT) & ok
    lake = ndimage.binary_opening(lake, structure=disk(2))
    lab, n = ndimage.label(lake)
    if n:
        size = ndimage.sum(lake, lab, index=np.arange(1, n + 1))
        lake = np.isin(lab, np.nonzero(size >= LAKE_SMALLEST)[0] + 1)
    # streams: the thin valleys of a winding noise, where it runs through flat snow
    river = field(RIVER_SCALE) + 0.3 * field(RIVER_SCALE / 4)
    stream = (np.abs(river) < RIVER_WIDTH) & ok & (flat >= LAKE_FROM_CLIFF - 1)
    stream = ndimage.binary_opening(stream, structure=np.ones((2, 2)))
    lab, n = ndimage.label(stream)
    if n:
        size = ndimage.sum(stream, lab, index=np.arange(1, n + 1))
        stream = np.isin(lab, np.nonzero(size >= RIVER_SMALLEST)[0] + 1)
    water = ndimage.binary_closing(lake | stream, structure=disk(1)) & ok
    return water


def compose(top, B, level=None, new_level=None):
    """Each column's top-ground brush (its own top, or the nearest open top's where the top was
    rock) and whether it is snow country. A column that moved floors (or was rock) takes the
    ground of the nearest unchanged open top on its new floor, the plateau it joined, so raised
    ground keeps the snow (or grass) of its own hill, not the next country's."""
    open_top = np.isin(top, [n for n in NATURAL if n not in ('mountain', 'snowy mountain')])
    idx = ndimage.distance_transform_edt(~open_top, return_distances=False, return_indices=True)
    ground_name = top[idx[0], idx[1]]
    if new_level is not None:
        moved = (new_level != level) | ~open_top
        for L in np.unique(new_level[moved]):
            src = open_top & ~moved & (new_level == L)
            if not src.any():
                continue
            d, (iy, ix) = ndimage.distance_transform_edt(~src, return_indices=True)
            take = moved & (new_level == L) & (d <= SAME_FLOOR_REACH)
            ground_name = np.where(take, top[iy, ix], ground_name)
    snowy = np.isin(ground_name, ['snow', 'ice', 'frozen mud'])

    def ground_brush(ix, iy):
        n = ground_name[iy, ix]
        return B[n] if n in B.by_name else B['grass']

    return ground_brush, snowy


def process(tiles, box, ctx, rng):
    """Rebuilds the box's hills from `tiles` (which cover the box and a margin round it).
    Returns (after, remove, new_level, level, fixed)."""
    B, fc, deco_ok, spawns = ctx['B'], ctx['fc'], ctx['deco_ok'], ctx['spawns']
    x0, y0, x1, y1 = box
    level, top, fixed = levels(tiles, box, B, fc, deco_ok)
    # only the snow country and the deserts: grass hills (already Kanto's style) keep their shape
    # and tiles; a desert is sand well inland (beaches stay as they are)
    snowland = np.isin(top, ['snow', 'snowy mountain', 'ice', 'frozen mud'])
    water = np.isin(top, ['sea', 'walkable sea', 'clear water', 'swamp', 'dark swamp']) | (top == '')
    snowland |= (top == 'sand') & (ndimage.distance_transform_edt(~water) >= DESERT_INLAND)
    # and the green country too: its hills were drawn the same way (flat grey rock round them)
    snowland |= np.isin(top, GREEN)
    if not snowland.any():
        return None
    hold = fixed | ndimage.binary_dilation(~snowland, structure=disk(3))
    if RAISE:
        new_level = raise_heights(level, np.isin(top, ['mountain', 'snowy mountain']), hold, (x0, y0))
    else:
        new_level = reshape(level, hold, rng, (x0, y0))
    ground_brush, snowy_col = compose(top, B, level, new_level)
    spawn_cols = np.zeros(level.shape, bool)
    for sx, sy, _sz in spawns:
        if x0 <= sx <= x1 and y0 <= sy <= y1:
            spawn_cols[sy - y0, sx - x0] = True

    # every floor of the snow country's columns: a hill's rock straight under its top, mountain
    # rock (Kanto's cliff face) and no "snowy mountain", whose icy edge read as a strip of water
    H, W = level.shape
    nl = new_level
    work = ~fixed & ndimage.binary_dilation(snowland, structure=disk(2)) & ~hold | (~fixed & (nl != level))
    work &= ~fixed
    face = {j: (nl > j) for j in range(0, Z + 1)}
    # Kanto's cliffs are thick: a band of rock at the foot of every rise, its width wandering
    apron_w = APRON + wnoise(x0, y0, H, W, 5, 1) * APRON_WANDER + wnoise(x0, y0, H, W, 1.5, 2) * 0.8
    apron = np.zeros((H, W), bool)
    for j in range(int(nl.max())):
        rise_d = ndimage.distance_transform_edt(~(nl > j))
        apron |= (nl == j) & (rise_d <= apron_w)
    apron &= work & ~ndimage.binary_dilation(fixed, structure=disk(2)) & ~spawn_cols
    ice = frozen_water(nl, snowy_col, work & ~apron, fixed, spawn_cols, rng, (x0, y0))

    def brush_at(ix, iy, j):
        if not (0 <= ix < W and 0 <= iy < H) or not work[iy, ix]:
            k = (ix + x0, iy + y0, Z - j)
            return B.by_item.get(tiles[k][0]) if tiles.get(k) else None
        if face[j][iy, ix]:
            return B['mountain']
        if nl[iy, ix] == j:
            if apron[iy, ix]:
                return B['mountain']
            if ice[iy, ix]:
                return B['ice']
            return ground_brush(ix, iy)
        return None

    after = {}
    remove = set()
    for iy, ix in zip(*np.nonzero(work)):
        x, y = ix + x0, iy + y0
        for j in range(0, Z + 1):
            k = (x, y, Z - j)
            b = brush_at(ix, iy, j)
            if b is None:
                if k in tiles:
                    remove.add(k)
                continue
            nb = [brush_at(ix + dx, iy + dy, j) for dx, dy in autoborder.NEIGHBOURS]
            old = tiles.get(k)
            if old and B.by_item.get(old[0]) is b:
                ground = old[0]
                keep_items = [i for i in old[1:] if i not in B.border_item_ids]
            else:
                ground = b.items[0][0] if len(b.items) == 1 else int(rng.choice([i for i, _ in b.items],
                    p=np.array([w for _, w in b.items], float) / sum(w for _, w in b.items)))
                keep_items = []
            if nl[iy, ix] == j and level[iy, ix] != j and b.name != 'mountain':
                # a top that moved floors takes its trees and stones along from the old top
                was = tiles.get((x, y, Z - int(level[iy, ix])))
                if was and B.by_item.get(was[0]) is not None and B.by_item[was[0]].name not in ('mountain', 'snowy mountain'):
                    keep_items = [i for i in was[1:] if i not in B.border_item_ids and i in deco_ok]
            if b.name != 'mountain':
                # a top's open side gets the thin rock rim, the boulders (gravel) only towards real
                # rock on this floor, as build_region.py and Kanto have it (fix_cliff_gravel.py)
                ids = [ground] + fix_cliff_gravel.cliff_borders(B, b, nb, Z - j) + keep_items
            else:
                ids = [ground] + B.borders_for(b, nb) + keep_items
            if old != ids:
                after[k] = ids
    return after, remove, new_level, level, work


def move_spawns(spawn_text, changed_cols, new_top, standable):
    """Monsters standing in rebuilt columns: onto the column's new top, or the nearest tile one can
    stand on within 4. Returns ({old: new}, [lost])."""
    moved, lost = {}, []
    for m in re.finditer(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"[^>]*>(.*?)</spawn>', spawn_text, re.S):
        cx, cy = int(m.group(1)), int(m.group(2))
        for mm in re.finditer(r'<monster name="([^"]+)" x="(-?\d+)" y="(-?\d+)" z="(\d+)"', m.group(4)):
            x, y, z = cx + int(mm.group(2)), cy + int(mm.group(3)), int(mm.group(4))
            if (x, y) not in changed_cols or z > Z:
                continue   # (caves under the hills are not touched)
            if standable((x, y, z)):
                continue
            best = None
            for r in range(0, 5):
                for dx in range(-r, r + 1):
                    for dy in range(-r, r + 1):
                        q = (x + dx, y + dy)
                        if q in new_top and standable((q[0], q[1], new_top[q])):
                            d = abs(dx) + abs(dy)
                            if best is None or d < best[0]:
                                best = (d, (q[0], q[1], new_top[q]))
                if best:
                    break
            if best:
                moved[(x, y, z)] = best[1]
            else:
                lost.append((mm.group(1), (x, y, z)))
    return moved, lost


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=RS.DEV)
    ap.add_argument('--box', type=int, nargs=4)
    ap.add_argument('--region', choices=sorted(RS.REGIONS), nargs='*')
    ap.add_argument('--seed', type=int, default=3)
    ap.add_argument('--preview')
    ap.add_argument('--scale', type=float, default=0.4)
    ap.add_argument('--out', help='write the map here (default: --map itself)')
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    B = autoborder.Brushes()
    otb = pvmap.Otb(RS.ITEMS_OTB)
    D = RS.doodad_ids()
    deco_ok = set(B.border_item_ids)
    for ids in D.values():
        deco_ok.update(ids)
    deco_ok |= RS.EXTRA_TREES | RS.EXTRA_SMALL | set(RS.SNOW_SPECKS)
    deco_ok |= {i for i, _ in J.SNOW_DRIFTS}   # the generator's snow drifts (13316 isn't a doodad)
    ctx = {'B': B, 'fc': set(walkcheck.floor_changes()), 'deco_ok': deco_ok,
           'spawns': RS.spawn_points(RS.SPAWNS)}
    rng = np.random.default_rng(args.seed)
    data = open(args.map, 'rb').read()
    boxes = [tuple(args.box)] if args.box else [RS.REGIONS[r] for r in args.region]
    all_after, all_remove, done = {}, set(), set()
    before_tiles = {}
    new_top = {}
    for rbox in boxes:
        for cy in range(rbox[1], rbox[3] + 1, CHUNK):
            cy1 = min(cy + CHUNK - 1, rbox[3])
            band = read(data, (rbox[0] - CTX, cy - CTX, rbox[2] + CTX, cy1 + CTX))
            n0 = len(all_after)
            for cx in range(rbox[0], rbox[2] + 1, CHUNK):
                cx1 = min(cx + CHUNK - 1, rbox[2])
                core = (cx, cy, cx1, cy1)
                if core in done or any(a <= cx1 and cx <= c and b <= cy1 and cy <= d for a, b, c, d in RS.NEVER):
                    continue
                done.add(core)
                pbox = (cx - OVERLAP, cy - OVERLAP, cx1 + OVERLAP, cy1 + OVERLAP)
                sub = {k: v for k, v in band.items() if pbox[0] - CTX <= k[0] <= pbox[2] + CTX
                       and pbox[1] - CTX <= k[1] <= pbox[3] + CTX}
                if not any(k[2] == Z for k in sub):
                    continue
                got = process(sub, pbox, ctx, rng)
                if got is None:
                    continue
                after, remove, nl, lv, work = got
                inside = lambda k: cx <= k[0] <= cx1 and cy <= k[1] <= cy1
                for k, v in after.items():
                    if inside(k):
                        all_after[k] = v
                        before_tiles[k] = sub.get(k)
                for k in remove:
                    if inside(k):
                        all_remove.add(k)
                        before_tiles[k] = sub.get(k)
                for iy, ix in zip(*np.nonzero(work)):
                    x, y = ix + pbox[0], iy + pbox[1]
                    if cx <= x <= cx1 and cy <= y <= cy1:
                        new_top[(x, y)] = Z - int(nl[iy, ix])
            print('rows %d-%d: %d tiles change (%d so far)' % (cy, cy1, len(all_after) - n0, len(all_after)),
                  flush=True)
    print('%d tiles change, %d removed' % (len(all_after), len(all_remove)))

    # spawns: check against the map as it will be
    def get(k):
        if k in all_after:
            return all_after[k]
        if k in all_remove:
            return None
        return ctx_tile(k)
    cache = {}

    def ctx_tile(k):
        return before_tiles.get(k) if k in before_tiles else cache.get(k)

    class View(dict):
        def get(self, k, default=None):
            v = get(k)
            return default if v is None else v

        def __contains__(self, k):
            return get(k) is not None
    spawn_text = open(RS.SPAWNS, encoding='utf-8').read()
    # (a column's tiles outside the changes: read them for the spawns' columns only)
    want = set()
    for m in re.finditer(r'<spawn centerx="(\d+)" centery="(\d+)"[^>]*>(.*?)</spawn>', spawn_text, re.S):
        cx, cy = int(m.group(1)), int(m.group(2))
        for mm in re.finditer(r'<monster name="[^"]+" x="(-?\d+)" y="(-?\d+)" z="(\d+)"', m.group(3)):
            x, y = cx + int(mm.group(1)), cy + int(mm.group(2))
            if (x, y) in new_top:
                want.add((x, y))
    walker = walkcheck.Walker(View(), otb)
    if want:
        xs = [p[0] for p in want]
        ys = [p[1] for p in want]
        for k, v in read(data, (min(xs) - 5, min(ys) - 5, max(xs) + 5, max(ys) + 5)).items():
            if (k[0], k[1]) in new_top or any((k[0] + dx, k[1] + dy) in want for dx in range(-4, 5) for dy in range(-4, 5)):
                cache[k] = v
    moved, lost = move_spawns(spawn_text, want, new_top, walker.standable)
    print('spawns moved: %d, without a tile: %d %s' % (len(moved), len(lost), lost[:8]))

    if args.preview and args.box:
        from render import Renderer
        from PIL import Image
        x0, y0, x1, y1 = args.box
        r = Renderer(RS.ITEMS_OTB, os.path.join(ROOT, 'core/client-legacy/data/things/data.dat'),
                     os.path.join(ROOT, 'core/client-legacy/data/things/data.spr'))
        tiles = read(data, (x0 - 2, y0 - 2, x1 + 10, y1 + 10))
        aft = {k: v for k, v in tiles.items() if k not in all_remove}
        aft.update(all_after)
        a = r.render_scaled(tiles, x0, y0, x1, y1, Z, True, args.scale)
        b = r.render_scaled(aft, x0, y0, x1, y1, Z, True, args.scale)
        o = Image.new('RGB', (a.width * 2 + 12, a.height), 'white')
        o.paste(a.convert('RGB'), (0, 0))
        o.paste(b.convert('RGB'), (a.width + 12, 0))
        o.save(args.preview)
        print('wrote', args.preview)
    if args.dry_run:
        return
    # through johto_edit.Edit, so each tile keeps its flags (no-fly and the like) and stored items
    base = pvmap.read_areas_raw(data, _INDEX[id(data)], set(all_after) | all_remove)
    edit = johto_edit.Edit(base)
    for k, ids in all_after.items():
        edit.set(k, ids)
    for k in all_remove:
        edit.set(k, [])
    new_tiles, remove = edit.tiles()
    pvmap.write_map(data, args.out or args.map, new_tiles, remove)
    print('wrote %s' % (args.out or args.map))
    if moved and not args.out:
        def fix(m):
            cx, cy = int(m.group(1)), int(m.group(2))

            def mon(mm):
                x, y, z = cx + int(mm.group(2)), cy + int(mm.group(3)), int(mm.group(4))
                nx, ny, nz = moved.get((x, y, z), (x, y, z))
                return '<monster name="%s" x="%d" y="%d" z="%d"' % (mm.group(1), nx - cx, ny - cy, nz)
            return re.sub(r'<monster name="([^"]+)" x="(-?\d+)" y="(-?\d+)" z="(\d+)"', mon, m.group(0))
        text = re.sub(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"[^>]*>(.*?)</spawn>', fix, spawn_text,
                      flags=re.S)
        for path in (RS.SPAWNS, os.path.join(ROOT, 'core', 'server', 'data', 'world', 'map-spawn.xml')):
            open(path, 'w', encoding='utf-8').write(text)
        print('moved %d spawned monsters' % len(moved))


if __name__ == '__main__':
    main()
