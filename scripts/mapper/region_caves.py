"""The caves of a region built by build_region.py, made like Kanto's (Mt. Moon, Rock Tunnel): one
floor down (floor 8), brown cave dirt carved out of solid earth behind dirt walls, a way of uneven
width with side passages, dead ends, loops and chambers off it, earth pillars standing in the big
rooms, gravel patches, rock clusters and stones (build_cave below).

Two kinds:
- passes: where a route runs into a mountain range and out the far side (the roads stop at the
  rock), a cave takes it underneath, a mouth at each end (Oreburgh Gate, Mt. Coronet, Twist
  Mountain, ...);
- the region's cave landmarks (CAVES in build_region's REGIONS): one mouth in the nearest rock
  face (or a rock mound raised for it), the cave running in under the rock.

A mouth is Kanto's stairs down (a hole in cave dirt, ringed by dirt edges) at the end of a short
ravine of the same cave dirt cut into the mountain, with Kanto's stairs up below it. Stairs only face north or south (players walk out that way), so a route
reaching the rock from the east or west turns north up its ravine to them.

No wild Pokémon yet (phase 2).
"""
import numpy as np
from scipy import ndimage

import autoborder
import build_johto as J
import pvmap

PASS_SMALLEST = 14        # tiles of rock a route crosses before it gets a cave under it
MOUTH_IN = 5              # a mouth's stairs sit this far into the rock
HALL_HALF = 2             # a ravine's half width (5 wide)
ROOM_EVERY = 38           # a room along a pass about this often (tiles)
LANDMARK_REACH = 90       # a landmark cave's mouth is in the rock face this close to it, or a mound is raised
CAVE_REACH = 45           # a landmark cave runs this far in under the rock


def _samples(pts):
    """The polyline's points a tile apart."""
    out = []
    for (ax, ay), (bx, by) in zip(pts, pts[1:]):
        n = max(int(np.hypot(bx - ax, by - ay)), 1)
        for k in range(n):
            out.append((int(round(ax + (bx - ax) * k / n)), int(round(ay + (by - ay) * k / n))))
    out.append((int(round(pts[-1][0])), int(round(pts[-1][1]))))
    dedup = [out[0]]
    for p in out[1:]:
        if p != dedup[-1]:
            dedup.append(p)
    return dedup


def _mouth(f, edge, inward):
    """A mouth reached from `edge` (the last open tile) going `inward` (dx, dy) into the rock: the
    stairs, which way they face, and the ravine's tiles (stairs included)."""
    ex, ey = edge
    dx, dy = inward
    cells = set()
    if abs(dy) >= abs(dx):
        s = -1 if dy < 0 else 1
        facing = 'south' if s < 0 else 'north'
        stairs = (ex, ey + s * MOUTH_IN)
        for k in range(-2, MOUTH_IN):
            for w in range(-HALL_HALF, HALL_HALF + 1):
                cells.add((ex + w, ey + s * k))
    else:
        s = 1 if dx > 0 else -1
        cx = ex + s * MOUTH_IN
        for k in range(-2, MOUTH_IN + HALL_HALF + 1):
            for w in range(-HALL_HALF, HALL_HALF + 1):
                cells.add((ex + s * k, ey + w))
        facing = 'south'
        stairs = (cx, ey - HALL_HALF - MOUTH_IN + 2)
        for y in range(stairs[1] + 1, ey + 1):
            for w in range(-HALL_HALF, HALL_HALF + 1):
                cells.add((cx + w, y))
    cells |= {(stairs[0] + dx, stairs[1] + dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1)}  # the hole's dirt ring
    return stairs, facing, cells


def _rooms(path, rng):
    rooms = []
    walked = 0
    for (ax, ay), (bx, by) in zip(path, path[1:]):
        walked += np.hypot(bx - ax, by - ay)
        if walked >= ROOM_EVERY:
            rooms.append((bx, by, int(rng.integers(6, 10))))
            walked = 0
    return rooms


