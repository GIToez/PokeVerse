"""Landmark buildings for the new regions' towns, built from a building already on the map so they
have its walls, windows, railings and floors exactly as its mapper laid them.

A floor of a template building is learnt as "what sits on a tile at the edge, by which of its eight
neighbours are inside": a tile on a north edge gets the north wall, a stepped corner gets that
corner's pieces, and so on. A new footprint of the same round, stepped shape takes, tile by tile,
the template tile with the same neighbours (the closest one where none is the same), so the new
building is built of the old one's pieces at a size of its own.

    from landmarks import lighthouse
    tiles = lighthouse(data, cx, cy)          # {(x, y, z): pvmap.RawTile}

The template is the Olivine Lighthouse's model, Vermilion's round limestone hall (3890-3910,
568-589): ground floor at z6, upper floors z5 and z4, its railed crown at z3.
"""
import pvmap

HALL = (3886, 564, 3914, 593)
HALL_FLOORS = {'ground': 6, 'upper': 5, 'crown': 3}
FLOOR = 458                    # wooden floor
INSIDE_GROUNDS = {458, 103}
# what a building is made of: walls, windows, railings, the floor's edging and pillars
KEEP = set(range(1049, 1054)) | {1267, 1268} | set(range(1524, 1533)) | set(range(10177, 10208)) \
    | {10468, 10477, 10486, 10487, 1113}
STAIRS_UP, STAIRS_DOWN = 1396, 459     # floorchange north on the floor below, down on the floor above
LAMP = [(0, 0, [21209, 16400]), (1, 0, [21199, 16398]), (0, 1, [16399]), (1, 1, [1479, 16397])]
TELESCOPE = 2581
# The hall's pieces by what they are (learnt from where they stand: a horizontal run, a vertical
# run, the pole where a room's north-west corner starts, the corner at its south-east), so a
# landmark can be built of another wall in the same places.
LIMESTONE = {'h': (10178, 10180, 10186), 'v': (10177, 10182, 10184), 'pole': (10179,),
             'corner': (10181, 10183, 10185, 10187), 'window_h': (10486,), 'window_v': (10487,)}
STONE = {'h': (1050,), 'v': (1049,), 'pole': (1051,), 'corner': (1053,), 'window_h': (1267,),
         'window_v': (1268,)}
RAILING = {'h': (10191,), 'v': (10190,), 'pole': (10194,), 'corner': (10197,)}
MARBLE = {'h': 1112, 'v': 1111, 'pole': 1113, 'corner': 1115, 'window_h': 1269, 'window_v': 1270}
BRICK = {'h': 1026, 'v': 1025, 'pole': 1027, 'corner': 1029, 'window_h': 1265, 'window_v': 1266}
WHITE_RAILING = {'h': 1582, 'v': 1584, 'pole': 1586, 'corner': 1588}
CAP = 23933                 # red tiles (the Pokemon buildings' red)
# the Pokemon buildings' own walls (Kanto's Centers and Marts), by piece
POKE_WHITE = {'h': 23965, 'v': 23966, 'pole': 23983, 'corner': 23969, 'window_h': 1269, 'window_v': 1270}
POKE_RED = {'h': 24105, 'v': 24107, 'pole': 24106, 'corner': 24104, 'window_h': 24105, 'window_v': 24107}
MARBLE_DOOR = 1252          # a closed door in a horizontal marble wall
STONE_KEEP = {k: v[0] for k, v in STONE.items()}


def recolour(items, walls, stone=None):
    """The hall's limestone (and its stone base, unless `stone` keeps it) as another wall."""
    out = []
    for i in items:
        for src, dst in ((LIMESTONE, walls), (STONE, stone or walls), (RAILING, WHITE_RAILING)):
            kind = next((k for k, ids in src.items() if i in ids), None)
            if kind:
                i = dst.get(kind, i)
                break
        out.append(i)
    return out


