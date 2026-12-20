"""The halls of the Hoenn, Sinnoh and Unova gyms for build_gyms.py, each after its gym in the games
(docs/gyms.md): Rustboro's crevices, Mauville's switched barriers, Fortree's spinning gates,
Sootopolis's thin ice and so on, laid out the Kanto way: the battle field at the top with the last
two trainers before it, the puzzle across the middle with the first four in it, the entrance at the
bottom. Plan tiles are build_gyms.py's.

Each plan function returns {0: rows} plus, where it has them, 'warps' {(x, y): (x, y)} and 'gates'
{(x, y): trainer number}. solve() checks a plan can be crossed (with the levers, arrows, ice and warp
pads), and every trainer can be reached; thin_ok() that each field of thin ice can be crossed
stepping on every tile once.
"""
import collections

W = 29
BLOCKING = set('# kholzW') | set('0123456789')


def frame(h=31, top=None, bottom=None):
    """A hall W x h: the battle field's corner at (9, 1), trainers 5 and 6 beside it, a wall across at
    y 10 and at y h - 7 (open where top / bottom say, all open if None), the entrance below."""
    g = [['#'] * W] + [['#'] + ['.'] * (W - 2) + ['#'] for _ in range(h - 2)] + [['#'] * W]
    g[1][9] = 'A'
    g[7][4], g[7][24] = '5', '6'
    for y, gaps in ((10, top), (h - 7, bottom)):
        if gaps is not None:
            for x in range(1, W - 1):
                g[y][x] = '.' if x in gaps else '#'
    for y in range(h - 6, h - 1):
        for x in range(1, W - 1):
            g[y][x] = ','
    g[h - 2][14], g[h - 2][13] = 'E', 'X'
    return g


def paint(g, x0, y0, x1, y1, ch):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            g[y][x] = ch


def put(g, cells, ch):
    for x, y in cells:
        g[y][x] = ch


def line(g, pts, ch):
    """Straight runs between the points."""
    for (ax, ay), (bx, by) in zip(pts, pts[1:]):
        for x in range(min(ax, bx), max(ax, bx) + 1):
            for y in range(min(ay, by), max(ay, by) + 1):
                g[y][x] = ch


def rows(g):
    return [''.join(r) for r in g]


def out(g, **extra):
    d = {0: rows(g)}
    d.update({k: v for k, v in extra.items() if v})
    return d


# ---- checks --------------------------------------------------------------------------------------

ARROW = {'^': (0, -1), '>': (1, 0), 'V': (0, 1), '<': (-1, 0)}


