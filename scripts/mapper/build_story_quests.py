#!/usr/bin/env python3
"""Puts the regions' main stories on the map (lib/ps/config/storyQuests.lua, docs/story-quests.md).

    scripts/mapper/build_story_quests.py [--map mapper/map/dev.otbm] [--spawns mapper/map/map-spawn.xml] [--dry-run]

- PLACES is where everyone stands and where each story spot is. Each was picked on the map by hand
  and checked: a tile a player can stand on and walk to from the town or the entrance, no floor
  change, nothing in the way, and an NPC there doesn't cut off any of the place.
- OUTFIT_GIVERS: the stand-ins of Kanto's outfit addon givers, placed the same way.
- Writes lib/ps/config/storyPlaces.lua (STORY_PLACES: the quests' start and finish positions and
  the quest log's Go there), a spawn for each NPC in map-spawn.xml (NPCS), and an activation tile
  (item 23563, activationTile.lua) with the spot's action id on each story spot (TILES).
- A rerun takes out the spawns and activation tiles it made before and puts them back.
"""
import argparse
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import johto_edit  # noqa: E402
import pvmap  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
PLACES_LUA = os.path.join(ROOT, 'core', 'server', 'data', 'lib', 'ps', 'config', 'storyPlaces.lua')
ACTIVATION_TILE = 23563
TILE_IDS = range(44100, 44200)

