#!/usr/bin/env python3
"""Builds the gyms of Johto (docs/gyms.md): each gym's own underground hall with its puzzle, trainers
and leader, reached from the gym building in town.

    scripts/mapper/build_gyms.py [--map mapper/map/dev.otbm] [--dry-run] [--only KEY]

Each town's gym building had a placeholder warp (into the Viridian Gym's street); it now leads into
the gym's hall, built on floor 9 in the empty east of the map (x 4700 and on, y 1340), and the hall's
exit warp leads back to the building. The halls are drawn from the plans below and keep the Kanto
gyms' look: a room of the type's style, the battle field copied from the Viridian Gym (read, not
changed: Kanto isn't touched) with the leader at its far end, and gym trainers along the way whom
the leader names before battling.

Also writes, each time:
  - core/server/data/lib/ps/config/gyms.lua: the gyms (where they are, their puzzles' tiles), the
    trainers and the leaders (teams, levels, storages 50000 + 2n) for npc/scripts/npcbattle_gym.lua
    and lib/ps/systems/109-gymPuzzles.lua;
  - core/server/data/npc/<name>.xml for every trainer and leader;
  - their places in mapper/map/map-spawn.xml (the old ones in the halls are dropped first).
Run scripts/mapper/publish.py afterwards.

Plan tiles (one character a tile, rows north to south):
  '#' wall   '.' floor   ',' the second floor (a carpet, grass)   ' ' solid earth
  'E' where players arrive   'X' the warp back out   'A' the battle field's north-west corner (11x8)
  '1'-'9' the gym's trainers, in order   'o' a pit
  'b' / 'B' bridges over the pits: the 'b' ones are down at first, a lever swaps them with the 'B' ones
  'l' that lever   'z' a lever that puts the boulders back and empties the filled lava
  'p' a tile that drops you back to the entrance (the hidden path's edge)
  'i' ice you slide on   'k' a block of ice   'r' a boulder you push (Use it from beside it)
  'w' lava a boulder fills   'W' lava   'h' a hedge
  'U' / 'D' a lift up (to the tile north of it, a floor up) / down (to the tile south, a floor down)
  'g' a girder (on an upper floor)   'x' a cracked girder that drops you to the floor below
  'G' a barrier its trainer opens ('gates')   'P' a warp pad ('warps')
  '[' / ']' barriers the levers switch: the '[' ones up at first, the ']' ones down
  '^' '>' 'V' '<' arrow panels: they carry you on north, east, south, west
  '~' thin ice (one step a tile)   '!' the way off a field of thin ice, open once it's all cracked
  any other letter: that gym's decoration (DECOR), on the floor
"""
import argparse
import collections
import os
import random
import re
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
import gym_halls  # noqa: E402
import gym_data  # noqa: E402

DATA = os.path.join(ROOT, 'core', 'server', 'data')
CONFIG = os.path.join(DATA, 'lib', 'ps', 'config', 'gyms.lua')
NPC_DIR = os.path.join(DATA, 'npc')
SCRIPT = 'npcbattle_gym.lua'

Z = 9
ORIGIN = (4720, 1340)       # the first hall's corner; the next ones follow to the east
STEP = 45
MARGIN = 2                  # earth round a hall
STORAGE = 50000             # storages 50000 + 2n (last battle) and 50001 + 2n (level)

# The battle field: the Viridian Gym's (x 3249-3259, y 560-567, floor 5), its leader at (2, 3) from the corner
ARENA_SRC = (3249, 560, 5)
ARENA_SIZE = (11, 8)
ARENA_LEADER = (2, 3)
ARENA_SKIP = {9146, 1111, 1112, 1113, 1115, 6839, 6840, 7027, 7028}   # its floor and walls

TELEPORT = 17440
PIT = 20032                 # the pits' black floor: a step onto it drops you back to the entrance
EARTH = 101
PLANK = 9224
LEVER = 1945
LEVER_AID, RESET_AID = 46010, 46011
FALL_AID = 46020
ICE, ICE_AID = 6967, 46030
ICE_BLOCK = 18741
BOULDER, BOULDER_AID = 23443, 46040
LAVA, LAVA_AID = 598, 46041
HEDGE = 23539
LIFT, LIFT_UP_AID, LIFT_DOWN_AID = 446, 46001, 46002
CRACKED, CRACKED_AID = 9231, 46000
GATE, GATE_AID = 1491, 46050          # an energy field: lets you through once its trainer is beaten
BARRIER, BARRIER_AID = 1497, 46051    # a barrier the levers switch, an electric wall (a gym's own: 'barrier')
ARROWS, ARROW_AID = {'^': 34945, '>': 34946, 'V': 34947, '<': 34948}, 46060   # arrow panels, N E S W
ARROW_DIRS = '^>V<'
THIN, THIN_AID, THIN_GATE_AID = 6683, 46070, 46071   # thin ice, and the way off a field of it
PAD = 5023                            # a warp pad (a teleport, so the map's destination does it)

# walls: horizontal, vertical, corner (walls north and west of it), pole (walls east and south)
WALLS = {
    'marble': (1112, 1111, 1115, 1113),
    'wood': (6840, 6839, 6843, 6841),
    'stone': (1050, 1049, 1053, 1051),
    'iron': (9210, 9208, 9215, 9213),
    'frozen': (6740, 6739, 6743, 6741),
}


def grid(w, h):
    """A plan w x h: walls round floor."""
    return [['#'] * w] + [['#'] + ['.'] * (w - 2) + ['#'] for _ in range(h - 2)] + [['#'] * w]


def paint(g, x0, y0, x1, y1, ch):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            g[y][x] = ch


def put(g, cells, ch):
    for x, y in cells:
        g[y][x] = ch


def rows(g):
    return [''.join(r) for r in g]


# ---- the plans --------------------------------------------------------------------------------

def hive():
    """Azalea, the Hive Gym: islands in a pit, joined by plank bridges that two sets of levers swap
    (the Spinarak carts' tracks of HeartGold and SoulSilver)."""
    g = grid(29, 29)
    paint(g, 1, 11, 27, 22, 'o')
    paint(g, 12, 11, 16, 12, '.')       # P4, by the hall
    paint(g, 3, 15, 8, 18, '.')         # P2
    paint(g, 20, 15, 25, 18, '.')       # P3
    paint(g, 11, 17, 17, 20, '.')       # P1
    paint(g, 13, 21, 15, 22, '.')       # from the entrance up to P1
    put(g, [(9, 18), (10, 18)], 'B')                                  # P1 - P2
    put(g, [(18, 18), (19, 18)], 'b')                                 # P1 - P3
    put(g, [(5, 12), (5, 13), (5, 14)] + [(x, 12) for x in range(6, 12)], 'b')     # P2 - P4
    put(g, [(23, 12), (23, 13), (23, 14)] + [(x, 12) for x in range(17, 23)], 'B')  # P3 - P4
    put(g, [(17, 20), (3, 15), (25, 15), (16, 11)], 'l')
    g[20][11], g[18][3], g[18][25], g[11][12] = '1', '2', '3', '4'
    g[7][4], g[7][24] = '5', '6'
    g[1][9] = 'A'
    # the hall: grass by the walls, honey trees and cobwebs
    for x in (2, 6, 22, 26):
        g[2][x] = 't'
    for x, y in ((1, 9), (27, 9), (1, 23), (27, 23), (1, 27), (27, 27)):
        g[y][x] = 'c'
    paint(g, 1, 23, 27, 27, ',')
    paint(g, 11, 23, 17, 27, '.')
    g[27][14], g[27][13] = 'E', 'X'
    for x in (4, 8, 20, 24):
        g[25][x] = 'y'
    return {0: rows(g)}