def footprint(half):
    """A round, stepped footprint like the hall's: half-widths of its rows, top to bottom."""
    return {(dx, dy - len(half) // 2) for dy, h in enumerate(half) for dx in range(-h, h + 1)}


def _key(cells, x, y):
    return tuple(int((x + dx, y + dy) in cells) for dy in (-1, 0, 1) for dx in (-1, 0, 1)
                 if dx or dy)


def learn(data):
    """{floor name: {neighbour key: item list}} from the template hall."""
    t = pvmap.read_region_raw(None, *HALL, floors=sorted(set(HALL_FLOORS.values())), data=data)
    stacks = {k: ([v.ground] if v.ground else []) + pvmap.child_item_ids(v.children) for k, v in t.items()}
    out = {}
    for name, z in HALL_FLOORS.items():
        # the building: its floor, and the tiles outside it its north and west walls stand on
        cells = {(x, y) for (x, y, zz), s in stacks.items()
                 if zz == z and s and (s[0] in INSIDE_GROUNDS or any(i in KEEP for i in s))}
        pieces = {}
        for (x, y) in cells:
            key = _key(cells, x, y)
            if all(key):
                continue
            st = stacks[(x, y, z)]
            keep = ([FLOOR] if st[0] in INSIDE_GROUNDS else []) + [i for i in st if i in KEEP]
            pieces.setdefault(key, []).append(keep)
        # the commonest stack for each neighbour key
        out[name] = {k: max(v, key=lambda s: (v.count(s), len(s))) for k, v in pieces.items()}
    return out


def _piece(learnt, key):
    if key in learnt:
        return learnt[key]
    best = min(learnt, key=lambda k: sum(a != b for a, b in zip(k, key)))
    return learnt[best]


def tile(items):
    return pvmap.RawTile(0, 0, None, b''.join(pvmap.item_node(i) for i in items))


def build_floor(learnt, cells, cx, cy, z, extra=None, replace=None, ground=None):
    """Tiles for one floor: wooden floor everywhere, the template's pieces on its edge, extra items
    added by (dx, dy), and edge pieces replaced outright by `replace`."""
    out = {}
    for (dx, dy) in cells:
        key = _key(cells, dx, dy)
        if replace and (dx, dy) in replace:
            items = [FLOOR] + replace[(dx, dy)]
        else:
            items = [FLOOR] if all(key) else list(_piece(learnt, key))
        items += (extra or {}).get((dx, dy), [])
        if ground and (not items or items[0] != FLOOR) and (cx + dx, cy + dy, z) in ground:
            items = [ground[(cx + dx, cy + dy, z)]] + items       # a wall outside: keep the land
        out[(cx + dx, cy + dy, z)] = items
    return out


# Kanto's big Pokemon Center (Viridian): white walls, a red rim round a grey flat roof - the same
# make as the Vista Lighthouse's base in the games
CENTER = (3289, 555, 3302, 567)        # its box; ground floor z7, roof z6
CENTER_FLOOR = 24193
SKYLIGHTS = set(range(23993, 24001))
ROOF = 23986
DOOR_KEEP = {23563}
CENTER_SIGN = {24046, 24047, 24048, 24049, 24050, 23978}   # the Poke Ball over the door, the sign
RIM_S = 24024
CAP_SIZE = 3
DECK_SHIFT = (1, 1)          # the observation deck's place over the tower
INNER = {'nw': 24002, 'n': 24003, 'w': 24004}   # the ring inside a Center roof's rim
RIM = {'n': 24027, 's': 24024, 'w': 24026, 'e': 24025, 'nw': 24038, 'ne': 24037, 'sw': 24039, 'se': 24036}


def _center(data):
    t = pvmap.read_region_raw(None, *CENTER, floors=[6, 7], data=data)
    return {k: ([v.ground] if v.ground else []) + pvmap.child_item_ids(v.children) for k, v in t.items()}


# The Pokemon buildings' walls have a face for each side, as Kanto's Centers use them: a wall
# on a south or east edge shows its white outside (it stands on the floor's last tile), one on a
# north or west edge its cream inside (it stands on the tile outside the floor, as Tibia's walls
# do), with their own pieces where two sides meet.
FACE = {'s': 23965, 'e': 23966, 'se': 23969, 'sw': 23970,      # white outside
        'n': 23972, 'w': 23971, 'nw': 23983}                    # cream inside, and its corner post
WALL_ITEMS = None  # set below
FACE_WINDOW = {'s': 1269, 'e': 1270}   # glass: the marble wall's windows
WALL_ITEMS = set(FACE.values()) | set(FACE_WINDOW.values())
# the red rim the Centers' roofs have round their edge, by the side it runs along
RIM_EDGE = {'n': 24027, 's': 24024, 'w': 24026, 'e': 24025,
            'nw': 24038, 'ne': 24037, 'sw': 24039, 'se': 24036}


def cap_rings(n=CAP_SIZE):
    """((dx, dy), rim side) for the cap: an n-wide ring of rim with a 2-wide ring inside it."""
    out = {}
    lo, hi = -(n // 2), (n - 1) // 2
    for dx in range(lo, hi + 1):
        for dy in range(lo, hi + 1):
            side = ('n' if dy == lo else 's' if dy == hi else '') + ('w' if dx == lo else 'e' if dx == hi else '')
            if side:
                out[(dx, dy)] = side
    if n >= 4:
        for (dx, dy), side in zip(((-1, -1), (0, -1), (-1, 0), (0, 0)), ('nw', 'ne', 'sw', 'se')):
            out[(dx + (hi + lo) // 2 + (1 if (hi - lo) % 2 else 0), dy + (hi + lo) // 2 + (1 if (hi - lo) % 2 else 0))] = side
    return list(out.items())


def put(stacks, f, tx, ty, z):
    """Lay a floor's tiles; a wall standing outside the floor keeps the ground already there
    (the base's roof round the tower's foot)."""
    for (dx, dy), items in f.items():
        k = (tx + dx, ty + dy, z)
        below = stacks.get(k)
        if items and items[0] in WALL_ITEMS and below:
            items = below[:1] + items
        stacks[k] = items


def face_walls(cells, windows=False, rim=False, floor=CENTER_FLOOR, rim_over=False):
    """{(dx, dy): items} for a floor of the given footprint walled with the Pokemon faces."""
    out = {}
    for x, y in cells:
        out[(x, y)] = [floor]
    edge_s = {(x, y) for x, y in cells if (x, y + 1) not in cells}
    edge_e = {(x, y) for x, y in cells if (x + 1, y) not in cells}
    edge_n = {(x, y) for x, y in cells if (x, y - 1) not in cells}
    edge_w = {(x, y) for x, y in cells if (x - 1, y) not in cells}
    if rim:
        for c in cells:
            side = ('n' if c in edge_n else 's' if c in edge_s else '') + \
                   ('w' if c in edge_w else 'e' if c in edge_e else '')
            if rim == 'nw' and ('s' in side or 'e' in side):
                continue
            if side:
                out[c][0] = RIM_EDGE[side]
    for c in cells:
        s_, e_ = c in edge_s, c in edge_e
        w_ = (c[0] - 1, c[1]) not in cells
        if s_ and e_:
            # a square corner: the south and the east wall both (the chamfered corner piece needs
            # a roof's rim over it to hide the floor beyond it)
            out[c] += [FACE_WINDOW['s'] if windows else FACE['s'], FACE_WINDOW['e'] if windows else FACE['e']] \
                if not rim_over else [FACE['se']]
        elif s_:
            out[c].append(FACE['sw'] if w_ and rim_over else (FACE_WINDOW['s'] if windows else FACE['s']))
        elif e_:
            out[c].append(FACE_WINDOW['e'] if windows else FACE['e'])
    nw_posts = set()
    if rim_over:
        # the north-west corner: the Centers' post on the floor's corner tile, the north and
        # west walls starting from it
        for x, y in cells:
            if (x, y - 1) not in cells and (x - 1, y) not in cells:
                out[(x, y)].append(FACE['nw'])
                nw_posts.add((x, y))
    if rim_over:
        # under a bevelled corner nothing but the corner: past its bevel shows what is below
        # (the base's roof, the ground), not this floor's tile
        for c, items in out.items():
            if any(i in (FACE['se'], FACE['sw'], FACE['nw']) for i in items):
                out[c] = [i for i in items if i != floor]
    # north and west: on the tiles outside
    outside = {}
    for x, y in cells:
        if (x, y) in nw_posts:
            continue
        # as on the Centers, a west wall stops short of the south-west corner and a north wall
        # of the north-east one: the corner's own walls end them
        if (x, y - 1) not in cells and (x + 1, y) in cells:
            outside.setdefault((x, y - 1), set()).add('n')
        if (x - 1, y) not in cells and (x, y + 1) in cells:
            outside.setdefault((x - 1, y), set()).add('w')
        if (x - 1, y - 1) not in cells and (x - 1, y) not in cells and (x, y - 1) not in cells:
            outside.setdefault((x - 1, y - 1), set()).add('nw')
    for c, sides in outside.items():
        if c in cells:
            continue
        items = []
        if 'n' in sides:
            items.append(FACE['n'])
        if 'w' in sides:
            items.append(FACE['w'])
        out[c] = items
    return out


def lighthouse(data, cx, cy, z=7):
    """Sunyshore's Vista Lighthouse as in Diamond and Pearl: a square white base with a red rim and
    a grey flat roof (Kanto's big Center's shell, its door in the middle of the south wall), and
    rising out of its roof a round tower striped red and white, two rings of blue windows at the
    top (the observation deck, telescopes at the windows) and a red cap. Stairs wind up inside the
    tower. (cx, cy) is the base's middle; the door is at the base's south wall."""
    learnt = learn(data)
    center = _center(data)
    x0, y0, x1, y1 = CENTER
    ox, oy = cx - (x0 + x1) // 2, cy - (y0 + y1) // 2
    stacks = {}
    land = pvmap.read_region_raw(None, cx - 9, cy - 9, cx + 9, cy + 9, floors=[z], data=data)
    ground = {k: v.ground or (pvmap.child_item_ids(v.children) or [None])[0] for k, v in land.items()}
    # the base: the Center's walls and roof, its inside emptied, its skylights roofed over
    for (x, y, zz), items in center.items():
        k = (x + ox, y + oy, z - (7 - zz))
        edge = x in (x0, x1) or y in (y0, y1)
        if zz == 7:
            if not edge:
                items = [CENTER_FLOOR]
            elif items and items[0] not in range(23900, 24300):          # door: on the land
                items = [ground.get(k, items[0])] + [i for i in items[1:] if 23900 <= i < 24300 or i in DOOR_KEEP]
            else:
                items = [i for i in items if (23900 <= i < 24300 or i in DOOR_KEEP) and i not in CENTER_SIGN]
        else:
            # the roof: its rim kept, the Center's skylights and dome taken off
            items = [ROOF] if not edge else [RIM_S if i in CENTER_SIGN else i for i in items]
        stacks[k] = items
    # the tower, out of the middle of the roof
    tx, ty = cx, cy           # the tower in the middle of the base (14 x 13: as near as 5 tiles go)
    tower = footprint([2, 2, 2, 2, 2])                 # 5 x 5: the Pokemon walls are made for square corners
    deck = footprint([3] * 7)                          # 7 x 7: the deck stands out round the 5-wide tower
    cap = footprint([1, 2, 2, 2, 1])
    stairs = [(-1, 0), (1, 0)]
    bands = [POKE_WHITE] * 4       # z6 .. z3
    # ground floor: stairs up inside where the tower stands above
    stacks[(tx + stairs[0][0], ty + stairs[0][1], z)] = [CENTER_FLOOR, STAIRS_UP]
    level = 1
    for walls in bands:
        zz = z - level
        f = face_walls(tower, rim_over=True)   # the bevelled corners all the way up
        f[stairs[level % 2]].append(STAIRS_UP)
        f[stairs[(level - 1) % 2]].append(STAIRS_DOWN)
        put(stacks, f, tx, ty, zz)
        level += 1
    # the observation deck: two rings of windows, the lower one with telescopes
    # set a tile over and down from the tower: drawn up and left as everything above is, it
    # then sits over the tower
    dkx, dky = tx + DECK_SHIFT[0], ty + DECK_SHIFT[1]
    windows = dict(POKE_WHITE, h=MARBLE['window_h'], v=MARBLE['window_v'])
    for n in (1,):          # one ring of windows, the observation deck, under the roof
        zz = z - level
        sx, sy = stairs[(level - 1) % 2]
        extra = {(sx - DECK_SHIFT[0], sy - DECK_SHIFT[1]): [STAIRS_DOWN]}
        for d in ((0, -2), (-2, 1), (2, 1), (0, 2)):
            extra.setdefault(d, []).append(TELESCOPE)
        # the top ring has the roof over it: its corners are the Centers' own, made to sit
        # under a roof's bevelled corners
        f = face_walls(deck, windows=True, rim=False, rim_over=n == 1)
        for d, items in extra.items():
            f[d] += items
        put(stacks, f, dkx, dky, zz)
        level += 1
    # the top: a roof made as the Centers' are - the red rim round its edge, an inner ring
    # inside that, grey roof in the middle - and the lamp standing in its middle
    x0, x1 = min(dx for dx, _ in deck), max(dx for dx, _ in deck)
    y0, y1 = min(dy for _, dy in deck), max(dy for _, dy in deck)
    for (dx, dy) in deck:
        side = ('n' if dy == y0 else 's' if dy == y1 else '') + ('w' if dx == x0 else 'e' if dx == x1 else '')
        if side:
            items = [RIM[side]]
        elif dy == y0 + 1 and dx == x0 + 1:
            items = [INNER['nw']]
        elif dy == y0 + 1 and dx < x1:
            items = [INNER['n']]
        elif dx == x0 + 1 and dy < y1:
            items = [INNER['w']]
        else:
            items = [ROOF]
        stacks[(dkx + dx, dky + dy, z - level)] = items
    # the red rounded cap on it: a ring of the Centers' red rim three tiles across, bevelled
    # down every side, each piece laid on the grey roof (which its bevels show, not the floor
    # below)
    for (dx, dy), side in cap_rings():
        stacks[(dkx + dx, dky + dy, z - level)] = [ROOF, RIM[side]]
    return {k: tile([i for i in v if i]) for k, v in stacks.items()}