PLACES = {
    # Johto Main #01: the Mystery Egg
    'ash_newbark': (2760, 839, 7),       # New Bark, by the path from Professor Elm's lab
    'mr_pokemon': (2563, 804, 7),        # his house, north of Cherrygrove where Route 30 starts
    'silver': (2553, 788, 7),            # Cherrygrove's north square, on the way back
    # Johto Main #02: Slowpoke Well
    'brock_azalea': (2408, 1080, 7),     # Azalea, by the well's trapdoor
    'grunt_well_1': (2405, 1088, 8),     # the well: the cave under the ladder
    'grunt_well_2': (2420, 1094, 8),     # the tunnel on
    'proton': (2428, 1089, 8),           # by the Slowpoke pool
    # Johto Main #03: Goldenrod
    'misty_goldenrod': (2326, 731, 7),   # by the fountain
    'salesman': (2308, 731, 7),          # west of the fountain
    # Johto Main #04: the Red Gyarados and the hideout under Mahogany
    'ash_lake': (2549, 230, 7),          # the path down to the Lake of Rage's south shore
    'tile_red_scale': (2444, 217, 7),    # the west shore
    'grunt_hideout': (2558, 393, 9),     # the hideout's B2F
    'petrel': (2563, 368, 11),           # B4F, by the boss's room
    # Johto Main #05: the Radio Tower
    'ash_radio': (2357, 686, 7),         # the lawn by the tower's door
    'grunt_radio': (2345, 677, 6),       # 2F
    'ariana': (2343, 677, 5),            # 3F
    'archer': (2349, 671, 4),            # 4F, the top
    # Johto Main #06: the Burned Tower and the Bell Tower
    'ash_ecruteak': (2344, 384, 7),      # south of the Burned Tower's road
    'eusine': (2348, 363, 7),            # inside the Burned Tower, below the fallen pillar
    'misty_ecruteak': (2308, 313, 7),    # by the Bell Tower's path
    'tile_silver_wing': (2054, 666, 5),  # the I.S.S. Raspberry's captain's cabin
    'tile_bell_tower': (2300, 297, 6),   # the Bell Tower's top floor
    # Hoenn Main #01: the Devon Goods
    'may_rustboro': (270, 1512, 7),      # Rustboro's square, east of the Pokemon Center
    'grunt_rusturf': (458, 1454, 8),     # Rusturf Tunnel
    'stern': (742, 1830, 6),             # Slateport, the lawn above the harbour
    # Hoenn Main #02: the meteorite
    'max_fallarbor': (470, 1155, 7),     # Fallarbor, by the Pokemon Center
    'grunt_meteor': (380, 1303, 4),      # Meteor Falls
    'tabitha': (583, 1238, 0),           # Mt. Chimney's summit
    # Hoenn Main #03: the weather research (Route 119; the map has no Weather Institute)
    'brock_119': (960, 1149, 5),         # the route's south end, by Fortree
    'grunt_119': (926, 1119, 5),
    'shelly': (985, 1113, 5),
    # Hoenn Main #04: Mt. Pyre's orbs
    'may_pyre': (1242, 1458, 7),         # the foot of Mt. Pyre
    'grunt_pyre_magma': (1254, 1425, 5), # the graves
    'grunt_pyre_aqua': (1228, 1436, 3),  # the slope
    'tile_pyre_orbs': (1246, 1421, 1),   # before the orbs' altar at the summit
    # Hoenn Main #05: the hideouts (build_story_buildings.py), each admin on its bottom floor
    'ash_lilycove': (1376, 1318, 6),     # Lilycove's main street
    'courtney': (657, 1277, 11),         # Magma Hideout B4F (cave in the cliff east of Jagged Pass)
    'matt': (1421, 1384, 11),            # Aqua Hideout B4F (cave in Lilycove's east sea cliff)
    # Hoenn Main #06: the cave under Sootopolis
    'ash_sootopolis': (1576, 1555, 5),   # Sootopolis, by the Pokemon Center
    'maxie': (1566, 1558, 8),
    'archie': (1640, 1552, 8),
    'tile_cave_depths': (1651, 1543, 8), # the cave's far end
    # Sinnoh: Team Galactic (no Galactic Building on the map: met in Eterna Forest; HQ under Veilstone)
    'dawn_floaroma': (874, 3048, 7), # Floaroma, south of the flower shop
    'grunt_windworks': (905, 3008, 7), # the Valley Windworks
    'mars': (912, 3023, 7),        # the windworks, further in
    'brock_eterna': (1010, 2924, 7), # Eterna, its southwest corner
    'grunt_forest': (905, 2928, 7), # Eterna Forest
    'jupiter': (867, 2889, 7),     # Eterna Forest, by the cliffs
    'dawn_sandgem': (835, 3301, 7), # Sandgem, by Professor Rowan's lab
    'tile_verity': (702, 3300, 7), # Lake Verity's shore, west of Twinleaf
    'saturn': (1575, 3204, 7),     # Lake Valor, north of the Lakefront
    'tile_acuity': (1166, 2549, 7), # Lake Acuity's shore, by Snowpoint
    'looker': (1590, 2985, 7),     # Veilstone, west street
    'grunt_veilstone': (1579, 2998, 12), # Galactic HQ, second floor down
    'charon': (1584, 2973, 14),    # Galactic HQ, the bottom floor
    'ash_celestic': (1253, 2912, 7), # Celestic, by the shrine path
    'grunt_coronet': (1188, 2882, 7), # Mt. Coronet, the way to Spear Pillar
    'cyrus': (1101, 2885, 7),      # Spear Pillar's door
    'cynthia': (1450, 3074, 7),    # Turnback Cave's way in
    'tile_turnback': (1493, 2971, 12), # Turnback Cave, the bottom floor
    # Unova: Team Plasma (no Castelia sewers or Plasma Frigate on the map)
    'iris_aspertia': (245, 735, 7),  # Aspertia, by the lookout road
    'grunt_floccesy': (300, 640, 7),  # Floccesy
    'grunt_virbank': (400, 765, 7),  # Virbank, by the Pokemon Center
    'cilan_castelia': (750, 770, 7),  # Castelia, the central street
    'grunt_castelia': (701, 801, 7),  # Castelia, the west streets
    'shadow': (797, 816, 7),  # Castelia, by the piers
    'ash_driftveil': (485, 575, 7),  # Driftveil, the main square
    'grunt_relic': (705, 645, 7),  # the Relic Castle's way in
    'tile_relic': (692, 605, 8),  # inside the Relic Castle
    'cilan_driftveil': (475, 526, 7),  # north of Driftveil
    'grunt_harbour': (457, 599, 7),  # the cliffs west of Driftveil
    'zinzolin': (453, 591, 7),  # the cliffs west of Driftveil
    'iris_opelucid': (720, 300, 7),  # Opelucid
    'grunt_opelucid': (700, 270, 7),  # Opelucid, north
    'colress': (745, 317, 7),  # Opelucid, east
    'ash_humilau': (1300, 315, 7),  # Humilau
    'ghetsis': (1215, 270, 7),  # the Giant Chasm's way in
    'tile_kyurem': (1400, 200, 11),  # the Giant Chasm, its deepest floor
}
NPCS = [
    ('Ash Ketchum', 'ash_newbark'), ('Mr. Pokemon', 'mr_pokemon'), ('Silver', 'silver'),
    ('Brock Harrison', 'brock_azalea'), ('Rocket Grunt Dex', 'grunt_well_1'), ('Rocket Grunt Lyle', 'grunt_well_2'),
    ('Executive Proton', 'proton'),
    ('Misty Waterflower', 'misty_goldenrod'), ('Shady Salesman', 'salesman'),
    ('Ash Ketchum', 'ash_lake'), ('Rocket Grunt Myra', 'grunt_hideout'), ('Executive Petrel', 'petrel'),
    ('Ash Ketchum', 'ash_radio'), ('Rocket Grunt Vance', 'grunt_radio'), ('Executive Ariana', 'ariana'),
    ('Executive Archer', 'archer'),
    ('Ash Ketchum', 'ash_ecruteak'), ('Eusine', 'eusine'), ('Misty Waterflower', 'misty_ecruteak'),
    ('May Maple', 'may_rustboro'), ('Aqua Grunt Finn', 'grunt_rusturf'), ('Captain Stern', 'stern'),
    ('Max Maple', 'max_fallarbor'), ('Magma Grunt Dirk', 'grunt_meteor'), ('Magma Admin Tabitha', 'tabitha'),
    ('Brock Harrison', 'brock_119'), ('Aqua Grunt Coral', 'grunt_119'), ('Aqua Admin Shelly', 'shelly'),
    ('May Maple', 'may_pyre'), ('Magma Grunt Blaze', 'grunt_pyre_magma'), ('Aqua Grunt Marina', 'grunt_pyre_aqua'),
    ('Ash Ketchum', 'ash_lilycove'), ('Magma Admin Courtney', 'courtney'), ('Aqua Admin Matt', 'matt'),
    ('Ash Ketchum', 'ash_sootopolis'), ('Magma Leader Maxie', 'maxie'), ('Aqua Leader Archie', 'archie'),
    ('Dawn Berlitz', 'dawn_floaroma'), ('Galactic Grunt Pax', 'grunt_windworks'), ('Commander Mars', 'mars'),
    ('Brock Harrison', 'brock_eterna'), ('Galactic Grunt Rhea', 'grunt_forest'), ('Commander Jupiter', 'jupiter'),
    ('Dawn Berlitz', 'dawn_sandgem'), ('Commander Saturn', 'saturn'),
    ('Looker', 'looker'), ('Galactic Grunt Orion', 'grunt_veilstone'), ('Galactic Scientist Charon', 'charon'),
    ('Ash Ketchum', 'ash_celestic'), ('Galactic Grunt Vega', 'grunt_coronet'), ('Galactic Boss Cyrus', 'cyrus'),
    ('Cynthia', 'cynthia'),
    ('Iris', 'iris_aspertia'), ('Plasma Grunt Tobin', 'grunt_floccesy'), ('Plasma Grunt Lark', 'grunt_virbank'),
    ('Connoisseur Cilan', 'cilan_castelia'), ('Plasma Grunt Dace', 'grunt_castelia'), ('Plasma Shadow', 'shadow'),
    ('Ash Ketchum', 'ash_driftveil'), ('Plasma Grunt Sable', 'grunt_relic'),
    ('Connoisseur Cilan', 'cilan_driftveil'), ('Plasma Grunt Wren', 'grunt_harbour'), ('Plasma Sage Zinzolin', 'zinzolin'),
    ('Iris', 'iris_opelucid'), ('Plasma Grunt Quill', 'grunt_opelucid'), ('Plasma Scientist Colress', 'colress'),
    ('Ash Ketchum', 'ash_humilau'), ('Plasma Lord Ghetsis', 'ghetsis'),
]
# Kanto's outfit addon givers' stand-ins (config/questAliases.lua: the same quests in every region),
# four together in a big city of each region
OUTFIT_GIVERS = {
    'Sachiko': (2291, 759, 7),  # Goldenrod, west of the fountain (Stiller)
    'Kenji': (2296, 760, 7),  # (Roman)
    'Haru': (2290, 768, 7),  # (Julia)
    'Aiko': (2296, 768, 7),  # (Abi)
    'Marisol': (1376, 1328, 6),  # Lilycove, the main street
    'Dario': (1382, 1328, 6),
    'Talia': (1376, 1336, 6),
    'Nerissa': (1381, 1336, 6),
    'Odette': (1279, 3080, 7),  # Hearthome, by the square
    'Viggo': (1286, 3086, 7),
    'Linnea': (1280, 3088, 7),
    'Ingrid': (1286, 3090, 7),
    'Vivienne': (713, 735, 7),  # Castelia, the lawn west of the Mart
    'Rex': (718, 737, 7),
    'Marlowe': (713, 741, 7),
    'Zara': (719, 742, 7),
}
NPCS += [(name, 'outfit_' + name.lower()) for name in OUTFIT_GIVERS]