def plain():
    """Goldenrod, the Plain Gym: a hedge maze in the shape of a Clefairy's head (its ears up top),
    the trainers waiting in its dead ends."""
    W, H = 31, 33
    g = grid(W, H)
    g[1][10] = 'A'
    # the maze's cells sit on odd (x, y) from (3, 13) to (27, 27); hedges in between
    x0, y0, x1, y1 = 3, 13, 27, 27
    paint(g, 1, 11, W - 2, 29, 'h')
    # the head: round off its lower corners, the ears up top
    cells = [(x, y) for y in range(y0, y1 + 1, 2) for x in range(x0, x1 + 1, 2)]
    shape = set()
    for x, y in cells:
        dx, dy = (x - 15) / 13.5, (y - 21) / 8.5
        ear = y <= 15 and (abs(x - 7) <= 2 or abs(x - 23) <= 2)
        if dx * dx + dy * dy <= 1.0 or ear:
            shape.add((x, y))
    rng = random.Random(7)
    start, goal = (15, 27), (15, 13)
    seen, stack = {start}, [start]
    for c in shape:
        g[c[1]][c[0]] = '.'
    while stack:
        x, y = stack[-1]
        nxt = [(x + dx, y + dy) for dx, dy in ((2, 0), (-2, 0), (0, 2), (0, -2)) if (x + dx, y + dy) in shape and (x + dx, y + dy) not in seen]
        if not nxt:
            stack.pop()
            continue
        n = rng.choice(nxt)
        g[(y + n[1]) // 2][(x + n[0]) // 2] = '.'
        seen.add(n)
        stack.append(n)
    assert seen == shape
    g[12][15] = g[11][15] = '.'                       # out at the top, into the hall
    g[28][15] = g[29][15] = '.'                       # in at the bottom
    # trainers in the dead ends farthest from the way through
    def nbrs(c):
        x, y = c
        return [(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)) if g[y + dy][x + dx] in '.']
    dist, q = {(15, 29): 0}, collections.deque([(15, 29)])
    while q:
        c = q.popleft()
        for n in nbrs(c):
            if n not in dist:
                dist[n] = dist[c] + 1
                q.append(n)
    path, c = set(), (15, 11)
    while c != (15, 29):
        path.add(c)
        c = min(nbrs(c), key=lambda n: dist.get(n, 1 << 30))
    ends = sorted((c for c in dist if len(nbrs(c)) == 1 and c not in path and c[1] >= 13), key=lambda c: -dist[c])
    picked = []
    for c in ends:
        if all(abs(c[0] - p[0]) + abs(c[1] - p[1]) > 8 for p in picked):
            picked.append(c)
        if len(picked) == 4:
            break
    for i, (x, y) in enumerate(picked):
        g[y][x] = str(i + 1)
    g[6][4], g[6][26] = '5', '6'
    paint(g, 1, 30, W - 2, 31, ',')
    g[31][15], g[31][14] = 'E', 'X'
    g[30][15] = '.'
    for x in (3, 9, 21, 27):
        g[30][x] = 'f'
    for x in (2, 28):
        g[2][x] = 'm'
    return {0: rows(g)}


def fog():
    """Ecruteak, the Fog Gym: a dark floor over a pit, and only one way across it that you can't
    see; a wrong step drops you back at the entrance."""
    W, H = 29, 28
    g = grid(W, H)
    g[1][9] = 'A'
    paint(g, 1, 10, W - 2, 23, 'p')
    way = [(14, 23), (14, 21), (5, 21), (5, 18), (21, 18), (21, 15), (11, 15), (11, 12), (24, 12), (24, 10)]
    for (ax, ay), (bx, by) in zip(way, way[1:]):
        for x in range(min(ax, bx), max(ax, bx) + 1):
            for y in range(min(ay, by), max(ay, by) + 1):
                g[y][x] = '.'
    # the mediums, each on a step beside the way
    for i, (x, y) in enumerate(((9, 22), (4, 19), (17, 19), (15, 14), (20, 11))):
        g[y][x] = str(i + 1)
    paint(g, 1, 24, W - 2, 26, ',')
    g[26][14], g[26][13] = 'E', 'X'
    for x in (2, 6, 22, 26):
        g[24][x] = 'q'
    for x in (2, 26):
        g[2][x], g[8][x] = 'c', 'c'
    return {0: rows(g)}


def storm():
    """Cianwood, the Storm Gym: a dojo split by three walls, each with boulders in its gaps; only one
    boulder in each wall can be pushed through."""
    W, H = 27, 30
    g = grid(W, H)
    g[1][8] = 'A'
    paint(g, 1, 10, W - 2, 10, '#')
    for wy in (10, 16, 22):
        paint(g, 1, wy, W - 2, wy, '#')
    # gaps with boulders: (x, the one that moves) for each wall; a pillar behind the others
    for wy, gaps, free in ((22, (6, 13, 20), 20), (16, (4, 11, 18, 22), 4), (10, (7, 13, 19), 13)):
        for x in gaps:
            g[wy][x] = 'r'
            if x != free:
                g[wy - 1][x] = 's'          # a boulder that doesn't move, so the one in front can't either
    g[20][3], g[18][23], g[14][21], g[12][5], g[13][16] = '1', '2', '3', '4', '5'
    paint(g, 1, 23, W - 2, 28, ',')
    g[28][13], g[28][12] = 'E', 'X'
    g[28][15] = 'z'
    for x in (2, 24):
        g[24][x] = 'u'
    for x in (1, 25):
        g[3][x], g[7][x] = 'v', 'v'
    return {0: rows(g)}


def mineral():
    """Olivine, the Mineral Gym: a steel works; a lift up to the girders, some cracked, that lead
    to the battle field on the floor above."""
    W, H = 29, 30
    lower = grid(W, H)
    upper = [[' '] * W for _ in range(H)]
    paint(upper, 0, 0, W - 1, 10, '#')
    paint(upper, 1, 1, W - 2, 10, '.')
    upper[1][9] = 'A'
    # below: the works, trainers among the machines, and the lift
    g = lower
    paint(g, 1, 23, W - 2, 28, ',')
    g[28][14], g[28][13] = 'E', 'X'
    g[20][14] = 'U'                            # up to (14, 19)
    for x in (4, 9, 19, 24):
        g[14][x], g[6][x] = 'm', 'm'
    g[22][5], g[17][22], g[12][7], g[9][20] = '1', '2', '3', '4'
    # above: girders two wide from the lift to the field, cracked here and there on one side or the other
    u = upper
    way = [(14, 19), (14, 17), (5, 17), (5, 13), (22, 13), (22, 11)]
    for (ax, ay), (bx, by) in zip(way, way[1:]):
        for x in range(min(ax, bx), max(ax, bx) + 2):
            for y in range(min(ay, by), max(ay, by) + 2):
                u[y][x] = 'g'
    for x, y in ((14, 18), (11, 17), (8, 18), (5, 15), (6, 13), (10, 14), (13, 13), (17, 14), (20, 13), (23, 12)):
        u[y][x] = 'x'
    u[19][14] = u[19][15] = 'g'
    u[18][16] = 'D'                            # back down, to (16, 19) below
    u[8][3], u[8][25] = '5', '6'
    return {0: rows(lower), -1: rows(upper)}