def solve(plan, decor=''):
    """{(x, y, switched): moves} reachable from the entrance."""
    g = plan[0]
    warps = dict(plan.get('warps', {}))
    H = len(g)

    def at(x, y):
        return g[y][x] if 0 <= y < H and 0 <= x < len(g[y]) else ' '

    def passable(x, y, sw):
        c = at(x, y)
        if c in BLOCKING or c in decor or c in 'pw':
            return c == 'w'
        if c == '[':
            return sw
        if c == ']':
            return not sw
        if c == 'b':
            return not sw
        if c == 'B':
            return sw
        if c == 'o':
            return False
        return True

    start = next((x, y) for y, r in enumerate(g) for x, c in enumerate(r) if c == 'E')
    s0 = start + (False,)
    dist, q = {s0: 0}, collections.deque([s0])
    while q:
        cx, cy, sw = c = q.popleft()
        nxt = []
        if (cx, cy) in warps:
            nxt.append(warps[(cx, cy)] + (sw,))
        else:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                x, y = cx + dx, cy + dy
                if at(x, y) == 'r':
                    nxt.append((x, y, sw))
                    continue
                if not passable(x, y, sw):
                    continue
                while at(x, y) == 'i' and passable(x + dx, y + dy, sw):
                    x, y = x + dx, y + dy
                seen = set()
                while at(x, y) in ARROW and (x, y) not in seen:
                    seen.add((x, y))
                    ax, ay = ARROW[at(x, y)]
                    if not passable(x + ax, y + ay, sw):
                        break
                    x, y = x + ax, y + ay
                nxt.append((x, y, sw))
            if any(at(cx + dx, cy + dy) == 'l' for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                nxt.append((cx, cy, not sw))
        for n in nxt:
            if n not in dist:
                dist[n] = dist[c] + 1
                q.append(n)
    return dist


def check(key, plan, decor=''):
    """The battle field and every trainer can be reached, and the thin ice crossed."""
    g = plan[0]
    d = solve(plan, decor)
    spots = {(x, y) for x, y, _ in d}
    ax = next(x for x, c in enumerate(g[1]) if c == 'A')
    if not any((x, 9) in spots for x in range(ax, ax + 11)):
        raise AssertionError('%s: the battle field can\'t be reached from the entrance' % key)
    for y, r in enumerate(g):
        for x, c in enumerate(r):
            if c.isdigit() and not any((x + dx, y + dy) in spots for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                raise AssertionError('%s: trainer %s at %s can\'t be reached' % (key, c, (x, y)))
    thin_ok(key, g)
    return max(d.values())


def thin_ok(key, g):
    """Each field of thin ice: a way from a tile next to solid floor, over every tile once, to the
    tile by its way off ('!')."""
    H = len(g)
    seen = set()
    for y in range(H):
        for x in range(len(g[y])):
            if g[y][x] != '~' or (x, y) in seen:
                continue
            field, todo = set(), [(x, y)]
            while todo:
                c = todo.pop()
                if c in field or g[c[1]][c[0]] != '~':
                    continue
                field.add(c)
                todo += [(c[0] + dx, c[1] + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
            seen |= field
            nb = lambda c: [(c[0] + dx, c[1] + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
            ends = {c for c in field if any(g[n[1]][n[0]] == '!' for n in nb(c))}
            starts = {c for c in field if any(g[n[1]][n[0]] in '.,E' for n in nb(c))}
            assert ends, '%s: thin ice at %s with no way off' % (key, (x, y))

            def dfs(c, left):
                if not left:
                    return c in ends
                for n in nb(c):
                    if n in left:
                        left.discard(n)
                        if dfs(n, left):
                            return True
                        left.add(n)
                return False
            if not any(dfs(s, field - {s}) for s in starts):
                raise AssertionError('%s: the thin ice at %s can\'t be crossed stepping on every tile once' % (key, (x, y)))


def corners(g, m=True, f=True):
    """The usual ornaments: 'm' in the top hall's corners, 'f' either side of the entrance."""
    H = len(g)
    if m:
        for x in (1, W - 2):
            for y in (2, 8):
                if g[y][x] == '.':
                    g[y][x] = 'm'
    if f:
        for x in (2, W - 3):
            if g[H - 3][x] == ',':
                g[H - 3][x] = 'f'


# ---- Hoenn ---------------------------------------------------------------------------------------

def rustboro():
    """Roxanne: three crevices across the hall; push a boulder (Strength) into the one gap in each.
    The lever by the entrance rolls the boulders back."""
    g = frame()
    for y, gap in ((21, 8), (17, 20), (13, 5)):
        paint(g, 1, y, W - 2, y, 'o')
        g[y][gap] = 'w'
    put(g, [(8, 23), (17, 19), (9, 15), (12, 19), (23, 15), (3, 23)], 'r')
    g[29][16] = 'z'
    for i, c in enumerate([(22, 22), (4, 19), (24, 15), (13, 11)]):
        g[c[1]][c[0]] = str(i + 1)
    put(g, [(2, 11), (26, 11), (26, 23)], 's')
    corners(g)
    return out(g)


def dewford():
    """Brawly: the dark gym, a narrow way that zigzags up, each door opened by beating the trainer
    who guards it (in the games the room lights up as you beat them)."""
    g = frame()
    gates = {}
    for i, (y, x) in enumerate(((21, 3), (17, 25), (13, 3), (10, 25))):
        paint(g, 1, y, W - 2, y, '#')
        g[y][x] = 'G'
        gates[(x, y)] = i + 1
    for x, ys in ((10, (22, 23)), (19, (23, 24)), (8, (19, 20)), (16, (18, 19)), (11, (15, 16)), (20, (14, 15)), (14, (11,))):
        for y in ys:
            g[y][x] = '#'
    for i, (x, y) in enumerate(((5, 22), (23, 18), (5, 14), (23, 11))):
        g[y][x] = str(i + 1)
    corners(g)
    return out(g, gates=gates)


def mauville():
    """Wattson: electric barriers in every wall; each switch flips which ones are up."""
    g = frame(top=[14])
    paint(g, 1, 20, W - 2, 20, '#')
    paint(g, 1, 15, W - 2, 15, '#')
    paint(g, 14, 16, 14, 19, '#')
    g[20][6], g[20][22] = '[', ']'
    g[15][6], g[15][22] = ']', '['
    g[17][14] = '['
    g[10][14] = ']'
    g[18][20], g[12][4] = 'l', 'l'
    for i, (x, y) in enumerate(((4, 22), (24, 17), (9, 13), (20, 12))):
        g[y][x] = str(i + 1)
    put(g, [(26, 22), (2, 17), (26, 12)], 'm')
    corners(g)
    return out(g)


def lavaridge():
    """Flannery: a lake of lava with rock islands; the geysers on them throw you to another island."""
    g = frame(top=[14])
    paint(g, 1, 11, W - 2, 23, 'W')
    isles = {0: (13, 21), 1: (3, 19), 2: (23, 19), 3: (8, 15), 4: (18, 15), 5: (3, 11), 6: (13, 12), 7: (23, 11)}
    for x, y in isles.values():
        paint(g, x, y, x + 2, y + 2, '.')
    paint(g, 13, 24, 15, 24, '.')
    g[11][14] = '.'
    mid = {k: (x + 1, y + 1) for k, (x, y) in isles.items()}
    back = (14, 23)
    warps = {(13, 21): mid[1], (15, 21): mid[2],
             (3, 19): back, (5, 19): mid[3],
             (25, 19): back, (23, 19): mid[4],
             (8, 15): mid[5], (10, 15): mid[1],
             (20, 15): mid[7], (18, 15): mid[2],
             (3, 11): mid[3], (5, 11): back,
             (25, 11): mid[6], (23, 11): mid[4]}
    for x, y in warps:
        g[y][x] = 'P'
    for i, (x, y) in enumerate(((4, 21), (24, 21), (4, 13), (24, 13))):
        g[y][x] = str(i + 1)
    corners(g)
    return out(g, warps=warps)


def rooms(g, doors):
    """Six rooms across the middle (three by two), doors between them: {(x, y): tile}."""
    paint(g, 1, 17, W - 2, 17, '#')
    paint(g, 9, 11, 9, 23, '#')
    paint(g, 19, 11, 19, 23, '#')
    for (x, y), c in doors.items():
        g[y][x] = c


def petalburg():
    """Norman: rooms with a trainer in each, and doors that open once you've beaten them; two ways
    through, left or right, to the room before the field."""
    g = frame(top=[14], bottom=[14])
    rooms(g, {(9, 21): 'G', (19, 21): 'G', (4, 17): 'G', (24, 17): 'G', (9, 13): '.', (19, 13): '.'})
    g[10][14] = 'G'
    gates = {(9, 21): 1, (19, 21): 1, (4, 17): 2, (24, 17): 3, (14, 10): 4}
    for i, (x, y) in enumerate(((14, 19), (4, 20), (24, 20), (14, 13))):
        g[y][x] = str(i + 1)
    put(g, [(1, 23), (27, 23), (1, 11), (27, 11), (10, 11), (18, 11)], 'f')
    corners(g)
    return out(g, gates=gates)


def fortree():
    """Winona: walkways over the water, and spinning gates (arrows) that only let you one way."""
    g = frame(top=[14], bottom=[14])
    paint(g, 1, 11, W - 2, 23, 'o')
    for y in (22, 18, 14, 11):
        paint(g, 3, y, 25, y, '.')
    g[23][14] = '.'
    for x, (y0, y1), ch in ((3, (19, 21), '^'), (14, (19, 21), 'V'), (25, (15, 17), '^'), (8, (15, 17), 'V'),
                            (11, (12, 13), '^'), (20, (12, 13), 'V')):
        paint(g, x, y0, x, y1, ch)
    put(g, [(16, 18), (17, 18)], '>')
    put(g, [(17, 14), (18, 14)], '<')
    for i, (x, y) in enumerate(((8, 23), (20, 19), (16, 15), (5, 12))):
        g[y][x] = str(i + 1)
    corners(g)
    return out(g)


def mossdeep():
    """Tate and Liza: rooms with no doors, only warp pads; find the chain to the room before the field."""
    g = frame(top=[14], bottom=[14])
    rooms(g, {})
    back = (14, 22)
    warps = {(11, 19): (5, 21), (17, 19): (23, 21), (14, 19): (23, 14),
             (2, 19): back, (7, 19): (5, 14),
             (26, 19): back, (21, 19): (5, 21),
             (2, 12): back, (7, 12): (14, 13),
             (26, 12): back, (21, 12): (23, 21)}
    for x, y in warps:
        g[y][x] = 'P'
    for i, (x, y) in enumerate(((12, 22), (25, 22), (24, 15), (3, 15))):
        g[y][x] = str(i + 1)
    corners(g)
    return out(g, warps=warps)


def sootopolis():
    """Juan: two fields of thin ice; step on every tile once and the way on opens, twice and you fall
    through."""
    g = frame(top=[14], bottom=[10])
    paint(g, 1, 20, W - 2, 23, '#')
    paint(g, 10, 21, 18, 23, '~')
    g[20][18] = '!'
    paint(g, 1, 11, W - 2, 16, '#')
    paint(g, 6, 12, 14, 15, '~')
    g[14][8] = g[13][12] = '#'
    g[16][6] = '.'
    g[11][14] = '!'
    for i, (x, y) in enumerate(((3, 18), (25, 18), (3, 9), (25, 9))):
        g[y][x] = str(i + 1)
    corners(g)
    return out(g)


# ---- Sinnoh --------------------------------------------------------------------------------------

def trainers_at(g, cells):
    for i, (x, y) in enumerate(cells):
        g[y][x] = str(i + 1)


def oreburgh():
    """Roark: the mine's terraces; the ledges only let you jump down, so find the stairs up."""
    g = frame(top=[23], bottom=[14])
    for y, stair in ((20, 2), (15, 26), (12, 4)):
        paint(g, 1, y, W - 2, y, 'V')
        g[y][stair] = '.'
    for x, ys in ((6, (21, 22)), (20, (22, 23)), (9, (16, 17, 18)), (18, (17, 18, 19)), (12, (13,)), (22, (14,))):
        for y in ys:
            g[y][x] = '#'
    trainers_at(g, ((12, 22), (14, 17), (20, 13), (8, 14)))
    put(g, [(26, 23), (2, 17), (26, 13)], 'm')
    corners(g)
    return out(g)


def ring(g, x0, y0, x1, y1, ch):
    paint(g, x0, y0, x1, y0, ch)
    paint(g, x0, y1, x1, y1, ch)
    paint(g, x0, y0, x0, y1, ch)
    paint(g, x1, y0, x1, y1, ch)


def eterna():
    """Gardenia: the flower clock, three rings of hedges round a switch; it turns which gaps are open,
    so you go in by one way and out by another."""
    g = frame(top=[14], bottom=[14])
    paint(g, 1, 11, 3, 23, 'h')
    paint(g, 25, 11, 27, 23, 'h')
    ring(g, 4, 11, 24, 23, 'h')
    ring(g, 8, 13, 20, 21, 'h')
    ring(g, 11, 15, 17, 19, 'h')
    g[23][14] = '.'
    g[11][14] = '['
    g[17][8], g[17][20] = ']', '['
    g[15][14], g[19][14] = ']', '['
    g[17][14] = 'l'
    trainers_at(g, ((6, 21), (22, 13), (10, 20), (16, 16)))
    corners(g)
    return out(g)


def veilstone():
    """Maylene: one narrow way round the hall, blocked by boulders at every corner; push each into
    the nook beyond the corner (push one wrong and pull the lever by the entrance)."""
    g = frame(top=[10], bottom=[14])
    paint(g, 1, 11, W - 2, 23, '#')
    line(g, [(14, 23), (14, 21), (4, 21), (4, 17), (24, 17), (24, 13), (10, 13), (10, 11)], '.')
    put(g, [(14, 20), (3, 21), (4, 16), (25, 17), (24, 12), (9, 13)], '.')
    put(g, [(14, 22), (6, 21), (4, 19), (21, 17), (24, 15), (12, 13)], 'r')
    g[29][16] = 'z'
    trainers_at(g, ((9, 22), (13, 18), (17, 14), (11, 12)))
    corners(g)
    return out(g)


def pastoria():
    """Crasher Wake: platforms on the water, joined by walkways that the switches raise and lower
    (in the games, the water level)."""
    g = frame(top=[14], bottom=[14])
    paint(g, 1, 11, W - 2, 23, 'o')
    for x0, y0, x1, y1 in ((12, 22, 16, 23), (2, 19, 6, 22), (22, 19, 26, 22), (4, 15, 24, 17), (2, 11, 6, 13),
                           (22, 11, 26, 13), (12, 11, 16, 12)):
        paint(g, x0, y0, x1, y1, '.')
    paint(g, 7, 22, 11, 22, 'b')
    paint(g, 17, 22, 21, 22, 'B')
    g[18][5], g[18][23] = 'B', 'b'
    g[14][5], g[14][23] = 'b', 'B'
    paint(g, 7, 12, 11, 12, 'B')
    paint(g, 17, 12, 21, 12, 'b')
    put(g, [(2, 19), (26, 19), (2, 11), (26, 11), (14, 17)], 'l')
    trainers_at(g, ((4, 21), (24, 21), (10, 16), (24, 13)))
    corners(g)
    return out(g)


def hearthome():
    """Fantina: three walls of doors in the dark; behind the wrong ones the floor gives way. The
    candles show the right door."""
    g = frame(top=[14], bottom=[14])
    for y, right in ((21, 22), (17, 6), (13, 14)):
        paint(g, 1, y, W - 2, y, '#')
        paint(g, 1, y - 1, W - 2, y - 1, 'p')
        for x in (6, 14, 22):
            g[y][x] = '.'
        g[y - 1][right] = '.'
        g[y + 1][right - 1] = g[y + 1][right + 1] = 'c'
    trainers_at(g, ((10, 23), (24, 19), (3, 15), (24, 11)))
    corners(g)
    return out(g)


def canalave():
    """Byron: steel platforms over a pit; the switch swings the girders between them."""
    g = frame(top=[14], bottom=[14])
    paint(g, 1, 11, W - 2, 23, 'o')
    for x0, y0, x1, y1 in ((12, 21, 16, 23), (22, 17, 26, 21), (11, 16, 17, 18), (12, 11, 16, 13)):
        paint(g, x0, y0, x1, y1, '.')
    put(g, [(14, 19), (14, 20)], 'b')
    put(g, [(14, 14), (14, 15)], 'B')
    paint(g, 17, 21, 21, 21, 'b')
    paint(g, 24, 12, 24, 16, 'B')
    paint(g, 17, 12, 23, 12, 'B')
    g[17][26] = 'l'
    trainers_at(g, ((16, 17), (25, 20), (12, 13), (16, 11)))
    corners(g)
    return out(g)


# the ice blocks: a search (random, seed 3) for the longest way across, 26 moves, that also reaches
# all four trainers' patches of snow
SNOWPOINT_BLOCKS = [(1, 13), (2, 21), (3, 15), (4, 18), (6, 16), (6, 21), (7, 12), (7, 20), (7, 22), (9, 11), (9, 22),
                    (10, 17), (10, 22), (12, 16), (14, 16), (19, 11), (21, 20), (23, 11), (23, 20), (23, 21), (25, 20),
                    (27, 21)]


def snowpoint(blocks=None):
    """Candice: a rink of ice you slide across until something stops you, the trainers by the patches
    of snow you can stop on; out at the top."""
    g = frame(top=[20], bottom=[14])
    paint(g, 1, 11, W - 2, 23, 'i')
    patches = ((4, 21), (24, 19), (8, 14), (20, 13))
    for i, (x, y) in enumerate(patches):
        g[y][x] = '.'
        g[y - 1][x] = str(i + 1)
    for x, y in (blocks or SNOWPOINT_BLOCKS):
        g[y][x] = 'k'
    corners(g)
    return out(g)


def sunyshore():
    """Volkner: conveyor walkways (in the games, turning gears); a switch swaps the barriers between
    the levels."""
    g = frame(top=[14], bottom=[14])
    paint(g, 1, 11, W - 2, 23, '#')
    for y in (22, 17, 12):
        paint(g, 2, y, 26, y, '.')
    g[23][14] = g[11][14] = '.'
    paint(g, 2, 18, 2, 21, 'V')
    paint(g, 2, 13, 2, 16, '^')
    paint(g, 26, 18, 26, 21, '^')
    paint(g, 26, 13, 26, 16, 'V')
    paint(g, 14, 18, 14, 21, '.')
    paint(g, 14, 13, 14, 16, '.')
    g[19][14], g[15][14] = ']', '['
    paint(g, 4, 17, 8, 17, '>')
    g[18][24] = 'l'
    trainers_at(g, ((6, 23), (20, 18), (8, 13), (20, 11)))
    corners(g)
    return out(g)


# ---- Unova ---------------------------------------------------------------------------------------

def aspertia():
    """Cheren: the Trainers' School's classrooms; each door opens once you've beaten its class's
    trainer."""
    g = frame(top=[14], bottom=[14])
    gates = {}
    for y, n in ((20, 2), (15, 4)):
        paint(g, 1, y, W - 2, y, '#')
        g[y][14] = 'G'
        gates[(14, y)] = n
    for y in (22, 18, 12):
        for x in (4, 6, 8, 20, 22, 24):
            g[y][x] = 'd'
    trainers_at(g, ((5, 23), (22, 21), (5, 17), (22, 16)))
    corners(g)
    return out(g, gates=gates)


def striaton():
    """Cilan, Chili and Cress: the restaurant; three curtains on the dining room's wall, each a warp to
    one of the kitchens behind, and only one kitchen has the way on."""
    g = frame(top=[14])
    paint(g, 1, 18, W - 2, 18, '#')
    paint(g, 9, 11, 9, 17, '#')
    paint(g, 19, 11, 19, 17, '#')
    hall = (14, 22)
    warps = {(5, 19): (24, 14), (14, 19): (5, 14), (23, 19): (14, 14), (2, 16): hall, (26, 16): hall}
    for x, y in warps:
        g[y][x] = 'P'
    for x, y in ((6, 22), (10, 22), (18, 22), (22, 22)):
        g[y][x] = 't'
    trainers_at(g, ((8, 21), (4, 12), (24, 12), (11, 12)))
    corners(g)
    return out(g, warps=warps)


def virbank():
    """Roxie: the club; the band's barriers open one at a time, as you beat each trainer, up the hall
    to the stage."""
    g = frame(top=[14], bottom=[14])
    gates = {}
    for i, (y, x) in enumerate(((21, 24), (17, 4), (13, 24), (10, 14))):
        if y != 10:
            paint(g, 1, y, W - 2, y, '#')
        g[y][x] = 'G'
        gates[(x, y)] = i + 1
    put(g, [(10, 22), (18, 23), (12, 19), (16, 19), (8, 15), (20, 15), (6, 11), (22, 11)], 'm')
    trainers_at(g, ((22, 22), (6, 18), (22, 14), (16, 11)))
    corners(g, m=False)
    return out(g, gates=gates)


def nacrene():
    """Lenora: the museum's library; shelves move when you pull the right book (the levers), opening
    one gap and closing another."""
    g = frame(top=[14], bottom=[14])
    for y, gaps in ((21, {4: ']', 24: '['}), (17, {4: '[', 14: ']'}), (13, {24: ']', 10: '['})):
        paint(g, 1, y, W - 2, y, 'h')
        for x, c in gaps.items():
            g[y][x] = c
    put(g, [(20, 23), (24, 19), (4, 15)], 'l')
    for x in (8, 12, 16, 20):
        g[19][x] = g[15][x] = 'h'
    trainers_at(g, ((8, 22), (18, 19), (14, 15), (6, 11)))
    corners(g)
    return out(g)


def castelia():
    """Burgh: the hive; walls of honey that let you through once you've beaten their trainer, and
    gaps that lead only into the comb's dead ends."""
    g = frame(top=[14], bottom=[14])
    gates = {}
    for y, gate, gap, n in ((21, 8, 24, 1), (17, 20, 4, 2), (13, 8, 24, 3)):
        paint(g, 1, y, W - 2, y, 'h')
        g[y][gate], g[y][gap] = 'G', '.'
        gates[(gate, y)] = n
    paint(g, 21, 18, 21, 20, 'h')
    paint(g, 7, 14, 7, 16, 'h')
    paint(g, 21, 11, 21, 12, 'h')
    g[10][14] = 'G'
    gates[(14, 10)] = 4
    trainers_at(g, ((10, 22), (18, 18), (10, 14), (12, 11)))
    corners(g)
    return out(g, gates=gates)


def track(g, pts):
    """Arrows along the polyline, each pointing on to the next tile."""
    for (ax, ay), (bx, by) in zip(pts, pts[1:]):
        dx, dy = (bx > ax) - (bx < ax), (by > ay) - (by < ay)
        ch = {(0, -1): '^', (1, 0): '>', (0, 1): 'V', (-1, 0): '<'}[(dx, dy)]
        x, y = ax, ay
        while (x, y) != (bx, by):
            g[y][x] = ch
            x, y = x + dx, y + dy
    # the last tile points on the way the last run goes
    g[pts[-1][1]][pts[-1][0]] = ch


def nimbasa():
    """Elesa: the roller coaster; ride the tracks from platform to platform (some only bring you back)."""
    g = frame(top=[21], bottom=[14])
    paint(g, 1, 11, W - 2, 23, 'o')
    for x0, y0, x1, y1 in ((12, 22, 16, 23), (8, 15, 10, 17), (18, 18, 20, 20), (19, 11, 23, 13)):
        paint(g, x0, y0, x1, y1, '.')
    track(g, [(11, 22), (3, 22), (3, 16), (7, 16)])
    track(g, [(17, 22), (25, 22), (25, 19), (21, 19)])
    track(g, [(17, 19), (13, 19), (13, 21)])
    track(g, [(9, 14), (9, 12), (18, 12)])
    track(g, [(9, 18), (9, 21)])
    trainers_at(g, ((16, 23), (20, 20), (8, 17), (23, 12)))
    corners(g)
    return out(g)


def driftveil():
    """Clay: the mine; ledges you can only jump down, a crevice in each to fill with a boulder so you
    can climb (the lever by the entrance rolls them back)."""
    g = frame(top=[5], bottom=[22])
    paint(g, 1, 20, W - 2, 20, 'V')
    g[20][3] = 'w'
    g[22][3] = 'r'
    paint(g, 1, 13, W - 2, 13, 'V')
    g[13][24] = 'w'
    g[15][20] = 'r'
    for x, ys in ((10, range(14, 19)), (16, range(15, 20))):
        for y in ys:
            g[y][x] = '#'
    put(g, [(6, 22), (18, 11)], 'r')
    g[29][16] = 'z'
    put(g, [(26, 23), (1, 17), (26, 11)], 'q')
    trainers_at(g, ((12, 22), (6, 16), (22, 18), (14, 11)))
    corners(g)
    return out(g)


def mistralton():
    """Skyla: the airfield's cannons; climb in and be shot to another platform."""
    g = frame(top=[14], bottom=[14])
    paint(g, 1, 11, W - 2, 23, 'o')
    plats = {'B': (13, 21), 'L1': (2, 19), 'R1': (24, 19), 'L2': (2, 14), 'R2': (24, 14), 'C': (13, 15), 'T': (13, 11)}
    for x, y in plats.values():
        paint(g, x, y, x + 2, y + 2, '.')
    g[23][14] = g[24][14] = '.'
    mid = {k: (x + 1, y + 1) for k, (x, y) in plats.items()}
    warps = {(13, 21): mid['L1'], (15, 21): mid['R1'],
             (2, 19): mid['B'], (4, 19): mid['C'],
             (26, 19): mid['B'], (24, 19): mid['L2'],
             (13, 15): mid['R1'], (15, 15): mid['R2'],
             (2, 14): mid['B'], (4, 14): mid['T'],
             (26, 14): mid['L1'], (24, 14): mid['C']}
    for x, y in warps:
        g[y][x] = 'P'
    trainers_at(g, ((3, 21), (25, 21), (14, 17), (25, 16)))
    corners(g)
    return out(g, warps=warps)


def icirrus():
    """Brycen: crumbling ice; step on every tile once to cross each field (twice and it gives way)."""
    g = frame(top=[18], bottom=[14])
    paint(g, 1, 11, W - 2, 23, '#')
    paint(g, 8, 20, 17, 23, '~')
    g[19][8] = '!'
    paint(g, 2, 17, 26, 18, '.')
    paint(g, 12, 12, 18, 16, '~')
    g[17][12] = '.'
    g[11][18] = '!'
    for x, y in ICIRRUS_HOLES:
        g[y][x] = 'k'
    trainers_at(g, ((4, 18), (24, 18), (22, 17), (6, 17)))
    corners(g)
    return out(g)


# blocks of ice in the fields: picked (random, seed 5) from the pairs that leave each field crossable
ICIRRUS_HOLES = [(11, 22), (15, 21), (14, 15), (15, 13)]


def opelucid():
    """Drayden: dragon-head bridges between the islands over the pit; every switch swings them all."""
    g = frame(top=[14], bottom=[14])
    paint(g, 1, 11, W - 2, 23, 'o')
    for x0, y0, x1, y1 in ((12, 22, 16, 23), (3, 19, 7, 22), (21, 19, 25, 22), (12, 15, 16, 17), (3, 11, 7, 13),
                           (21, 11, 25, 13), (12, 11, 16, 12)):
        paint(g, x0, y0, x1, y1, '.')
    paint(g, 14, 18, 14, 21, 'b')
    paint(g, 8, 22, 11, 22, 'B')
    paint(g, 17, 22, 20, 22, 'b')
    paint(g, 5, 14, 5, 18, 'b')
    paint(g, 23, 14, 23, 18, 'B')
    paint(g, 14, 13, 14, 14, 'B')
    paint(g, 8, 12, 11, 12, 'B')
    paint(g, 17, 12, 20, 12, 'b')
    put(g, [(3, 19), (25, 19), (12, 16), (3, 11), (25, 11)], 'l')
    trainers_at(g, ((6, 22), (24, 22), (4, 13), (24, 13)))
    corners(g)
    return out(g)


def humilau():
    """Marlon: platforms in the sea, and currents between them that carry you along."""
    g = frame(top=[14], bottom=[14])
    paint(g, 1, 11, W - 2, 23, 'o')
    for x0, y0, x1, y1 in ((12, 22, 16, 23), (2, 17, 5, 19), (23, 17, 26, 19), (10, 14, 18, 15), (12, 11, 16, 12)):
        paint(g, x0, y0, x1, y1, '.')
    track(g, [(11, 22), (4, 22), (4, 20)])
    track(g, [(17, 22), (24, 22), (24, 20)])
    track(g, [(3, 16), (3, 14), (9, 14)])
    track(g, [(25, 16), (25, 12), (17, 12)])
    track(g, [(14, 16), (14, 21)])
    trainers_at(g, ((2, 17), (26, 17), (11, 15), (16, 11)))
    corners(g)
    return out(g)
