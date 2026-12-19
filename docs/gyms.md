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

### Hoenn (Omega Ruby and Alpha Sapphire)

| # | Town | Leader | Type | Badge | Puzzle |
| --- | --- | --- | --- | --- | --- |
| 1 | Rustboro | Roxanne | Rock | Stone | a stone-pillar maze with a rock quiz on the boards |
| 2 | Dewford | Brawly | Fighting | Knuckle | darkness: each trainer beaten lights the way on and opens the gate |
| 3 | Mauville | Wattson | Electric | Dynamo | levers switch the laser barriers |
| 4 | Lavaridge | Flannery | Fire | Heat | hot-spring vents in the sand warp you between basins |
| 5 | Petalburg | Norman | Normal | Balance | rooms of doors (Speed, Accuracy, Defense...), each with a trainer |
| 6 | Fortree | Winona | Flying | Feather | turnstiles over the walkways |
| 7 | Mossdeep | Tate & Liza | Psychic | Mind | warp pads between floating platforms |
| 8 | Sootopolis | Juan | Water | Rain | cracked ice: cross every tile to open the stairs |

### Sinnoh (Platinum)

| # | Town | Leader | Type | Badge | Puzzle |
| --- | --- | --- | --- | --- | --- |
| 1 | Oreburgh | Roark | Rock | Coal | the mine's ledges and lifts |
| 2 | Eterna | Gardenia | Grass | Forest | the clock: levers turn its hands (barriers) |
| 3 | Veilstone | Maylene | Fighting | Cobble | punching bags (boulders) to push out of the way |
| 4 | Pastoria | Crasher Wake | Water | Fen | buttons raise and lower the water (bridges) |
| 5 | Hearthome | Fantina | Ghost | Relic | dark rooms of quiz doors |
| 6 | Canalave | Byron | Steel | Mine | lifts between the platforms |
| 7 | Snowpoint | Candice | Ice | Icicle | ice and snowballs to slide around |
| 8 | Sunyshore | Volkner | Electric | Beacon | gear bridges turned by switches |

### Unova (Black and White, Black 2 and White 2)

| # | Town | Leader | Type | Badge | Puzzle |
| --- | --- | --- | --- | --- | --- |
| 1 | Aspertia | Cheren | Normal | Basic | a straight hall with trainer gates |
| 2 | Striaton | Cilan, Chili, Cress | Grass, Fire, Water | Trio | curtains and quiz switches |
| 3 | Virbank | Roxie | Poison | Toxic | the club: trainer gates past the stage |
| 4 | Nacrene | Lenora | Normal | Basic (BW) | the library: the right book opens the hidden stairs |
| 5 | Castelia | Burgh | Bug | Insect | honey walls to break through |
| 6 | Nimbasa | Elesa | Electric | Bolt | coaster tracks switched by levers |
| 7 | Driftveil | Clay | Ground | Quake | mine lifts |
| 8 | Mistralton | Skyla | Flying | Jet | cannons (warp pads) across the hangar |
| 9 | Icirrus | Brycen | Ice | Freeze | ice to slide on |
| 10 | Opelucid | Drayden | Dragon | Legend | the dragon heads: levers swing the bridges |
| 11 | Humilau | Marlon | Water | Wave | floating platforms joined by trainer gates |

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

## Order

1. Shared mechanics (scripts) and the interior builder (`scripts/mapper/build_gyms.py`).
2. Johto's seven, then Hoenn, Sinnoh, Unova: a PR per region, screenshots of each gym.
3. Badges, portraits and bands as each region's gyms are done.