def glacier():
    """Mahogany, the Glacier Gym: an ice floor you slide across until a block, a wall or a trainer
    stops you, between one gap in from the entrance and one gap out to the hall; the trainers stand
    by the patches of snow you can stop on. (The blocks were picked by a search for the longest
    shortest way across, 21 moves; check_ice() checks it can still be crossed.)"""
    W, H = 29, 30
    g = grid(W, H)
    g[1][9] = 'A'
    paint(g, 1, 11, W - 2, 24, 'i')
    paint(g, 1, 10, W - 2, 10, '#')
    paint(g, 1, 25, W - 2, 25, '#')
    g[10][24] = g[25][14] = '.'
    put(g, [(1, 15), (1, 24), (3, 16), (4, 12), (4, 21), (5, 15), (8, 17), (8, 18), (9, 14), (11, 23), (14, 14),
            (14, 19), (16, 23), (17, 13), (17, 21), (19, 16), (22, 17), (22, 19), (22, 24), (25, 22), (26, 14), (27, 19)], 'k')
    for i, (x, y) in enumerate(((3, 22), (25, 18), (8, 15), (21, 14))):
        g[y][x] = '.'
        g[y - 1][x] = str(i + 1)
    paint(g, 1, 26, W - 2, 28, ',')
    g[28][14], g[28][13] = 'E', 'X'
    g[5][3], g[5][25] = '5', '6'
    for x in (2, 26):
        g[2][x] = 'm'
    for x in (1, 27):
        g[27][x] = 'm'
    return {0: rows(g)}


def check_ice(plan):
    """The rest spots reachable from the entrance sliding on the ice: {(x, y): moves}."""
    g = plan

    def blocked(x, y):
        return g[y][x] in '#k ' or g[y][x].isdigit()
    start = next((x, y) for y, r in enumerate(g) for x, c in enumerate(r) if c == 'E')
    dist, q = {start: 0}, collections.deque([start])
    while q:
        c = q.popleft()
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            x, y = c[0] + dx, c[1] + dy
            if blocked(x, y):
                continue
            while g[y][x] == 'i' and not blocked(x + dx, y + dy):
                x, y = x + dx, y + dy
            if (x, y) not in dist:
                dist[(x, y)] = dist[c] + 1
                q.append((x, y))
    return dist


def rising():
    """Blackthorn, the Rising Gym: rivers of lava across the hall; push a boulder into the gap in
    each to cross (the lever by the entrance puts them all back)."""
    W, H = 27, 31
    g = grid(W, H)
    g[1][8] = 'A'
    for ry in (23, 17, 11):
        paint(g, 1, ry, W - 2, ry, 'W')
    paint(g, 1, 12, W - 2, 12, 'W')
    # river 1: a boulder straight below the gap
    g[23][13] = 'w'
    # river 2: the gap to the east, its boulder off to the west of it
    g[17][19] = 'w'
    g[19][17] = 'r'
    g[20][9] = 'r'
    # river 3, two wide: a boulder under the gap, and a second one off to its west
    g[12][7] = g[11][7] = 'w'
    g[14][7] = 'r'
    g[15][6] = 'r'
    g[21][4], g[19][23], g[14][20], g[14][3] = '1', '2', '3', '4'
    paint(g, 1, 24, W - 2, 29, ',')
    g[25][13] = 'r'
    g[29][13], g[29][12] = 'E', 'X'
    g[29][15] = 'z'
    for x in (1, 25):
        g[3][x], g[8][x] = 'd', 'd'
    for x in (3, 23):
        g[25][x] = 'f'
    g[9][4], g[9][22] = '5', '6'
    return {0: rows(g)}




