# Gyms of Johto, Hoenn, Sinnoh and Unova

Plan (2026-12-18). Every gym outside Kanto and the Orange Islands is missing but the Zephyr Gym:
Johto's other seven, Unova's Striaton, Nacrene, Mistralton, Icirrus, Opelucid, Aspertia, Virbank
and Humilau and Sinnoh's Pastoria and Snowpoint have a placeholder building whose door leads into
the Viridian Gym; Hoenn's, the rest of Sinnoh's and Unova's Castelia, Nimbasa and Driftveil have
no building at all. Kanto is not touched.

## The Kanto standard (kept)

- **A gym building in town**, its door a warp into **the gym itself, underground** (floors 8-10),
  a room shaped and dressed for its type: Pewter's cave, Cerulean's pool, Vermilion's machine hall,
  Celadon's garden, Fuchsia's wooden maze, Saffron's warp-pad rooms, Cinnabar's volcano.
- **The battle field**: the white-line floor (13238-13253) with the Poke Ball mark in the middle,
  the leader at its far end; the duel puts the challenger at the near end (`001-npcBattle.lua`).
- **Gym trainers** (6-8) along the way, each an `npcbattle_*` NPC; the leader names them in
  `setRequiredTrainers` and won't battle until all are beaten.
- **The leader**: six (or more) fully evolved Pokemon of the gym's type, `setDifficulty` rising
  through the region (Kanto: 25, 35, 45 ... 80), `setOneWin`, a badge (`setRewardBadge`), a TM,
  an achievement; the duel banner with the leader's portrait (`068-gymLeaders.lua`,
  `game_gymbattle`), the badge in the badge case, the gym's mark on the minimap.
- A gym sign by the door, the gym guide by the entrance.

## New for these gyms

- **Interiors**: each gym's own room underground, in the empty east of the map (x 4700-5880,
  y 1320-3500, floor 9), reached by its building's door, back out by the exit warp.
- **Buildings**: the missing ones built in each town at the edge, from the Johto gym building.
- **Puzzles from the games**, one per gym, built from shared mechanics:

| Mechanic | Does | Used by |
| --- | --- | --- |
| Lever and barriers | a lever swaps two sets of barriers (bars, lasers, water, bridges) | Azalea, Mauville, Eterna, Pastoria, Sunyshore, Nimbasa, Opelucid |
| Warp pads | a pad sends you to its partner (Saffron's) | Lavaridge, Mossdeep, Mistralton |
| Ice | you slide until something stops you | Mahogany, Snowpoint, Icirrus |
| Boulders | Strength boulders you push; one pushed into a hole fills it | Cianwood, Blackthorn, Veilstone |
| Hidden path | an unseen walkway over a pit; a wrong step drops you back to the start | Ecruteak, Hearthome |
| Cracked floor | gives way after you; every tile crossed opens the stairs | Sootopolis |
| Lifts | the Zephyr Gym's lifts up and down | Olivine, Canalave, Driftveil |
| Quiz doors | a question by two doors: the right one leads on, the wrong one back | Petalburg, Hearthome, Nacrene, Striaton |
| Turnstiles | a gate that turns a quarter as you walk through | Fortree |
| Trainer gates | a gate that opens for you once you beat the trainer by it | Dewford, Castelia, Virbank, Humilau |
| Darkness | no light but the lamps you light by beating trainers | Dewford |

## The gyms

Difficulty runs through each region as Kanto's does (first gym 25, eighth 80).

### Johto (HeartGold and SoulSilver)

| # | Town | Gym | Leader | Type | Badge | Puzzle (from the games) |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Violet | Zephyr (done) | Falkner | Flying | Zephyr | planks over the hall (badge to add) |
| 2 | Azalea | Hive | Bugsy | Bug | Hive | Spinarak carts: levers turn the tracks' bridges over the pit |
| 3 | Goldenrod | Plain | Whitney | Normal | Plain | the Clefairy-shaped hedge maze |
| 4 | Ecruteak | Fog | Morty | Ghost | Fog | dark hall, a hidden path over the pit |
| 5 | Cianwood | Storm | Chuck | Fighting | Storm | the waterfall hall's boulders to push aside |
| 6 | Olivine | Mineral | Jasmine | Steel | Mineral | steel girders and lifts up to the arena |
| 7 | Mahogany | Glacier | Pryce | Ice | Glacier | the ice floor to slide across |
| 8 | Blackthorn | Rising | Clair | Dragon | Rising | lava pits filled with boulders pushed in |

### Hoenn, Sinnoh and Unova: built

All 27 are built (`scripts/mapper/gym_halls.py` has the halls, `gym_data.py` the gyms and leaders).
Each hall follows its gym in the games, laid out the Kanto way: the battle field at the top with the
last two trainers before it, the puzzle across the middle with the first four, the entrance at the
bottom. `gym_halls.check()` proves every hall can be crossed and every trainer reached (with the
switches, arrows, ice, warp pads and thin ice) when it's built.

| Gym | Puzzle as built | Leader (level) |
| --- | --- | --- |
| Rustboro, Stone | three crevices across the hall; push a boulder into the one gap in each (lever by the entrance resets) | Roxanne (35) |
| Dewford, Knuckle | the dark gym: a narrow zigzag, each door opened by beating its guard | Brawly (45) |
| Mauville, Dynamo | electric walls in every wall; two switches flip which ones are up | Wattson (55) |
| Lavaridge, Heat | a lava lake with rock islands; geysers (warp pads) throw you between them | Flannery (60) |
| Petalburg, Balance | six rooms with a trainer each; doors open as you beat them, a left or right way up | Norman (65) |
| Fortree, Feather | walkways over water; spinning gates (arrows) only let you one way | Winona (70) |
| Mossdeep, Mind | rooms with no doors, only warp pads; find the chain | Tate and Liza (75) |
| Sootopolis, Rain | two fields of thin ice: every tile once opens the way on, a second step drops you | Juan (80) |
| Oreburgh, Coal | the mine's terraces: ledges you can only jump down; find the stairs up | Roark (35) |
| Eterna, Forest | the flower clock: three hedge rings round a switch that turns which gaps are open | Gardenia (45) |
| Veilstone, Cobble | one narrow way round the hall, a boulder at every corner to push into the nook beyond (lever resets) | Maylene (55) |
| Pastoria, Fen | platforms on the water; switches raise and lower the walkways between them | Crasher Wake (60) |
| Hearthome, Relic | three walls of doors in the dark; the wrong ones drop you, candles mark the right one | Fantina (65) |
| Canalave, Mine | steel platforms over a pit; a switch swings the girders | Byron (70) |
| Snowpoint, Icicle | an ice rink; only the snow patches and blocks stop you (26 moves at best) | Candice (75) |
| Sunyshore, Beacon | conveyor walkways; a switch swaps the walls between the levels | Volkner (80) |
| Aspertia, Basic | the Trainers' School: each classroom door opens once its trainer is beaten | Cheren (30) |
| Striaton, Trio | three curtains in the dining room, each a warp to a kitchen; one has the way on | Cilan, Chili and Cress (35) |
| Virbank, Toxic | the club: the band's barriers open one by one as you beat them | Roxie (40) |
| Nacrene, Lore | the library: levers (the right books) move the shelves | Lenora (45) |
| Castelia, Insect | the hive: honey walls open for their trainer, the other gaps lead to dead ends | Burgh (50) |
| Nimbasa, Bolt | the roller coaster: tracks between platforms, some only bring you back | Elesa (55) |
| Driftveil, Quake | the mine: ledges that only go down, a crevice in each to fill with a boulder (lever resets) | Clay (60) |
| Mistralton, Jet | the airfield: cannons (warp pads) between platforms over the drop | Skyla (65) |
| Icirrus, Freeze | crumbling ice: two fields to cross stepping on every tile once | Brycen (70) |
| Opelucid, Legend | islands over a pit; every switch swings all the dragon-head bridges | Drayden (75) |
| Humilau, Wave | platforms in the sea and currents (arrows) between them | Marlon (80) |

New mechanics in `109-gymPuzzles.lua` for these: switched barriers (actionid 46051, an electric
wall, or the gym's own: hedges in Eterna, shelves in Nacrene), arrow panels that carry you on
(46060-46063, items 34945-34948), thin ice (46070) and its way off (46071), and crevices that
boulders fill (`sink`, Rustboro and Driftveil). Lavaridge, Mossdeep and Sootopolis got a gym building
in town (they had none; Mossdeep's took its fly taxi stand's place, and the stand moved south of it
with three stalls, `build_region_taxis.py --only Mossdeep --at 1747,1411 --narrow`); the creatures that spawned where the buildings went were dropped.

## Art (PixelLab, in the current style)

- **Badges**: each badge and its empty slot, as Kanto's, plus a badge case per region
  (`024-badgeCase.lua`); the gym's minimap mark.
- **Leaders**: a portrait for the duel banner (as Kanto's in `game_gymbattle/images/leaders`) and
  the band in the type's colours; the leader's outfit from our outfits where one fits.
- Tiles a puzzle needs and the map lacks (laser barriers, gear bridges, honey walls, cannons).

New items and sprites need a client release with the Live server deploy.

## Johto: built

`scripts/mapper/build_gyms.py` draws the seven halls (floor 9, x 4720-5016, y 1340-1372), points
each gym building's warp at its hall and writes `lib/ps/config/gyms.lua`, the NPCs and their spawns.
The puzzles run in `lib/ps/systems/109-gymPuzzles.lua` (levers and bridges, pits, ice, boulders and
lava). The leaders give the eight Johto badges (Falkner's Zephyr Badge too), which go into the badge
case; the art (badges, portraits, bands) comes from PixelLab pictures in `scripts/art/gym_sources/`
through `scripts/art/gym_art.py`.

| Gym | Puzzle as built | Leader (level) |
| --- | --- | --- |
| Azalea, Hive | islands in a pit; levers on every island swap two sets of plank bridges; a fall sends you back | Bugsy (35) |
| Goldenrod, Plain | a hedge maze shaped like a Clefairy's head, trainers in its dead ends | Whitney (45) |
| Ecruteak, Fog | one hidden path over a dark pit; a wrong step drops you at the entrance | Morty (55) |
| Cianwood, Storm | three walls of boulders; one in each moves when pushed | Chuck (60) |
| Olivine, Mineral | a lift up to girders, some cracked, to the field on the floor above | Jasmine (65) |
| Mahogany, Glacier | an ice floor to slide across (21 moves at best) | Pryce (75) |
| Blackthorn, Rising | three lava rivers; push boulders into their gaps; a lever puts them back | Clair (80) |