def plan(f, mount, land, water, keep_off, route_pts, route_names, pass_names, landmarks, cave_names, rng):
    """Plans the caves. Returns (caves for build_johto.build_cave, the ravines' tiles to cut out of
    the rock, the holes {(x, y): facing}). Edits nothing."""
    inside = lambda x, y: 0 <= x - f.x0 < f.w and 0 <= y - f.y0 < f.h
    rock = lambda x, y: inside(x, y) and mount[y - f.y0, x - f.x0]
    caves, cut, holes = [], set(), {}
    taken = set()

    def add(name, mouths, path, cells):
        xs = [p[0] for p in path]
        ys = [p[1] for p in path]
        box = (min(xs) - 34, min(ys) - 34, max(xs) + 34, max(ys) + 34)
        # where its way runs (its side passages keep clear of a cave built before it)
        area = {((x + dx) // 8, (y + dy) // 8) for x, y in _samples(path)
                for dx in range(-8, 9, 4) for dy in range(-8, 9, 4)}
        if area & taken:
            print('  cave %s skipped: it would run into another' % name)
            return
        taken.update(area)
        rooms = _rooms(path, rng) + [(path[-1][0], path[-1][1], 8)]
        caves.append({'name': name, 'box': box, 'mouths': [(x, y, fc) for (x, y), fc in mouths],
                      'path': path, 'rooms': rooms})
        cut.update(cells)
        for (x, y), fc in mouths:
            holes[(x, y)] = fc

    # passes under the ranges the routes cross
    for k, pts in enumerate(route_pts):
        line = _samples(pts)
        runs, start = [], None
        for i, (x, y) in enumerate(line):
            if rock(x, y) and start is None:
                start = i
            elif not rock(x, y) and start is not None:
                runs.append((start, i - 1))
                start = None
        for i0, i1 in runs:
            if i1 - i0 + 1 < PASS_SMALLEST or i0 < 2 or i1 > len(line) - 3:
                continue
            a_edge, b_edge = line[i0 - 1], line[i1 + 1]
            a_in = (line[min(i0 + 4, i1)][0] - a_edge[0], line[min(i0 + 4, i1)][1] - a_edge[1])
            b_in = (line[max(i1 - 4, i0)][0] - b_edge[0], line[max(i1 - 4, i0)][1] - b_edge[1])
            if not all(inside(*p) and land[p[1] - f.y0, p[0] - f.x0] and not water[p[1] - f.y0, p[0] - f.x0]
                       for p in (a_edge, b_edge)):
                continue
            sa, fa, ca = _mouth(f, a_edge, a_in)
            sb, fb, cb = _mouth(f, b_edge, b_in)
            if not all(rock(*s) for s in (sa, sb)):
                continue
            name = pass_names.get(frozenset(route_names[k])) or ('Pass between %s' % ' and '.join(route_names[k]) \
                                                                  if len(route_names[k]) == 2 else 'Mountain pass')
            # into the cave from each mouth the way its stairs open (a mouth facing south opens
            # north), never along behind its stairs, where the earth stands
            def opening(st, fc):
                return (st[0], st[1] + (-6 if fc == 'south' else 6))

            def behind(st, fc, p):
                return abs(p[0] - st[0]) <= 8 and ((p[1] > st[1] - 2) if fc == 'south' else (p[1] < st[1] + 2))
            mids = [p for p in line[i0 + 6:i1 - 5:6] if not behind(sa, fa, p) and not behind(sb, fb, p)]
            path = [sa, opening(sa, fa)] + mids + [opening(sb, fb), sb]
            add(name, [(sa, fa), (sb, fb)], path, ca | cb)
            print('  pass %s: %d tiles of rock, mouths at %s and %s' % (name, i1 - i0 + 1, sa, sb))

    # the landmark caves
    have = {c['name'] for c in caves}
    dist_in = J.distance(mount)
    # south-facing rock faces: open ground with solid rock just north of it, three tiles across
    above = np.ones_like(mount)
    for k in range(1, MOUTH_IN + 3):
        sh = np.zeros_like(mount)
        sh[k:, :] = mount[:-k, :]
        above &= sh
    wide = above.copy()
    wide[:, 3:] &= above[:, :-3]
    wide[:, :-3] &= above[:, 3:]
    faces = wide & land & ~water & ~mount & ~keep_off
    for name in cave_names:
        if name in have or name not in landmarks:
            continue
        lx, ly = landmarks[name]
        best = None
        if faces.any():
            d = np.where(faces, np.hypot(f.X - lx, f.Y - ly), np.inf)
            iy, ix = np.unravel_index(np.argmin(d), d.shape)
            if d[iy, ix] < LANDMARK_REACH:
                best = (ix + f.x0, iy + f.y0)
        mound = None
        if best is None:
            # no rock face near: a rocky mound raised over the cave, its mouth on the south side
            mound = (lx, ly - 8, 11)
            best = (lx, ly + 3)
        sa, fa, ca = _mouth(f, best, (0, -1))
        # in under the rock: toward its deepest part near the mouth
        y0, y1 = max(sa[1] - CAVE_REACH, f.y0), sa[1]
        x0, x1 = max(sa[0] - CAVE_REACH // 2, f.x0), min(sa[0] + CAVE_REACH // 2, f.x1)
        win = dist_in[y0 - f.y0:y1 - f.y0 + 1, x0 - f.x0:x1 - f.x0 + 1]
        if mound is None and win.size and win.max() > 6:
            iy, ix = np.unravel_index(np.argmax(win), win.shape)
            deep = (x0 + ix, y0 + iy)
        else:
            deep = (sa[0] + int(rng.integers(-8, 9)), sa[1] - 22)
        mid = ((sa[0] + deep[0]) // 2 + int(rng.integers(-6, 7)), (sa[1] + deep[1]) // 2)
        path = [sa, (sa[0], sa[1] - 6), mid, deep]
        before = len(caves)
        add(name, [(sa, fa)], path, ca)
        if len(caves) > before:
            caves[-1]['mound'] = mound
            print('  %s: mouth at %s%s' % (name, sa, ', under a mound raised for it' if mound else ''))
    return caves, cut, holes


def nearest(named, p, reach=120):
    best, bd = None, reach
    for name, (x, y) in named.items():
        d = np.hypot(x - p[0], y - p[1])
        if d < bd:
            best, bd = name, d
    return best


# ---------------------------------------------------------------------------------------------
# Kanto's caves

HOLE = 8560               # Kanto's stairs down: a hole in the cave dirt...
HOLE_RING = {(-1, -1): 8465, (0, -1): 8462, (1, -1): 8464, (-1, 0): 8463, (1, 0): 8461,
             (-1, 1): 8467, (0, 1): 8460, (1, 1): 8466}   # ...ringed by its dirt edges (as at Kanto's)
STAIRS_UP = {'south': 8376, 'north': 8378}                 # Kanto's earthen stairs up, under the hole
# Kanto's gravel (a carpet): the item on a patch's tile by which of its neighbours are off the patch
GRAVEL = 6476
GRAVEL_EDGE = {'s': 6478, 'n': 6477, 'w': 6479, 'e': 6480,
               'nw': 6481, 'ne': 6482, 'sw': 6484, 'se': 6483}
GRAVEL_INNER = {(-1, -1): 6485, (1, -1): 6486, (-1, 1): 6487, (1, 1): 6488}
MUD_ROCKS = [5747, 5750, 5751, 5752, 5753, 5754]           # rock clusters (they block)
MUD_ROCKS_STONE = [5866, 5867, 5868]
BIG_STONE = (1300, 1301, 1302, 1303)                       # two by two
PEBBLES = [3611, 3621, 3649, 1293, 1295]                   # small stones you can walk over
BOULDERS = [3607, 3615, 3666]                              # a stone that blocks
WAY_HALF = 3.2            # the way through: at least this far each side of its line (3 tiles walkable)
BRANCH_HALF = 2.7         # side passages
BRANCH_EVERY = 14         # a side passage off the way about this often (tiles)
SPACING = 9               # rock at least this thick between two passages (tiles, from a passage's line)
WALL = 7                  # earth this thick (a 7 wide filter: 3 tiles) round the floor


def _branch(f, start, heading, length, rng, away):
    """A side passage: a wandering line from `start`, kept inside the box. It heads out of the
    floor already dug (`away`: each tile's distance to it) and never turns back toward it until
    SPACING clear, then keeps that far off, so rock stands between passages."""
    pts = [start]
    x, y = start
    a = heading
    best = 0.0
    for _ in range(max(2, int(length / 3))):
        for _try in range(6):
            b = a + rng.normal(0, 0.35 + 0.3 * _try)
            nx, ny = x + np.cos(b) * 3, y + np.sin(b) * 3
            if not (f.x0 + 9 <= nx <= f.x1 - 9 and f.y0 + 9 <= ny <= f.y1 - 9):
                continue
            d = away[int(round(ny)) - f.y0, int(round(nx)) - f.x0]
            if d >= min(SPACING, best) - 0.5:
                break
        else:
            break
        a, x, y = b, nx, ny
        best = max(best, d)
        pts.append((x, y))
    return pts if best >= 4 else [start]


def _gravel_item(patch, iy, ix):
    h, w = patch.shape
    on = lambda dy, dx: 0 <= iy + dy < h and 0 <= ix + dx < w and patch[iy + dy, ix + dx]
    n, s, w_, e = on(-1, 0), on(1, 0), on(0, -1), on(0, 1)
    if not (n or s) or not (w_ or e):
        return None                                  # a one-tile sliver: no carpet piece fits
    key = ('n' if not n else 's' if not s else '') + ('w' if not w_ else 'e' if not e else '')
    if key:
        return GRAVEL_EDGE[key]
    for (dx, dy), item in GRAVEL_INNER.items():
        if not on(dy, dx):
            return item
    return GRAVEL


def build_cave(cave, brushes, present, rng, box):
    """One of the region's caves, Kanto's way, on floor 8. Returns its tiles."""
    z = 8
    f = J.Field(41, cave['box'])
    X, Y = f.X, f.Y
    n1, n2, n3 = f.noise(8), f.noise(16), f.noise(5)
    line = J.smooth_path(cave['path'], rng, 4, 8)
    path_d = f.seg_dist(line)
    # the way: wider and narrower by turns, never below WAY_HALF
    half = WAY_HALF + np.clip(n2 - np.quantile(n2, 0.6), 0, None) * 6 + np.abs(n3) * 0.8
    floor = path_d < half
    lane = path_d < 1.5
    for x, y, r in cave['rooms']:
        floor |= f.disc(x, y, r, n2, 0.6)
    # side passages, Kanto's maze: dead ends opening into a small chamber, passages off those, and
    # loops back to the way, each with rock between it and the rest
    pts = np.array([(float(x), float(y)) for x, y in line])
    seg = np.hypot(*np.diff(pts, axis=0).T)
    along = np.concatenate([[0], np.cumsum(seg)])
    starts = []
    for k in range(int(along[-1] // BRANCH_EVERY)):
        t = rng.uniform(10, max(11, along[-1] - 10))
        i = min(max(int(np.searchsorted(along, t)) - 1, 0), len(pts) - 2)
        dx, dy = pts[i + 1] - pts[i]
        starts.append((tuple(pts[i]), np.arctan2(dy, dx) + rng.choice([-1, 1]) * rng.uniform(0.9, 1.6), 0))
    while starts:
        start, heading, depth = starts.pop(0)
        away = J.distance(~floor)
        b = _branch(f, start, heading, rng.uniform(14, 40) / (1 + depth), rng, away)
        if len(b) < 3:
            continue
        width = BRANCH_HALF + rng.uniform(0, 0.8)
        floor |= f.seg_dist(J.smooth_path(b, rng, 1.5, 4)) < width + np.abs(n3) * 0.8
        end = b[-1]
        if rng.random() < 0.3:
            # it bends round and comes back to the way: a loop
            near = pts[np.argmin(np.hypot(pts[:, 0] - end[0], pts[:, 1] - end[1]) + rng.uniform(0, 15, len(pts)))]
            floor |= f.seg_dist(J.smooth_path([end, tuple(near)], rng, 3, 5)) < BRANCH_HALF
        else:
            floor |= f.disc(end[0], end[1], rng.uniform(3.5, 6.5), n1, 0.7)
        if depth < 2 and len(b) > 4 and rng.random() < 0.55:
            m = b[len(b) // 2]
            a = np.arctan2(end[1] - b[0][1], end[0] - b[0][0]) + rng.choice([-1, 1]) * rng.uniform(0.9, 1.5)
            starts.append((m, a, depth + 1))
    # the mouths: stairs up set into the earth, the floor opening in front of them
    up = {}
    near_stairs = np.zeros((f.h, f.w), bool)
    for ex, ey, facing in cave['mouths']:
        up[(ex, ey)] = STAIRS_UP[facing]
        near = abs(X - ex) <= 4
        if facing == 'south':          # players come at them from the north and go up and out south
            floor |= (abs(X - ex) <= 2) & (Y >= ey - 6) & (Y <= ey + 1)
            floor &= ~(near & (Y > ey + 1) & (Y <= ey + 8))
        else:
            floor |= (abs(X - ex) <= 2) & (Y >= ey - 1) & (Y <= ey + 6)
            floor &= ~(near & (Y < ey - 1) & (Y >= ey - 8))
        near_stairs |= (abs(X - ex) <= 3) & (abs(Y - ey) <= 4)
    floor |= lane
    # keep clear of tiles already there (another cave next door): its earth and ours side by side
    bx0, by0 = box[:2]
    occupied = present[f.y0 - by0:f.y1 - by0 + 1, f.x0 - bx0:f.x1 - bx0 + 1]
    forbid = J.dilate(occupied, 2 * WALL + 1)
    floor &= ~(forbid & ~J.dilate(lane | near_stairs, 7))
    # earth pillars standing in the big rooms, well off the way
    room_d = J.distance(floor)
    pillar = (f.noise(6) > np.quantile(f.noise(6), 0.7)) & (room_d > 3.5) & ~J.dilate(lane, 11) & ~near_stairs
    pillar = J.keep_parts(J.soften(J.dilate(pillar, 3), 1.2) & (room_d > 2.5) & ~J.dilate(lane, 9), 10)
    floor &= ~pillar
    floor = J.keep_parts(floor | lane, 1)

    def walkable(floor_, blocking):
        """Floor no dirt wall stands on (the tiles beside the earth carry a wall) and nothing blocks."""
        return floor_ & ~J.dilate(~floor_, 3) & ~blocking

    ex0, ey0, _fc = cave['mouths'][0]

    def reach(ok):
        """What players get to from the first mouth's stairs."""
        lab, _ = ndimage.label(ok, structure=np.ones((3, 3)))
        return lab == lab[ey0 - f.y0, ex0 - f.x0]

    # floor nobody can get to (a pocket behind a narrow bit): solid earth, where that walls off nothing
    blocking = np.zeros((f.h, f.w), bool)
    got = reach(walkable(floor, blocking))
    stranded = floor & ~J.dilate(got, 3) & ~lane & ~near_stairs
    floor &= ~stranded
    # decoration, kept off the way and the stairs
    inner = walkable(floor, blocking)
    clear = ~J.dilate(lane, 5) & ~near_stairs
    deco = {}
    gn = f.noise(7)
    patch = J.erode(J.dilate(floor & (gn > np.quantile(gn[floor], 0.78)), 3), 3) & floor & ~near_stairs
    patch = J.dilate(J.erode(patch, 3), 3) & patch
    for iy, ix in np.argwhere(patch):
        item = _gravel_item(patch, iy, ix)
        if item:
            deco.setdefault((ix + f.x0, iy + f.y0), []).append(item)
    rn = f.noise(4)
    rocky = (rn > np.quantile(rn, 0.8)) & inner & clear
    for iy, ix in np.argwhere(inner & clear):
        x, y = ix + f.x0, iy + f.y0
        r = rng.random()
        if rocky[iy, ix] and r < 0.55:
            deco.setdefault((x, y), []).append(int(rng.choice(MUD_ROCKS if rng.random() < 0.75 else MUD_ROCKS_STONE)))
            blocking[iy, ix] = True
        elif r < 0.012:
            deco.setdefault((x, y), []).append(int(rng.choice(BOULDERS)))
            blocking[iy, ix] = True
        elif r < 0.05:
            deco.setdefault((x, y), []).append(int(rng.choice(PEBBLES)))
    # a big stone here and there in the open
    for iy, ix in np.argwhere(J.erode(inner & clear & ~blocking, 5) & (rng.random((f.h, f.w)) < 0.004)):
        if blocking[iy:iy + 2, ix:ix + 2].any() or not (inner & clear)[iy:iy + 2, ix:ix + 2].all():
            continue
        for k, (dx, dy) in enumerate([(0, 0), (1, 0), (0, 1), (1, 1)]):
            deco.setdefault((ix + dx + f.x0, iy + dy + f.y0), []).append(BIG_STONE[k])
            blocking[iy + dy, ix + dx] = True
    # nothing the rocks close in: take away any rock standing beside floor it cut off
    for _ in range(20):
        ok = walkable(floor, blocking)
        got = reach(ok)
        cut = ok & ~got
        if not cut.any():
            break
        free = J.dilate(cut, 3) & blocking
        for iy, ix in np.argwhere(free):
            x, y = ix + f.x0, iy + f.y0
            deco[(x, y)] = [i for i in deco.get((x, y), []) if not pvmap_blocks(i)]
            blocking[iy, ix] = False
    for (x, y) in up:
        assert got[y - f.y0, x - f.x0], '%s: its stairs at %d,%d are out of reach' % (cave['name'], x, y)

    wall = J.dilate(floor, WALL) & ~floor
    assert not (occupied & (floor | wall)).any(), '%s overlaps existing tiles' % cave['name']
    cave_b, earth = brushes['cave'], brushes['earth']
    cave_items = [(i, c) for i, c in cave_b.items if c > 0]
    earth_items = [(i, c) for i, c in earth.items if c > 0]

    def brush_at(x, y):
        ix, iy = x - f.x0, y - f.y0
        if not (0 <= ix < f.w and 0 <= iy < f.h):
            return None
        return cave_b if floor[iy, ix] else earth if wall[iy, ix] else None

    tiles = {}
    for iy, ix in np.argwhere(floor | wall):
        x, y = ix + f.x0, iy + f.y0
        center = brush_at(x, y)
        ground = J.pick(rng, cave_items if center is cave_b else earth_items)
        border = []
        if center is cave_b:
            border = brushes.borders_for(center, [brush_at(x + dx, y + dy) for dx, dy in autoborder.NEIGHBOURS])
        items = [ground] + border + ([up[(x, y)]] if (x, y) in up else deco.get((x, y), []))
        tiles[(x, y, z)] = pvmap.RawTile(0, 0, None, b''.join(pvmap.item_node(i) for i in items))
    return tiles


_OTB = None


def pvmap_blocks(item):
    global _OTB
    if _OTB is None:
        import os
        _OTB = pvmap.Otb(os.path.join(J.ROOT, 'core/server/data/items/items.otb'))
    return _OTB.blocks(item)