# ---- the gyms -------------------------------------------------------------------------------------
# Each gym: its town, its building's placeholder warps (on its floor and the one above), the plan and
# its style (walls, floor, the second floor, decorations), the leader and the trainers (name, level,
# team). The leaders' teams are six fully evolved Pokemon of the type, their levels rising through
# Johto as Kanto's do; the trainers come a little below.
GYMS = [
    {'key': 'bugsy', 'town': 'Azalea', 'name': 'Azalea Town Gym', 'plan': hive, 'walls': 'wood', 'floor': 405, 'floor2': 31133,
     'decor': {'t': [4016], 'c': [7538], 'y': [2767]},
     'doors': [(2355, 1049, 7), (2361, 1053, 5)],
     'leader': {'name': 'Bugsy', 'badge': 'HIVE', 'element': 'BUG', 'level': 35, 'look': (630, 82, 79, 82, 114),
                'team': ['Scizor', 'Heracross', 'Pinsir', 'Ariados', 'Yanmega', 'Vespiquen'],
                'title': 'The Walking Bug Pokemon Encyclopedia',
                'greet': "I'm Bugsy! I never lose when it comes to bug Pokemon. My research is going to make me the authority on bug Pokemon!",
                'intro': "My research says my bugs will win. Let me show you what I've learned!",
                'victory': "Whoa, amazing! You're an expert on Pokemon! Here, take the Hive Badge."},
     'trainers': [('Al Tanaka', 30, ['Beedrill', 'Butterfree', 'Ledian']), ('Benny Marsh', 30, ['Ariados', 'Venomoth', 'Parasect']),
                  ('Josh Pell', 31, ['Scyther', 'Yanmega', 'Forretress']), ('Amy Quill', 31, ['Ledian', 'Ariados', 'Kricketune']),
                  ('May Quill', 32, ['Butterfree', 'Vespiquen', 'Wormadam']), ('Wade Linton', 32, ['Pinsir', 'Heracross', 'Scyther'])]},
    {'key': 'whitney', 'town': 'Goldenrod', 'name': 'Goldenrod City Gym', 'plan': plain, 'walls': 'marble', 'floor': 11842, 'floor2': 31129,
     'decor': {'f': [2767], 'm': [1515]},
     'doors': [(2302, 718, 7), (2308, 722, 5)],
     'leader': {'name': 'Whitney', 'badge': 'PLAIN', 'element': 'NORMAL', 'level': 45, 'look': (612, 94, 86, 94, 114),
                'team': ['Miltank', 'Wigglytuff', 'Ursaring', 'Tauros', 'Ambipom', 'Blissey'],
                'title': 'The Incredibly Pretty Girl',
                'greet': "Hi! I'm Whitney! Everyone was into Pokemon, so I got into it too! Pokemon are super-cute!",
                'intro': "You want to battle? I'm warning you, I'm good!",
                'victory': "Waaah! ...Sniff... Fine, here's the Plain Badge. You were really good..."},
     'trainers': [('Carrie Bell', 40, ['Wigglytuff', 'Furret', 'Clefable']), ('Bridget Hale', 40, ['Raticate', 'Persian', 'Kangaskhan']),
                  ('Victoria Rhee', 41, ['Ursaring', 'Dunsparce', 'Stantler']), ('Samantha Vance', 41, ['Tauros', 'Girafarig', 'Lopunny']),
                  ('Ruth Abner', 42, ['Miltank', 'Chansey', 'Ambipom']), ('Lola Pryor', 42, ['Snorlax', 'Porygon2', 'Bibarel'])]},
    {'key': 'morty', 'town': 'Ecruteak', 'name': 'Ecruteak City Gym', 'plan': fog, 'walls': 'stone', 'floor': 14734, 'floor2': 407,
     'decor': {'q': [1406], 'c': [2041]},
     'doors': [(2338, 399, 7), (2344, 403, 5)],
     'leader': {'name': 'Morty', 'badge': 'FOG', 'element': 'GHOST', 'level': 55, 'look': (630, 79, 0, 113, 114),
                'team': ['Gengar', 'Mismagius', 'Dusknoir', 'Drifblim', 'Spiritomb', 'Banette'],
                'title': 'The Mystic Seer of the Future',
                'greet': "Good of you to have come. Here in Ecruteak, Pokemon have been revered. It's said that a rainbow-hued Pokemon will come down to appear before a truly powerful Trainer.",
                'intro': "I've trained here so I can see that legendary Pokemon. Now, I'll see what you're made of!",
                'victory': "I'm not good enough yet... All right, this badge is yours. The Fog Badge."},
     'trainers': [('Martha Greer', 50, ['Haunter', 'Misdreavus', 'Banette']), ('Grace Doyle', 50, ['Gengar', 'Dusclops', 'Shuppet']),
                  ('Jeffrey Lamb', 51, ['Mismagius', 'Sableye', 'Haunter']), ('Ping Lowe', 51, ['Drifblim', 'Duskull', 'Gengar']),
                  ('Edith Rowan', 52, ['Spiritomb', 'Banette', 'Froslass'])]},
    {'key': 'chuck', 'town': 'Cianwood', 'name': 'Cianwood City Gym', 'plan': storm, 'walls': 'wood', 'floor': 405, 'floor2': 446,
     'decor': {'s': [BOULDER], 'u': [5402], 'v': [1435]},
     'doors': [(1931, 665, 7), (1937, 669, 5)],
     'leader': {'name': 'Chuck', 'badge': 'STORM', 'element': 'FIGHTING', 'level': 60, 'look': (633, 0, 79, 0, 114),
                'team': ['Poliwrath', 'Hitmontop', 'Hitmonlee', 'Hitmonchan', 'Machamp', 'Lucario'],
                'title': 'His Roaring Fists Do the Talking',
                'greet': "WAHAHAH! So you've come this far! Let me tell you, I'm tough! My Pokemon will crush stones and shatter bones!",
                'intro': "Watch this! Urggh! ...Oooarrgh! There! Scared now, are you?",
                'victory': "Wha? Huh? I lost? How about that! You're worthy of the Storm Badge!"},
     'trainers': [('Yoshi Kane', 55, ['Hitmonlee', 'Machoke', 'Primeape']), ('Lao Fenn', 55, ['Hitmonchan', 'Medicham', 'Poliwrath']),
                  ('Nob Garret', 56, ['Machamp', 'Hariyama', 'Hitmontop']), ('Lung Waller', 56, ['Primeape', 'Breloom', 'Machamp']),
                  ('Kiyo Brand', 57, ['Hitmontop', 'Lucario', 'Hariyama'])]},
    {'key': 'jasmine', 'town': 'Olivine', 'name': 'Olivine City Gym', 'plan': mineral, 'walls': 'iron', 'floor': 9192, 'floor2': 3169,
     'girder': 9203, 'decor': {'m': [9084]},
     'doors': [(2146, 489, 7), (2152, 493, 5)],
     'leader': {'name': 'Jasmine', 'badge': 'MINERAL', 'element': 'STEEL', 'level': 65, 'look': (612, 0, 87, 0, 114),
                'team': ['Steelix', 'Magnezone', 'Skarmory', 'Forretress', 'Scizor', 'Bronzong'],
                'title': 'The Steel-Clad Defense Girl',
                'greet': "...Thank you for your help at the Lighthouse... Um... I am the Gym Leader. I use the steel type.",
                'intro': "...Um... May I begin?",
                'victory': "...Well done... That was a great battle. Here, the Mineral Badge."},
     'trainers': [('Preston Coil', 60, ['Magneton', 'Skarmory', 'Steelix']), ('Gwen Harlow', 60, ['Bronzong', 'Mawile', 'Forretress']),
                  ('Dale Fenwick', 61, ['Aggron', 'Magnezone', 'Scizor']), ('Ivy Stroud', 61, ['Skarmory', 'Lairon', 'Bronzor']),
                  ('Rocco Vail', 62, ['Steelix', 'Aggron', 'Magnezone']), ('Tess Moran', 62, ['Scizor', 'Bronzong', 'Skarmory'])]},
    {'key': 'pryce', 'town': 'Mahogany', 'name': 'Mahogany Town Gym', 'plan': glacier, 'walls': 'frozen', 'floor': 457, 'floor2': 457,
     'decor': {'m': [18742]},
     'doors': [(2559, 365, 7), (2565, 369, 5)],
     'leader': {'name': 'Pryce', 'badge': 'GLACIER', 'element': 'ICE', 'level': 75, 'look': (633, 0, 86, 0, 114),
                'team': ['Mamoswine', 'Dewgong', 'Cloyster', 'Lapras', 'Weavile', 'Walrein'],
                'title': 'The Teacher of Winter\'s Harshness',
                'greet': "Pokemon have many experiences in their lives, just as we do. I, too, have seen and suffered much in my life.",
                'intro': "Since I am your elder, let me show you what I mean.",
                'victory': "Ah, I am impressed by your prowess. With your strong will, you will overcome all life's obstacles. You are worthy of the Glacier Badge!"},
     'trainers': [('Roxanne Frost', 70, ['Dewgong', 'Jynx', 'Glalie']), ('Clark Winters', 70, ['Piloswine', 'Sneasel', 'Sealeo']),
                  ('Shaun Ridley', 71, ['Cloyster', 'Lapras', 'Delibird']), ('Bill Haskins', 71, ['Walrein', 'Glalie', 'Weavile']),
                  ('Diana Snow', 72, ['Froslass', 'Glaceon', 'Jynx']), ('Ricky Holt', 72, ['Mamoswine', 'Cloyster', 'Dewgong'])]},
    {'key': 'clair', 'town': 'Blackthorn', 'name': 'Blackthorn City Gym', 'plan': rising, 'walls': 'stone', 'floor': 3173, 'floor2': 3154,
     'decor': {'d': [11123], 'f': [1435]},
     'doors': [(2747, 377, 7), (2753, 381, 5)],
     'leader': {'name': 'Clair', 'badge': 'RISING', 'element': 'DRAGON', 'level': 80, 'look': (612, 0, 87, 87, 114),
                'team': ['Kingdra', 'Dragonite', 'Garchomp', 'Salamence', 'Flygon', 'Altaria'],
                'title': 'The Blessed User of Dragon Pokemon',
                'greet': "I am Clair. The world's best dragon master. I can hold my own against even the Pokemon League's Elite Four.",
                'intro': "Do you still want to take me on? ...Fine. Let's do it! As a Gym Leader, I will use my full power against any opponent!",
                'victory': "I lost? I don't believe it... Fine. Here's the Rising Badge. You've earned it."},
     'trainers': [('Paulo Draven', 75, ['Dragonair', 'Seadra', 'Shelgon']), ('Lola Wyrm', 75, ['Altaria', 'Gabite', 'Flygon']),
                  ('Cody Blaise', 76, ['Kingdra', 'Dragonair', 'Salamence']), ('Fran Ashby', 76, ['Garchomp', 'Altaria', 'Gyarados']),
                  ('Mike Tarrow', 77, ['Dragonite', 'Flygon', 'Kingdra']), ('Erin Scale', 77, ['Salamence', 'Garchomp', 'Dragonite'])]},
]
# Falkner's gym in Violet (built by build_johto.py) gets its badge too: npc/scripts/npcbattle_falkner.lua.
ELEMENTS = {'BUG': 'ELEMENT_BUG', 'NORMAL': 'ELEMENT_NORMAL', 'GHOST': 'ELEMENT_GHOST', 'FIGHTING': 'ELEMENT_FIGHT',
            'STEEL': 'ELEMENT_STEEL', 'ICE': 'ELEMENT_ICE', 'DRAGON': 'ELEMENT_DRAGON'}