# the professors' aides who ask for each region's Pokedex (by the professor, in the lab)
DEX_AIDES = {'Aide Nora': ('dex_johto', (2769, 835, 7)), 'Aide Wesley': ('dex_hoenn', (545, 1859, 7)),
             'Aide Penny': ('dex_sinnoh', (799, 3277, 7)), 'Aide Kemal': ('dex_unova', (1262, 820, 7))}
NPCS += [(name, key) for name, (key, _) in DEX_AIDES.items()]
PLACES.update({key: pos for key, pos in DEX_AIDES.values()})
PLACES.update({'outfit_' + name.lower(): pos for name, pos in OUTFIT_GIVERS.items()})
# exploration quests (config/storyQuests.lua EXPLORATIONS): the giver in the town by the cave, the
# spot on the cave's deepest floor (its far chamber, build/story-caves*.json) and the trainer there
EXPLORATIONS = {
    # key: (giver, its place, the spot, the trainer, its place)
    'mortar': ('Karate Student Koji', (2544, 393, 7), (2308, 286, 10), 'Karate King Kiyo', (2310, 283, 10)),
    'icepath': ('Guide Yuki', (2740, 388, 7), (2585, 336, 10), None, None),
    'darkcave': ('Hiker Dunn', (2531, 566, 7), (2678, 591, 9), None, None),
    'silver': ('Ranger Sora', (2931, 532, 7), (2824, 455, 10), 'Pokemon Trainer Red', (2825, 452, 10)),
    'granite': ('Hiker Rocco', (420, 2013, 7), (279, 1967, 10), 'Steven Stone', (280, 1964, 10)),
    'shoal': ('Shell Bell Maker', (1744, 1437, 6), (1659, 1362, 9), None, None),
    'rusturf': ('Hiker Mike', (556, 1518, 7), (473, 1461, 10), None, None),
    'stark': ('Survival Guide Ona', (1615, 2713, 7), (1370, 2464, 10), 'Buck', (1373, 2463, 10)),
    'victory_s': ('Ace Trainer Hal', (1608, 2711, 7), (1632, 2928, 10), None, None),
    'chargestone': ('Cedric Juniper', (247, 419, 7), (298, 461, 10), None, None),
    'twist': ('Hiker Brann', (502, 248, 7), (200, 245, 11), None, None),
    'mistralton': ('Ranger Fae', (223, 417, 7), (436, 416, 12), None, None),
    'wellspring': ('Hiker Tod', (1089, 636, 7), (1128, 594, 9), None, None),
}
for key, (giver, gpos, spot, trainer, bpos) in EXPLORATIONS.items():
    PLACES[key + '_giver'], PLACES[key + '_tile'] = gpos, spot
    NPCS.append((giver, key + '_giver'))
    if trainer:
        PLACES[key + '_battle'] = bpos
        NPCS.append((trainer, key + '_battle'))
