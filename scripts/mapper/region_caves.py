"""The caves of a region built by build_region.py, made like Johto's (build_johto.build_cave): one
floor down (floor 8), mountain top ground carved out of solid rock, rooms along a winding way.

Two kinds:
- passes: where a route runs into a mountain range and out the far side (the roads stop at the
  rock), a cave takes it underneath, a mouth at each end (Oreburgh Gate, Mt. Coronet, Twist
  Mountain, ...);
- the region's cave landmarks (CAVES in build_region's REGIONS): one mouth in the nearest rock
  face (or a rock mound raised for it), the cave running in under the rock.

A mouth is stairs down set into the rock face at the end of a short ravine cut into the mountain,
like Kanto's and Johto's. Stairs only face north or south (players walk out that way), so a route
reaching the rock from the east or west turns north up its ravine to them.

No wild Pokémon yet (phase 2).
"""
import numpy as np

import build_johto as J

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
    cells.add(stairs)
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
        box = (min(xs) - 22, min(ys) - 22, max(xs) + 22, max(ys) + 22)
        area = {(x, y) for x in range(box[0], box[2] + 1, 4) for y in range(box[1], box[3] + 1, 4)}
        if area & taken:
            print('  cave %s skipped: it would run into another' % name)
            return
        taken.update(area)
        rooms = _rooms(path, rng) + [(path[-1][0], path[-1][1], 8)]
        mid = rooms[len(rooms) // 2]
        caves.append({'name': name, 'box': box, 'mouths': [(x, y, fc) for (x, y), fc in mouths],
                      'path': path, 'rooms': rooms, 'pond': (mid[0], mid[1], 3), 'rate': 0, 'free_water': True,
                      'light': 'crystal'})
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
            path = [sa] + line[i0 + 6:i1 - 5:6] + [sb]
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