def wall_item(walls, g, x, y):
    h, v, corner, pole = walls

    def wall(dx, dy):
        yy, xx = y + dy, x + dx
        return 0 <= yy < len(g) and 0 <= xx < len(g[yy]) and g[yy][xx] == '#'
    n, s, w, e = wall(0, -1), wall(0, 1), wall(-1, 0), wall(1, 0)
    if n and w:
        return corner
    if n and s:
        return v
    if w and e:
        return h
    if e and s:
        return pole
    if w and s:
        return h
    if n or s:
        return v
    if w or e:
        return h
    return pole


def tele_node(sid, dest):
    props = struct.pack('<H', sid) + bytes([pvmap.A_TELE_DEST]) + struct.pack('<HHB', *dest)
    return bytes([pvmap.START, pvmap.ITEM]) + pvmap.escape(props) + bytes([pvmap.END])


def arena_stamp(data):
    x0, y0, z = ARENA_SRC
    src = johto_edit.read_boxes(data, {0: (x0, y0, x0 + ARENA_SIZE[0] - 1, y0 + ARENA_SIZE[1] - 1)})[0]
    out = {}
    for (x, y, zz), t in src.items():
        if zz != z:
            continue
        keep = [i for i in pvmap.split_items(t.children)
                if struct.unpack_from('<H', pvmap.unescape(i[2:6]), 0)[0] not in ARENA_SKIP]
        out[(x - x0, y - y0)] = b''.join(keep)
    return out


def build_gym(gym, origin, arena, out):
    """Draws a gym's plan at origin into out {(x, y, z): RawTile}; returns what the config needs."""
    made = gym['plan']()
    plans = {k: v for k, v in made.items() if isinstance(k, int)}
    if gym.get('region'):
        gym_halls.check(gym['key'], made, ''.join(gym['decor']))
    warps = dict(made.get('warps', ()))
    gates = dict(made.get('gates', ()))
    walls = WALLS[gym['walls']]
    pit, bridge = gym.get('pit', PIT), gym.get('bridge', PLANK)
    floor, floor2 = gym['floor'], gym['floor2']
    ox, oy = origin
    info = {'trainers': {}, 'bridges': ([], []), 'levers': [], 'boulders': [], 'lavas': [], 'falls': 0, 'ice': 0,
            'gates': [], 'warps': 0, 'barriers': ([], []), 'thin': []}
    pending_warps = []
    for dz, plan in plans.items():
        z = Z + dz
        g = [list(r) for r in plan]
        h, w = len(g), max(len(r) for r in g)
        if dz == 0:
            for y in range(-MARGIN, h + MARGIN):
                for x in range(-MARGIN, w + MARGIN):
                    if not (0 <= y < h and 0 <= x < len(g[y])) or g[y][x] == ' ':
                        out[(ox + x, oy + y, z)] = pvmap.RawTile(0, 0, EARTH)
        for y, row in enumerate(g):
            for x, ch in enumerate(row):
                pos = (ox + x, oy + y, z)
                ground, items = floor, b''
                if ch == ' ':
                    continue
                if ch not in '.#,' and dz == 0:
                    # a special tile takes the floor most of its neighbours have
                    near = [g[y + dy][x + dx] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))
                            if 0 <= y + dy < h and 0 <= x + dx < len(g[y + dy])]
                    if near.count(',') >= 2:
                        ground = floor2
                if ch == '#':
                    items = pvmap.item_node(wall_item(walls, g, x, y))
                elif ch == ',':
                    ground = floor2
                elif ch == 'E':
                    info['start'] = pos
                elif ch == 'X':
                    info['exit'] = pos
                elif ch == 'A':
                    info['arena'] = pos
                elif ch.isdigit():
                    info['trainers'][int(ch)] = pos
                elif ch == 'o':
                    ground, items = None, pvmap.item_node(pit, FALL_AID)
                elif ch in 'bB':
                    ground, items = None, pvmap.item_node(bridge if ch == 'b' else pit, FALL_AID)
                    info['bridges'][ch == 'B'].append(pos)
                elif ch in 'lz':
                    items = pvmap.item_node(LEVER, LEVER_AID if ch == 'l' else RESET_AID)
                    info['levers'].append(pos)
                elif ch == 'p':
                    ground, items = None, pvmap.item_node(floor, FALL_AID)
                    info['falls'] += 1
                elif ch == 'i':
                    ground, items = None, pvmap.item_node(ICE, ICE_AID)
                    info['ice'] += 1
                elif ch == 'k':
                    ground, items = ICE, pvmap.item_node(ICE_BLOCK)
                elif ch == 'r':
                    items = pvmap.item_node(BOULDER, BOULDER_AID)
                    info['boulders'].append(pos)
                elif ch == 'w':
                    ground, items = None, pvmap.item_node(gym.get('sink', LAVA), LAVA_AID)
                    info['lavas'].append(pos)
                elif ch in '[]':
                    ground, items = None, pvmap.item_node(floor, BARRIER_AID)
                    if ch == '[':
                        items += pvmap.item_node(gym.get('barrier', BARRIER))
                    info['barriers'][ch == ']'].append(pos)
                elif ch in ARROWS:
                    ground = gym.get('arrow_ground', ground)
                    items = pvmap.item_node(ARROWS[ch], ARROW_AID + ARROW_DIRS.index(ch))
                elif ch == '~':
                    ground, items = None, pvmap.item_node(gym.get('thin', THIN), THIN_AID)
                elif ch == '!':
                    ground, items = None, pvmap.item_node(floor, THIN_GATE_AID)
                    info['thin'].append((pos, thin_field(g, x, y)))
                elif ch == 'W':
                    ground = LAVA
                elif ch == 'h':
                    items = pvmap.item_node(gym.get('hedge', HEDGE))
                elif ch == 'G':
                    items = pvmap.item_node(GATE, GATE_AID)
                    info['gates'].append((pos, gates[(x, y)]))
                elif ch == 'P':
                    pending_warps.append((pos, warps[(x, y)]))
                    info['warps'] += 1
                elif ch in 'UD':
                    ground, items = None, pvmap.item_node(LIFT, LIFT_UP_AID if ch == 'U' else LIFT_DOWN_AID)
                elif ch == 'g':
                    ground = gym.get('girder', floor)
                elif ch == 'x':
                    ground, items = None, pvmap.item_node(CRACKED, CRACKED_AID)
                elif ch in gym['decor']:
                    items = b''.join(pvmap.item_node(BOULDER if i == 'BOULDER' else i) for i in gym['decor'][ch])
                elif ch != '.':
                    raise ValueError('%s: unknown plan tile %r' % (gym['key'], ch))
                out[pos] = pvmap.RawTile(0, 0, ground, items)
    ax, ay, az = info['arena']
    for (dx, dy), items in arena.items():
        t = out[(ax + dx, ay + dy, az)]
        assert t.children == b'', '%s: the battle field covers %s' % (gym['key'], (ax + dx, ay + dy, az))
        out[(ax + dx, ay + dy, az)] = pvmap.RawTile(0, 0, t.ground, items)
    info['leader'] = (ax + ARENA_LEADER[0], ay + ARENA_LEADER[1], az)
    for pos, (dx_, dy_) in pending_warps:
        t = out[pos]
        out[pos] = pvmap.RawTile(0, 0, t.ground, tele_node(PAD, (ox + dx_, oy + dy_, Z)))
    sx, sy, sz = info['start']
    t = out[info['exit']]
    out[info['exit']] = pvmap.RawTile(0, 0, t.ground, tele_node(TELEPORT, gym['back']))
    if 'moves' in made:
        info['moves'] = made['moves']
    info['box'] = (ox, oy, ox + max(len(r) for p in plans.values() for r in p) - 1,
                   oy + max(len(p) for p in plans.values()) - 1, Z + min(plans), Z)
    n = len(gym['trainers'])
    assert sorted(info['trainers']) == list(range(1, n + 1)), '%s: the plan has trainers %s for %d names' % (
        gym['key'], sorted(info['trainers']), n)
    return info