EXPLORATION_TILES = {44140: 'mortar_tile', 44141: 'icepath_tile', 44142: 'darkcave_tile', 44143: 'silver_tile', 44144: 'granite_tile', 44145: 'shoal_tile', 44146: 'rusturf_tile', 44147: 'stark_tile', 44148: 'victory_s_tile', 44149: 'chargestone_tile', 44150: 'twist_tile', 44151: 'mistralton_tile', 44152: 'wellspring_tile'}

TILES = {44100: 'tile_red_scale', 44101: 'tile_silver_wing', 44102: 'tile_bell_tower',
         44110: 'tile_pyre_orbs', 44111: 'tile_cave_depths',
         44120: 'tile_verity', 44121: 'tile_acuity', 44122: 'tile_turnback',
         44130: 'tile_relic', 44131: 'tile_kyurem'}
TILES.update(EXPLORATION_TILES)


def write_places():
    lines = ['-- Generated by scripts/mapper/build_story_quests.py; edit that, not this.',
             '-- Where the regions\' main stories happen (config/storyQuests.lua): their NPCs and spots.',
             'STORY_PLACES = {']
    for k, (x, y, z) in PLACES.items():
        lines.append('    %s = { x = %d, y = %d, z = %d },' % (k, x, y, z))
    lines.append('}')
    open(PLACES_LUA, 'w', encoding='utf-8').write('\n'.join(lines) + '\n')