def thin_field(g, x, y):
    """How many tiles of thin ice the field next to a way off it at (x, y) has."""
    seen, todo = set(), [(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
    while todo:
        cx, cy = todo.pop()
        if (cx, cy) in seen or not (0 <= cy < len(g) and 0 <= cx < len(g[cy])) or g[cy][cx] != '~':
            continue
        seen.add((cx, cy))
        todo += [(cx + dx, cy + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
    assert seen, 'a way off thin ice at %s with no thin ice by it' % ((x, y),)
    return len(seen)


def lua_pos(p):
    return '{x = %d, y = %d, z = %d}' % p


def lua_list(xs):
    return '{ ' + ', '.join('"%s"' % x for x in xs) + ' }'


def write_config(gyms):
    out = ['-- Generated by scripts/mapper/build_gyms.py; edit that, not this.',
           '-- The gyms of Johto, Hoenn, Sinnoh and Unova (docs/gyms.md): where each gym\'s hall is, its puzzle\'s tiles',
           '-- (lib/ps/systems/109-gymPuzzles.lua), its trainers and its leader (npc/scripts/npcbattle_gym.lua).',
           '-- Storages: 50000 + 2n is an NPC\'s last battle, 50001 + 2n the level its battle was won at.',
           'Gyms = {']
    trainers, leaders = [], []
    n = 0
    for gym in gyms:
        info = gym['info']
        b = info['bridges']
        out.append('    ["%s"] = {' % gym['name'])
        out.append('        key = "%s", town = "%s", leader = "%s",' % (gym['key'], gym['town'], gym['leader']['name']))
        out.append('        box = {x0 = %d, y0 = %d, x1 = %d, y1 = %d, z0 = %d, z1 = %d},' % info['box'])
        out.append('        start = %s, exit = %s,' % (lua_pos(info['start']), lua_pos(gym['back'])))
        for k, ps in (('bridgesA', b[0]), ('bridgesB', b[1]), ('boulders', info['boulders']), ('lavas', info['lavas'])):
            if ps:
                out.append('        %s = { %s },' % (k, ', '.join(lua_pos(p) for p in ps)))
        if gym.get('bridge') or gym.get('pit'):
            out.append('        bridge = %d, pit = %d,' % (gym.get('bridge', PLANK), gym.get('pit', PIT)))
        if gym.get('sink'):
            out.append('        sink = %d, filled = %d,' % (gym['sink'], gym.get('filled', gym['floor'])))
        ba = info['barriers']
        for k, ps in (('barriersA', ba[0]), ('barriersB', ba[1])):
            if ps:
                out.append('        %s = { %s },' % (k, ', '.join(lua_pos(p) for p in ps)))
        if ba[0] or ba[1]:
            out.append('        barrier = %d,' % gym.get('barrier', BARRIER))
        if info['thin']:
            out.append('        thinGates = { %s },' % ', '.join('{x = %d, y = %d, z = %d, tiles = %d}' % (p + (n,))
                                                          for p, n in info['thin']))
        if info['gates']:
            out.append('        gates = { %s },' % ', '.join('{x = %d, y = %d, z = %d, trainer = "%s"}'
                                                         % (p + (gym['trainers'][t - 1][0],)) for p, t in info['gates']))
        out.append('    },')
        names = []
        for i, (name, level, tm) in enumerate(gym['trainers']):
            trainers.append('    ["%s"] = { gym = "%s", level = %d, storage = %d, team = %s },'
                            % (name, gym['name'], level, STORAGE + 2 * n, lua_list(tm)))
            names.append(name)
            n += 1
        L = gym['leader']
        leaders.append('    ["%s"] = { gym = "%s", badge = "%s", level = %d, storage = %d, team = %s,\n        trainers = %s },'
                       % (L['name'], gym['name'], L['badge'], L['level'], STORAGE + 2 * n, lua_list(L['team']), lua_list(names)))
        n += 1
    out.append('}')
    out.append('')
    out.append('GymTrainers = {')
    out += trainers
    out.append('}')
    out.append('')
    out.append('GymLeaderBattles = {')
    out += leaders
    out.append('}')
    out.append('')
    out.append('-- The duel banner of the leaders not written into GymLeaders.LEADERS (068-gymLeaders.lua) by hand')
    out.append('GymBanners = {')
    for gym in gyms:
        L = gym['leader']
        if 'title' in L and gym.get('region'):
            esc = lambda t: t.replace('\\', '\\\\').replace('"', '\\"')
            out.append('    ["%s"] = { key = "%s", gym = "%s", title = "%s", element = "%s", badge = "%s",\n'
                       '        intro = "%s",\n        victory = "%s" },'
                       % (L['name'], gym['key'], gym['name'], esc(L['title']), gym_data.ELEMENTS[L['element']], L['badge'],
                          esc(L['intro']), esc(L['victory'])))
    out.append('}')
    open(CONFIG, 'w').write('\n'.join(out) + '\n')


TRAINER_LOOKS = list(range(611, 637))


def write_npcs(gyms):
    rng = random.Random(41)
    for gym in gyms:
        for name, level, _ in gym['trainers']:
            look = (rng.choice(TRAINER_LOOKS), rng.randrange(0, 133), rng.randrange(0, 133), rng.randrange(0, 133), rng.randrange(0, 133))
            npc_xml(name, look, "Before you face %s, you'll have to get past me! Up for a {battle}?" % gym['leader']['name'])
        L = gym['leader']
        npc_xml(L['name'], L['look'], L['greet'] + " Do you want to {battle}?")


def npc_xml(name, look, greet):
    path = os.path.join(NPC_DIR, name + '.xml')
    open(path, 'w').write(
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<npc name="%s" script="%s" walkinterval="0" floorchange="0">\n'
        '\t<health now="100" max="100"/>\n'
        '\t<look type="%d" head="%d" body="%d" legs="%d" feet="%d" addons="0"/>\n'
        '\t<parameters>\n'
        '\t\t<parameter key="message_greet" value="%s"/>\n'
        '\t\t<parameter key="idletime" value="30" />\n'
        '\t</parameters>\n'
        '</npc>\n' % (name, SCRIPT, *look, greet.replace('"', '&quot;')))


def place_npcs(gyms, spawn_path):
    src = open(spawn_path, encoding='latin-1').read()
    boxes = [g['info']['box'] for g in gyms]

    def inside(x, y, z, body):
        return any(b[0] - MARGIN <= x <= b[2] + MARGIN and b[1] - MARGIN <= y <= b[3] + MARGIN and b[4] <= z <= b[5] for b in boxes)
    add = []
    for gym in gyms:
        info = gym['info']
        members = [('npc', name, 0, 0) for name, _, _ in gym['trainers']]
        for (name, _, _), i in zip(gym['trainers'], range(1, len(gym['trainers']) + 1)):
            add.append((info['trainers'][i], [('npc', name, 0, 0)]))
        add.append((info['leader'], [('npc', gym['leader']['name'], 0, 0)]))
        del members
    out = johto_edit.edit_spawns(src, inside, add)
    open(spawn_path, 'w', encoding='latin-1').write(out)


def doors(data, gyms):
    """The placeholder warps, pointed at the gyms' entrances; and where the halls' exits lead."""
    tiles = pvmap.read_tiles_raw(None, [d for g in gyms for d in g['doors']], data)
    out = {}
    for gym in gyms:
        for d in gym['doors']:
            t = tiles.get(d)
            assert t is not None, '%s: no tile at its door %s' % (gym['key'], d)
            blobs = pvmap.split_items(t.children)
            ids = [struct.unpack_from('<H', pvmap.unescape(b[2:6]), 0)[0] for b in blobs]
            assert TELEPORT in ids, '%s: no warp at %s' % (gym['key'], d)
            children = b''.join(tele_node(TELEPORT, gym['info']['start']) if i == TELEPORT else b for i, b in zip(ids, blobs))
            out[d] = pvmap.RawTile(t.house_id, t.flags, t.ground, children)
    return out


# the front of a gym building, as Viridian's (Kanto) is laid out, from the building's corner: a street
# lamp, sunflowers and a bench by the door, the sign reading the gym's name beside it, another bench
FRONT = [{(-1, 13): 1479}, {(1, 13): 2752}, {(2, 13): 18103, (3, 13): 18104}, {(11, 15): 18103, (12, 15): 18104}]
SIGN, SIGN_AT = 11914, (8, 13)
DOOR = ((6, 13), (7, 13))             # the two tiles in front of the doorway, where the road starts
REACH = 28                            # how far a road from the door looks for the town's streets
STREET_MIN = 40                       # paving smaller than this isn't a street
STREETS = ('stone tile', 'cobbled pavement', 'pavement', 'floor', 'dirt', 'gravel', 'road', 'path', 'earth', 'sand', 'rocks')


def item_names():
    names = {}
    xml = open(os.path.join(DATA, 'items', 'items.xml'), errors='ignore').read()
    for m in re.finditer(r'<item (?:id="(\d+)"|fromid="(\d+)" toid="(\d+)")[^>]*name="([^"]*)"', xml):
        ids = [int(m.group(1))] if m.group(1) else range(int(m.group(2)), int(m.group(3)) + 1)
        for i in ids:
            names[i] = m.group(4).lower()
    return names


NAMES, OTB = None, None


def front(gym, corner, area, out):
    """A gym building's front, as Kanto's: the props and the sign by the door, and a road from the door
    to the nearest street of the town's own paving (the way a player can walk, two tiles wide)."""
    global NAMES, OTB
    if NAMES is None:
        NAMES, OTB = item_names(), pvmap.Otb(os.path.join(DATA, 'items', 'items.otb'))
    x, y, z = corner

    def tile(p):
        return out.get(p) or area.get(p)

    def ground_of(t):
        if t is None:
            return None
        if t.ground is not None:
            return t.ground
        blobs = pvmap.split_items(t.children)
        return struct.unpack_from('<H', pvmap.unescape(blobs[0][2:6]), 0)[0] if blobs else None

    def items(t):
        return [struct.unpack_from('<H', pvmap.unescape(b[2:6]), 0)[0] for b in pvmap.split_items(t.children)]

    def walkable(p):
        t = tile(p)
        if t is None or ground_of(t) is None or 'water' in NAMES.get(ground_of(t), ''):
            return False
        return not any(OTB.blocks(i) for i in items(t)[(1 if t.ground is None else 0):])
    def street_size(c):
        """How big the patch of c's paving is (up to STREET_MIN): a street, or a bit of dirt?"""
        want, seen, todo = ground_of(tile(c)), {c}, [c]
        while todo and len(seen) < STREET_MIN:
            p = todo.pop()
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                n = (p[0] + dx, p[1] + dy, z)
                if n not in seen and tile(n) is not None and ground_of(tile(n)) == want:
                    seen.add(n)
                    todo.append(n)
        return len(seen)
    # the road: from the door to the nearest street (a patch of paving STREET_MIN tiles or more)
    starts = [(x + dx, y + dy, z) for dx, dy in DOOR]
    prev, q, goal = {s: None for s in starts}, collections.deque(starts), None
    while q and goal is None:
        c = q.popleft()
        g = NAMES.get(ground_of(tile(c)), '')
        if c not in starts and any(w in g for w in STREETS) and street_size(c) >= STREET_MIN:
            goal = c
            break
        for dx, dy in ((0, 1), (-1, 0), (1, 0), (0, -1)):
            n = (c[0] + dx, c[1] + dy, z)
            if n not in prev and abs(n[0] - x - 6) <= REACH and y + 13 <= n[1] <= y + 13 + REACH and walkable(n):
                prev[n] = c
                q.append(n)
    road = []
    if goal is not None:
        street = ground_of(tile(goal))
        c = prev[goal]
        while c is not None:
            road.append(c)
            c = prev[c]
        road += starts
        for p in set(road) | {(p[0] + 1, p[1], z) for p in road if (p[0] + 1, p[1], z) not in starts}:
            t = tile(p)
            if t is None or not walkable(p):
                continue
            blobs = list(zip(pvmap.split_items(t.children), items(t)))[(1 if t.ground is None else 0):]
            keep = [b for b, i in blobs if OTB.blocks(i)]
            out[p] = pvmap.RawTile(t.house_id, t.flags, street, b''.join(keep))
    on_road = set(road)
    # the props and the sign, where their tiles are free (a bench's two halves both or neither)
    for group in FRONT + [{SIGN_AT: SIGN}]:
        spots = {(x + dx, y + dy, z): i for (dx, dy), i in group.items()}
        if any(tile(p) is None or p in on_road or not walkable(p) for p in spots):
            continue
        for p, i in spots.items():
            t = tile(p)
            text = '%s Gym' % gym['leader']['badge'].title() if i == SIGN else None
            out[p] = pvmap.RawTile(t.house_id, t.flags, ground_of(t), pvmap.item_node(i, text=text))
    return len(road), goal


SHELL = (2354, 1044, 2367, 1056, 7)   # the Johto gym building (Azalea's) that Hoenn's are copied from
SHELL_WARPS = ((1, 5, 0), (7, 9, -2))  # its warps into the gym, on its floor and two floors up


def entrance_back(gym):
    """Where the hall's exit warp leads, in town."""
    if 'doors' in gym:
        d = gym['doors'][0]
        return (d[0] + 1, d[1], d[2])
    if 'building' in gym:
        x, y, z = gym['building']
        return (x + 2, y + 5, z)
    x, y, z = gym['portal']
    return (x + 2, y + 2, z)


def entrances(data, gyms):
    """The Hoenn gym buildings (copies of the Johto one) and portals, their warps into the halls."""
    out = {}
    x0, y0, x1, y1, sz = SHELL
    src = johto_edit.read_boxes(data, {0: (x0, y0, x1, y1)})[0]
    need = {}
    for gym in gyms:
        if 'building' in gym:
            x, y, z = gym['building']
            need[gym['key']] = (x - REACH, y - 2, x + x1 - x0 + REACH, y + y1 - y0 + REACH)
        elif 'portal' in gym:
            x, y, z = gym['portal']
            need[gym['key']] = (x, y, x + 4, y + 2)
    dest = johto_edit.read_boxes(data, need)

    def bare(pos, area):
        t = area.get(pos)
        if t is not None:
            # a ground laid as the tile's first item (sand on a beach) stays
            keep = pvmap.split_items(t.children)[0] if t.ground is None and t.children else b''
            out[pos] = pvmap.RawTile(0, 0, t.ground, keep)
    for gym in gyms:
        start = gym['info']['start']
        if 'building' in gym:
            x, y, z = gym['building']
            area = dest[gym['key']]
            # clear the nature round it, the door's way out most of all
            for yy in range(y - 1, y + y1 - y0 + 3):
                for xx in range(x - 1, x + x1 - x0 + 2):
                    bare((xx, yy, z), area)
            for (sx, sy, szz), t in src.items():
                if szz > sz:
                    continue        # what lies under Azalea's gym isn't the building's (and would cover what's under the town)
                pos = (x + sx - x0, y + sy - y0, z + szz - sz)
                out[pos] = pvmap.RawTile(0, t.flags, t.ground, t.children)
            front(gym, (x, y, z), area, out)
            for dx, dy, dz in SHELL_WARPS:
                pos = (x + dx, y + dy, z + dz)
                t = out[pos]
                blobs = pvmap.split_items(t.children)
                ids = [struct.unpack_from('<H', pvmap.unescape(b[2:6]), 0)[0] for b in blobs]
                assert TELEPORT in ids, '%s: the building has no warp at %s' % (gym['key'], pos)
                out[pos] = pvmap.RawTile(0, t.flags, t.ground,
                                         b''.join(tele_node(TELEPORT, start) if i == TELEPORT else b for i, b in zip(ids, blobs)))
        elif 'portal' in gym:
            x, y, z = gym['portal']
            area = dest[gym['key']]
            for yy in range(y, y + 3):
                for xx in range(x, x + 5):
                    bare((xx, yy, z), area)
            for xx in (x + 1, x + 3):
                t = out[(xx, y + 1, z)]
                out[(xx, y + 1, z)] = pvmap.RawTile(0, 0, t.ground, pvmap.item_node(1515))
            t = out[(x + 2, y + 1, z)]
            out[(x + 2, y + 1, z)] = pvmap.RawTile(0, 0, t.ground, tele_node(PAD, start))
    return out


def unique_names(gyms):
    """Trainers' names, no two alike and none an NPC's already (the gyms' own NPCs aside)."""
    ours = {n for g in gyms for n, _, _ in g['trainers']} | {g['leader']['name'] for g in gyms}
    taken = {f[:-4] for f in os.listdir(NPC_DIR) if f.endswith('.xml')}
    known = set(open(CONFIG).read().split('"')) if os.path.exists(CONFIG) else set()
    taken = {n for n in taken if n not in known}
    seen = set(g['leader']['name'] for g in gyms)
    for gym in gyms:
        fixed = []
        for name, level, team in gym['trainers']:
            first, last = name.split(' ', 1)
            k = 0
            while name in seen or name in taken:
                k += 1
                name = '%s %s' % (first, gym_data.LAST[(gym_data.LAST.index(last) + k) % len(gym_data.LAST)])
            seen.add(name)
            fixed.append((name, level, team))
        gym['trainers'] = fixed


def origin(i):
    return (ORIGIN[0] + STEP * (i % 10), ORIGIN[1] + STEP * (i // 10))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--spawns', default=os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml'))
    ap.add_argument('--dry-run', action='store_true')
    ap.add_argument('--plans', action='store_true', help='print the plans and stop')
    args = ap.parse_args()
    gyms = GYMS + gym_data.GYMS
    unique_names(gyms)
    if args.plans:
        for gym in gyms:
            for dz, plan in gym['plan']().items():
                if isinstance(dz, int):
                    print('%s (floor %d)' % (gym['key'], Z + dz))
                    print('\n'.join(plan))
        return
    data = open(args.map, 'rb').read()
    arena = arena_stamp(data)
    tiles = {}
    for i, gym in enumerate(gyms):
        gym['back'] = entrance_back(gym)
        gym['info'] = build_gym(gym, origin(i), arena, tiles)
        info = gym['info']
        print('%-10s %-20s hall %s, entrance %s, %d trainers, %d bridges, %d boulders, %d lava gaps, %d fall tiles, '
              '%d ice%s, %d gates, %d warp pads'
              % (gym['town'], gym['name'], info['box'][:4], info['start'], len(info['trainers']),
                 len(info['bridges'][0]) + len(info['bridges'][1]), len(info['boulders']), len(info['lavas']),
                 info['falls'], info['ice'], ' (%d moves)' % info['moves'] if 'moves' in info else '',
                 len(info['gates']), info['warps']))
    tiles.update(doors(data, [g for g in gyms if 'doors' in g]))
    tiles.update(entrances(data, gyms))
    if args.dry_run:
        return
    pvmap.write_map(data, args.map, tiles)
    print('wrote', args.map, '(%d tiles)' % len(tiles))
    write_config(gyms)
    write_npcs(gyms)
    place_npcs(gyms, args.spawns)
    print('wrote', os.path.relpath(CONFIG, ROOT), 'the NPCs and', os.path.relpath(args.spawns, ROOT))


if __name__ == '__main__':
    main()