def story_tile_nodes(children):
    """children without the activation tiles a previous run put there."""
    out = b''
    for blob in pvmap.split_items(children):
        raw = pvmap.unescape(blob[2:-1])
        sid = int.from_bytes(raw[0:2], 'little')
        if sid == ACTIVATION_TILE and len(raw) >= 5 and raw[2] == pvmap.A_ACTION_ID and \
                int.from_bytes(raw[3:5], 'little') in TILE_IDS:
            continue
        out += blob
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(ROOT, 'mapper', 'map', 'dev.otbm'))
    ap.add_argument('--spawns', default=os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml'))
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()

    write_places()

    # spawns: one block per NPC, made again on every run
    spawns = open(args.spawns, encoding='latin-1').read()
    single = re.compile(r'<npc name="([^"]+)" x="0" y="0"')
    ours = {(n, PLACES[k]) for n, k in NPCS}

    def drop(x, y, z, body):
        m = single.search(body)
        return body.count('<npc ') == 1 and '<monster' not in body and m and (m.group(1), (x, y, z)) in ours

    add = [(PLACES[k], [('npc', n, 0, 0)]) for n, k in NPCS]
    spawns = johto_edit.edit_spawns(spawns, drop, add)

    # activation tiles on the story spots
    data = open(args.map, 'rb').read()
    raw = pvmap.read_tiles_raw(args.map, [PLACES[k] for k in TILES.values()], data=data)
    new = {}
    for aid, k in TILES.items():
        p = PLACES[k]
        tile = raw.get(p)
        if tile is None:
            sys.exit('no tile at %s for %s' % (p, k))
        children = story_tile_nodes(tile.children) + pvmap.item_node(ACTIVATION_TILE, action_id=aid)
        new[p] = pvmap.RawTile(tile.house_id, tile.flags, tile.ground, children)

    if args.dry_run:
        print('would place', len(NPCS), 'NPCs and', len(new), 'story tiles')
        return
    pvmap.write_map(data, args.map, new)
    open(args.spawns, 'w', encoding='latin-1').write(spawns)
    print('wrote', PLACES_LUA, '%d NPC spawns' % len(NPCS), '%d story tiles' % len(new))


if __name__ == '__main__':
    main()
