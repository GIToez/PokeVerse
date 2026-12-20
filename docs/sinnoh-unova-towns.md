# Sinnoh and Unova towns: Kanto audit and design proposal

Approved with changes (2026-12-12): see Decisions. Built on the dev map (PR #439): towns, area names and wild Pokémon.

## 1. How Kanto's cities are laid out (the standard)

Audited on the dev map: every Kanto city, its Pokémon Center, Poké Mart, Gym and houses.

| City | Houses | Pokémon Center | Mart | Gym | Paving | Shape |
| --- | --- | --- | --- | --- | --- | --- |
| Pallet | 10 | small | yes | – | dirt | hamlet, lab, farms round it |
| Viridian | 22 | big | yes | yes, at the edge | gray stone | plaza round the Center, streets out |
| Pewter | 29 | big | yes | yes, north side | dirt | Center in the middle, museum |
| Cerulean | 17 | big | yes | yes, by the water | cobblestone | ring street round the Center, river |
| Celadon | 22 | big | dept. store | yes, north | gray stone | grid of big buildings |
| Saffron | 21 | big | yes | yes, east | gray stone | grid, Silph Co. |
| Lavender | 12 | big | yes | – | dark dirt | small loop, tower |
| Vermilion | 28 | big | yes | yes, south | cobblestone | grid, harbour and port |
| Fuchsia | 25 | big | yes | yes, north | dirt | Safari entrance, wooden houses |
| Cinnabar | 14 | big | yes (in Center) | yes, north | dirt | island, lab, port |

What every Kanto city does:
- **Pokémon Center in the middle**, on the main plaza or crossroads, every street leading to it.
  Two sizes: **big** (14 by 13, two floors, every city) and **small** (9 by 8, Pallet only).
- **Poké Mart anywhere in town**, on its own: in Kanto it's sometimes beside the Center, sometimes
  across town (Pallet, Lavender, Vermilion); Celadon has the department store instead.
- **Gym at the edge of town**, on its own street or square, often by the town's landmark.
- **Houses in rows along the streets**, 10 to 29 of them; the town's own paving (dirt, cobblestone,
  gray stone).
- **The landmark** (museum, tower, Silph Co., harbour, Safari gate) at the far side from the
  route the player arrives by.

Johto's cities (Violet, Goldenrod, Ecruteak, Olivine, Blackthorn, Cianwood) already have the big
Center and a Mart of their own on the dev map (`scripts/mapper/edit_johto_centers.py`); its small
towns keep the small one.

## 2. Rules for Sinnoh and Unova

- **Big Pokémon Center** in every city and every gym town; **small Center** in the small towns.
- **A Poké Mart** where the games have one (every city, some small towns: see Decisions), a
  separate building (our premade Kanto Mart, in Unova too), placed anywhere in town on its own:
  it does not need to be near the Center.
- **Gym** in the eight gym towns of each region, at the edge, as in the games.
- **Each town copies a Kanto city's style** (houses, paving), chosen by what the town is like.
- **Landmarks from the games**, using existing Kanto buildings where one fits (towers, museums,
  harbours, stores), others as new builds later.
- **Ports** where the boats will dock: Canalave and Snowpoint (Sinnoh), Castelia and Undella
  (Unova), plus the local ferries.

## 3. Sinnoh

| Town | Size | Center | Mart | Gym | Style from | Landmarks from the games |
| --- | --- | --- | --- | --- | --- | --- |
| Twinleaf | small | small | – | – | Pallet | player's and rival's houses, by Lake Verity |
| Sandgem | small | small | yes | – | Pallet | Professor Rowan's lab, beach |
| Jubilife | big | big | yes | – | Saffron | Jubilife TV, Pokétch Co., Trainers' School, GTS |
| Canalave | city | big | yes | Byron | Vermilion | harbour (port), Canalave Library, canal and drawbridge |
| Oreburgh | city | big | yes | Roark | Pewter | coal mine, Mining Museum |
| Floaroma | small | small | yes | – | Pallet | flower meadows, flower shop |
| Eterna | city | big | yes | Gardenia | Celadon | Galactic Building, cycle shop, Dialga/Palkia statue |
| Hearthome | big | big | yes | Fantina | Celadon | Contest Hall, Amity Square, Poffin House |
| Solaceon | small | small | yes | – | Lavender | Day Care, Solaceon Ruins, Pokémon News Press |
| Veilstone | big | big | dept. store | Maylene | Saffron | Department Store, Game Corner, Galactic HQ |
| Pastoria | city | big | yes | Crasher Wake | Fuchsia | Great Marsh gate |
| Celestic | small | small | – | – | Lavender | Celestic Ruins shrine, Elder's house |
| Snowpoint | city | big | yes | Candice | Vermilion (snowy) | harbour (port), Snowpoint Temple |
| Sunyshore | city | big | yes | Volkner | Vermilion | Vista Lighthouse, solar walkways, market |
| Valor Lakefront | small | small | – | – | Cerulean | Hotel Grand Lake, restaurant |
| Pokémon League | – | big (in the League) | yes | Elite Four | – | the League building |
| Fight Area | small | big | – | – | Vermilion | Battle Park, harbour (S.S. Spiral) |
| Survival Area | small | small | – | – | Lavender | Battleground |
| Resort Area | small | small | – | – | Pallet | Ribbon Syndicate villa |

## 4. Unova

| Town | Size | Center | Mart | Gym | Style from | Landmarks from the games |
| --- | --- | --- | --- | --- | --- | --- |
| Nuvema | small | small | – | – | Pallet | Professor Juniper's lab, player's house |
| Accumula | small | small | yes | – | Cerulean | plaza (Team Plasma's speech), hillside houses |
| Striaton | city | big | yes | Cilan, Chili, Cress | Celadon | Trainers' School, restaurant gym |
| Nacrene | city | big | yes | Lenora | Pewter | Nacrene Museum (the gym), warehouses, café |
| Castelia | big | big | yes | Burgh | Saffron | piers and harbour (port), Battle Company, Castelia Street |
| Nimbasa | big | big | yes | Elesa | Celadon | amusement park, Ferris wheel, stadiums, Musical theater |
| Driftveil | city | big | yes | Clay | Vermilion | market, cold storage, drawbridge |
| Mistralton | city | big | yes | Skyla | Pewter | airport and runway |
| Icirrus | city | big | yes | Brycen | Lavender (snowy) | marshes, Pokémon Fan Club |
| Opelucid | city | big | yes | Drayden | Fuchsia | dragon village, Dragonspiral Tower road |
| Lacunosa | small | small | yes | – | Lavender | the walled village |
| Undella | small | small | yes | – | Vermilion | resort beach, villa, harbour (port) |
| Black City | big | big | yes | – | Saffron | city of shops |
| Aspertia | city | big | yes | Cheren | Pewter | lookout over the bay |
| Floccesy | small | small | yes | – | Pallet | ranch nearby |
| Virbank | city | big | yes | Roxie | Vermilion | Pokéstar Studios, factory complex |
| Humilau | city | big | yes | Marlon | Vermilion | houses on stilts over the water |
| Lentimas | small | small | yes | – | Lavender | desert town, runway |
| Pokémon League | – | big (in the League) | yes | Elite Four | – | the League building |

## 5. Decisions

1. Marts are separate buildings everywhere, Unova included: our premade Kanto Mart.
2. The Mart and the Center are placed independently: the Mart can be anywhere in town, across town
   from the Center included.
3. Johto's cities have the big Pokémon Center (done: `edit_johto_centers.py`).
4. Marts where the games have them (2026-12-13: "a mart in every big town, mimic the games"):
   every city, and the small towns the games give one (Bulbapedia's Poké Mart locations). Sinnoh:
   none in Twinleaf, Celestic, Valor Lakefront or the Battle Zone's areas; Veilstone has the
   department store. Unova's Marts are in the Pokémon Center in the games; here they are the
   separate Kanto Mart, in every town but Nuvema.
5. Landmarks are built from the map's own pieces (`scripts/mapper/landmarks.py`), not new sprites.

## 6. Names and wild Pokémon

- **Area names** (the banner on entering a place, the region's weather, the map's labels):
  `scripts/mapper/build_region_areas.py` writes `areas_sinnoh.lua` and `areas_unova.lua` from the
  map: towns from their houses and staff, routes from the layout's paths (Sinnoh's 201-230, Unova's
  1-22 with its bridges), landmarks, and "Around"/"Outskirts of" each town. Rerun it after the
  towns or routes move, then `build_map_labels.py` for the map's names.
- **Wild Pokémon** follow PokeAPI: Platinum for Sinnoh, Black 2 and White 2 for Unova
  (`fetch_region_encounters.py` writes `sinnoh_encounters.json` and `unova_encounters.json`).
  Rustling grass, dust clouds and bridge shadows count a tenth, so Audino and Excadrill stay rare.
  `build_region_spawns.py --regions Sinnoh` (then `--regions Unova`) spreads them at Kanto's
  density; the land round a town takes its nearest route's table, towns have none.
- Left for later: Tranquill isn't on the server yet; Route 10 uses Route 9's table (Route 10 is
  closed in Black 2 and White 2); Fullmoon and Newmoon Island, Pal Park, Liberty Garden and the
  Battle Zone's towns have no wild Pokémon; fishing still uses Kanto's pool in both regions
  (`043-fishing.lua`); no starter grounds yet for Turtwig, Chimchar, Piplup, Snivy, Tepig or
  Oshawott.

## 7. Harbours

`scripts/mapper/build_region_ports.py` copies an existing harbour onto the coast nearest each port
town, tile for tile with every floor, a different one for each port, paves a small square at the
foot of its stairs and a path from there to the town's streets, and snows over the grass round
Snowpoint. `scripts/mapper/link_ports.py` then gives every captain every port: a captain's own trips
stay as they were, a missing port is added the way most captains list it, a new port for 250 and
open to everyone.

| Port | Harbour copied | Captain |
| --- | --- | --- |
| Castelia | Cinnabar's big ship, long wooden pier | Captain Marina Pell |
| Snowpoint | Moro Island's galleon, stone pier | Captain Odette Frost |
| Canalave | Dewford's small ship, dark wooden pier | Captain Silas Harrow |
| Fight Area | Slateport's beach boat, dark wooden pier | Captain Barnaby Wake |
| Undella | Kumquat Island's galleon, pier across the beach | Captain Cyrus Holt |

Local ferries from the games (Iron Island, Fullmoon Island, Resort Area, the League, Liberty
Garden, P2 Laboratory, Humilau) are not built yet.

## 8. Fly taxis

`scripts/mapper/build_region_taxis.py` builds a taxi stand in five big cities of Hoenn, Sinnoh and
Unova, as Johto's were: Vermilion's bird stable copied near the Pokémon Center, its sign by the
gate, the way out of its open side kept clear and a path paved like the town's streets to them
(Hoenn's towns have paving no brush lays: their stands go by a street, over the grass). Each taxi
flies to its region's other four (`npc/scripts/travels.lua`). The fly taxis, Kanto's and Johto's
too, are for premium players; the boats sail for everyone.

| Region | Taxis |
| --- | --- |
| Hoenn | Rustboro, Mauville, Fallarbor (Slateport and Petalburg have no room), Lilycove, Mossdeep |
| Sinnoh | Jubilife, Eterna, Hearthome, Veilstone, Sunyshore |
| Unova | Castelia, Nimbasa, Driftveil, Opelucid, Aspertia |

## 9. Map marks and the stalls

`scripts/mapper/build_town_marks.py` writes the map marks (the pins on the minimap and the world
map, the Pokepedia map's places) of every town of Johto, Hoenn, Sinnoh and Unova: its Pokémon
Center, Poké Mart, fly taxi and ships, between the "generated town marks" lines of the client's
`game_minimap/pokeverse.lua` and the server's `026-guide.lua` (Kanto's and the Orange Islands' are
written by hand). It also puts four flying Pokémon in the stalls of every taxi stand copied from
Vermilion's, as Vermilion's has: Johto's Noctowl, Xatu, Crobat and Skarmory; Hoenn's Swellow,
Altaria, Pelipper and Tropius; Sinnoh's Staraptor, Honchkrow, Drifblim and Togekiss; Unova's
Unfezant, Braviary, Mandibuzz and Swanna. Rerun it after the taxis or harbours move.

## 10. Where new trainers start

Professor Oak's tutorial asks which region the trainer comes from and offers its three starters
(bound to the trainer, so they can't be traded or sold). Red then offers that region's towns and
recommends the games' starting town. The lists are in `lib/ps/config/startRegions.lua`.

| Region | Starters | Recommended | Other towns Red offers |
| --- | --- | --- | --- |
| Kanto | Bulbasaur, Charmander, Squirtle | Pallet | Viridian, Pewter, Cerulean, Saffron, Celadon, Vermilion, Fuchsia (as before) |
| Johto | Chikorita, Cyndaquil, Totodile | New Bark | Cherrygrove, Violet, Azalea, Goldenrod, Ecruteak, Olivine, Mahogany, Blackthorn |
| Hoenn | Treecko, Torchic, Mudkip | Littleroot | Oldale, Petalburg, Rustboro, Slateport, Mauville, Verdanturf, Fallarbor, Lavaridge, Fortree, Lilycove |
| Sinnoh | Turtwig, Chimchar, Piplup | Twinleaf | Sandgem, Jubilife, Canalave, Oreburgh, Floaroma, Eterna, Hearthome, Solaceon, Veilstone, Pastoria, Celestic, Snowpoint, Sunyshore, Valor Lakefront |
| Unova | Snivy, Tepig, Oshawott | Nuvema | the other 17 towns |

Red only offers towns a trainer can walk to from the starting town without Surf, Fly or another move
(`scripts/mapper/walkcheck.py`), which leaves out the islands: Cinnabar, Cianwood, Dewford, Mossdeep,
Sootopolis, Pacifidlog and Sinnoh's Battle Zone.

**Wild levels.** A wild Pokemon's level range belongs to its species (`minLevel`/`maxLevel` in its
monster file). Kanto's were set by hand, by how strong and how rare each Pokemon is (Rattata 1-10,
Pidgey 5-15, Geodude 15-25, Rhyhorn 35-45); Gen 2 and later were mostly 20-30, 40-50 or 85-95. Those
(544 species, not legendaries or babies) now follow Kanto: each gets the range of the Kanto Pokemon
closest to it in base stats, evolution stage and catch rate. Starter lines copy Kanto's starters
(20-30, 40-50, 85-95), the pseudo-legendary lines Dratini's (10-20, 45-55, 100) and the fossils
Kanto's fossils (20-30, 70-80). The Orange Islands stay the high-level area: their spawns of species
that got weaker keep their old level, fixed on the spawn (`level` in map-spawn.xml).

**Round the starting towns.** Like Pallet's, the wild Pokemon round New Bark, Littleroot, Twinleaf and
Nuvema (70 tiles, on the surface) are gentle: `scripts/mapper/starter_spawns.py` turns evolved ones
into their first stage and fixes their level low on the spawn (2-5 by the town, up to 4-8 at the
edge), and the early kinds of the new regions only fight back, as Pidgey and Caterpie do (`pacific`
in their monster files: Zigzagoon, Lotad, Seedot, Starly, Bidoof, Kricketot, Burmy, Patrat, Lillipup,
Pidove, Sewaddle). Run it again after `build_region_spawns.py`.

**Around the starting towns.** Within 80 tiles of every town Red offers, at least half the wild
Pokemon start at level 10 or lower and a fifth top out at 15, as around Kanto's towns (40-70%), and
none start at 40 or higher. Strong Pokemon there became their first stage (Watchog to Patrat,
Pelipper to Wingull); the rest became early Pokemon of the region with a shared type.

**Starters in the wild.** Like Kanto's, Johto's and Hoenn's, Sinnoh's and Unova's starters can be
caught away from the starting towns (36 each, levels 20-30): Turtwig near Pastoria, Chimchar near
Oreburgh, Piplup near Snowpoint, Snivy near Mistralton, Tepig in the desert near Castelia and
Oshawott near Icirrus.

## 11. Fishing and Headbutt

Like the other regions, Sinnoh and Unova have their own fishing and Headbutt Pokemon, on top of
Kanto's, which are everywhere (`043-fishing.lua`, `036-headbutt.lua`). One or two per skill tier,
ordered by their wild levels like Kanto's pools. The region comes from where the trainer stands
(`getPlayerWildRegion`, the weather's region boxes).

| Skill | Sinnoh fishing | Unova fishing | Sinnoh Headbutt | Unova Headbutt |
| --- | --- | --- | --- | --- |
| 0 | Mantyke | Tympole | Starly | Sewaddle, Venipede |
| 5 | Wingull | Ducklett | | |
| 10 | Barboach | Panpour | Burmy | Pidove |
| 15 | Finneon | Tynamo | | |
| 20 | Buizel | Basculin | Cherubi | Cottonee |
| 25 | Shellos | Frillish | Combee | Woobat |
| 30 | Remoraid | Shellos | Buneary | Karrablast |
| 35 | Chinchou | Palpitoad | Staravia | Deerling |
| 40 | Bibarel | Wailmer | Aipom | Swadloon, Whirlipede |
| 45 | Lumineon | Jellicent | Wormadam | Sawsbuck |
| 50 | Floatzel, Octillery | Simipour, Eelektrik | Mothim | Escavalier |
| 55 | | | Lopunny | Unfezant |
| 60 | Gastrodon, Whiscash | Alomomola, Stunfisk | Vespiquen | Scolipede |
| 65 | | | Heracross | Braviary |
| 70 | Pelipper | Swanna | Ambipom | Leavanny |
| 75 | Mantine | Seismitoad | Staraptor | |
| 80 | | Eelektross | Honchkrow | |

The Angler's fishing guide has Sinnoh and Unova tabs (a client release; older clients keep their
four tabs).

## 12. Cave Pokemon

The caves under Sinnoh's and Unova's routes and towns (region_caves.py) have the Pokemon of the
cave their games have there (`build_region_spawns.py --regions Sinnoh --below-only`, then Unova):
Mt. Coronet under Routes 208, 210, 211, 215 and 216 and the towns beside them, Wayward Cave under
Route 206, Oreburgh Mine under Oreburgh, Ravaged Path under Routes 205 and 214, Victory Road under
Route 223, Stark Mountain round the Battle Zone, Unown under Solaceon; Mistralton Cave under Unova's
Route 6, Twist Mountain under Route 7, Giant Chasm under Route 22, Seaside Cave round Humilau and
Wellspring Cave round Nacrene. Each floor deeper is one evolution step further on, at the caves'
rate (20 per 1,000 tiles). Only floors 8 and deeper are redone: 610 Pokemon (Sinnoh 403, Unova 207).

## 13. Sea hunts

Three underwater hunts, made like Kanto's Sea Fish and Sea Cold (`scripts/mapper/build_sea_hunts.py`):
a seabed one floor down under open sea, with a smaller deep floor under it, Kanto's seabed ground,
algae, debris and stones, ringed by earth with its dirt-wall edge. Kanto's dive spots take trainers
down and up: a whirlpool on the water (8632; the Oxygen Mask and a Pokemon that can Dive) lands them
one tile up and left of the ocean floor (13291) under it, which takes them back up.

| Hunt | Where | Floor 8 | Floor 9 | Dive spots |
| --- | --- | --- | --- | --- |
| Undella Bay / Abyssal Ruins | the bay east of Undella | 4,923 tiles, 39 Pokemon | 2,071 tiles, 17 Pokemon, broken buildings | 4 + 2 |
| Snowpoint Frozen Sea | north-east of Snowpoint's harbour | 4,992, 40 | 2,073, 17 | 3 + 2 |
| Sunyshore Coast | south-east of Sunyshore | 4,960, 40 | 2,067, 17 | 3 + 2 |
| Whirl Islands (Johto) | round the islets east of the main island | 2,736, 22 | 1,040, 8 (Whirl Islands Depths) | 4 + 1 |

The Abyssal Ruins' floor has the remains of buildings: rectangles of broken stone wall with most of
the wall gone, fallen columns, rubble. Pieces that would wall off part of a floor are left out, and a
walk test reaches every dive spot from each floor's landing.

The Whirl Islands' seabed is built round the islets in bands (`islets` shape), and keeps 8 tiles
clear of the islands' caves on floors 8 and 9, so the sea and the caves never run into each other.

### The Whirl Islands' caves

`scripts/mapper/build_whirl_caves.py` (run it before the Whirl Islands sea hunt) gives the islands
their caves as in the games, joining up a floor further down at Lugia's chamber:

- **Entrances** sit flush in the foot of a south-facing rock face, as every Kanto entrance does
  (459 + 8260 + 8202 on the surface, the stone ramp 1392 with its top half 1393 below). The main
  island's south-west entrance has it in place of the old Johto hole; the north-east islet gets one
  copied whole from a working entrance (656,1218,7), with a gap in the rocky shore so a trainer can
  surf up to it. The main island's old north entrance, a hole on the rock's north side where the
  rock drew over it, is filled in.
- **Floor 8**: the main island's own cave, and a small chamber under the islet.
- **Ways down**: the islands' own hole (6130) with grey stone stairs (7924) a tile north below it.
- **Floor 9**: a cave in the islands' grey style (mountain-top ground, mountain rock with its
  boulder edge, no Kanto dirt) joining the ways down, with side passages and chambers, running west
  to Lugia's chamber (no wild Pokemon there). Zubat, Golbat, Seel, Krabby, Horsea, Slowpoke and
  Shellder elsewhere: 21 on its open floor.

A walk test reaches Lugia's chamber from the water (by the islet) and from the main island's path,
and back out through both entrances.

## 14. City sewers

Every walkable gym city gets a sewer under it as Kanto's do (`scripts/mapper/build_city_sewers.py`):
one of Kanto's seven culverts (Pewter, Cerulean, Celadon, Saffron, Viridian, Vermilion,
Fuchsia) copied whole on the two floors below the town, the cities taking them in turn so
neighbouring towns don't share a plan (where a town's turn doesn't fit, the smallest that does).
Trainers get in as in Kanto, by a sewer grate in the street (430, used to climb down) over each of
the culvert's ladders up that comes out on open road with room round it; the ladders under a
building go. Only the culvert is copied: Kanto's neighbours (Pewter's metro station, Mt. Moon's
rock) are left behind, with earth laid round the culvert afresh. Its wild Pokemon are the region's
own at levels 3-8, on the spots Kanto's culvert has them; Kanto's trainers in it are left out.

| City | Region | Culvert | Street grates | Pokemon |
|---|---|---|---|---|
| Violet | Johto | Pewter | 3 | 75 |
| Azalea | Johto | Cerulean | 2 | 76 |
| Goldenrod | Johto | Celadon | 3 | 88 |
| Ecruteak | Johto | Saffron | 4 | 103 |
| Olivine | Johto | Viridian | 2 | 57 |
| Blackthorn | Johto | Fuchsia | 3 | 76 |
| Rustboro | Hoenn | Pewter | 2 | 75 |
| Mauville | Hoenn | Celadon | 2 | 88 |
| Lilycove | Hoenn | Viridian | 2 | 57 |
| Eterna | Sinnoh | Pewter | 2 | 75 |
| Hearthome | Sinnoh | Cerulean | 2 | 76 |
| Veilstone | Sinnoh | Celadon | 2 | 88 |
| Pastoria | Sinnoh | Saffron | 3 | 103 |
| Canalave | Sinnoh | Viridian | 2 | 57 |
| Snowpoint | Sinnoh | Vermilion | 2 | 87 |
| Sunyshore | Sinnoh | Fuchsia | 2 | 76 |
| Striaton | Unova | Pewter | 2 | 75 |
| Nacrene | Unova | Viridian | 2 | 57 |
| Castelia | Unova | Celadon | 2 | 88 |
| Nimbasa | Unova | Viridian | 2 | 57 |
| Driftveil | Unova | Viridian | 2 | 57 |
| Mistralton | Unova | Vermilion | 2 | 87 |
| Icirrus | Unova | Fuchsia | 4 | 76 |
| Opelucid | Unova | Pewter | 3 | 75 |
| Aspertia | Unova | Cerulean | 2 | 76 |
| Virbank | Unova | Celadon | 1 | 88 |
| Humilau | Unova | Saffron | 4 | 103 |

No room, so no sewer: Mahogany (the Rocket Hideout takes its underground, as in the games) and
Oreburgh (its mine); Petalburg, Lavaridge and Fortree, which stand on a raised floor too small to
hide a culvert under (only the solid rock under a raised town's ground is used, never what is seen
from its edge).

The sewer Pokemon, by region (Kanto's culvert Pokemon, in their places):

| Kanto | Johto | Hoenn | Sinnoh | Unova |
|---|---|---|---|---|
| Rattata | Rattata, Sentret | Zigzagoon, Poochyena | Bidoof, Glameow | Patrat, Purrloin |
| Zubat | Zubat | Zubat, Whismur | Zubat | Woobat |
| Abra | Abra | Ralts | Abra | Munna |
| Ekans | Koffing, Spinarak | Gulpin, Koffing | Stunky, Croagunk | Venipede, Trubbish |
| Grimer | Grimer | Grimer | Grimer | Trubbish |

## 15. Story caves, deeper

Kanto's story caves run several floors deep; the new regions' were one floor under their mountain.
`scripts/mapper/build_story_caves.py` gives each the floors its game has below: a way down in the
far chamber of the cave's deepest floor, and under it a new floor (a way wandering off through the
rock, with side passages and chambers, as region_caves.py makes them), then the next floor's way
down in that floor's last chamber. Each new floor has the Pokemon of the game's floor it stands for
(PokeAPI's tables), at Kanto's cave rate.

The way down depends on who goes there: a floor for new trainers (its Pokemon's lowest level under
30 on average) has stairs, Kanto's ringed hole with its earthen stairs under it; a floor for strong
trainers has Kanto's hole in the cave dirt (8256) with a rope spot (384) under it, to climb back
with a rope (sold at the Marts). In the grey mountain caves the same go in grey: Johto's hole (6130)
with grey stone stairs (7924) under it, or Johto's hole with the grey caves' own rope spot (34867,
Kanto's rope spot drawn in the grey cave floor: scripts/art/rope/grey-rope-spot.png).

| Cave | New floors | Way down | Walkable tiles | Pokemon |
|---|---|---|---|---|
| Oreburgh Mine | 10 (B1F) | stairs | 2,667 | 53: Geodude, Zubat, Onix |
| Oreburgh Gate | 9 (B1F) | stairs | 1,840 | 37: Zubat, Psyduck, Geodude, Golbat |
| Ravaged Path | 9 | stairs | 1,547 | 31: Zubat, Psyduck |
| Wayward Cave | 10 (B1F) | stairs | 3,364 | 67: Gible, Onix, Bronzor, Geodude, Zubat |
| Iron Island | 10, 11, 12 (B1F-B3F) | rope | 2,640, 1,836, 2,467 | 139: Graveler, Golbat, Onix, Steelix, Mawile, Sableye |
| Mt. Coronet | 10 (B1F), 11, 12 (5F, 6F) | stairs, then rope | 3,151, 2,610, 424 | 123: Graveler, Meditite, Medicham, Bronzor, Bronzong, Clefairy |
| Twist Mountain (Unova) | 10, 11 (B1F-3F) | rope | 2,839, 2,776 | 113: Boldore, Gurdurr, Beartic, Heatmor, Cryogonal |
| Chargestone Cave (Unova) | 10 (B2F) | stairs | 2,343 | 47: Joltik, Klink, Ferroseed, Drilbur, Nosepass |
| Wellspring Cave (Unova) | 9 | stairs | 1,535 | 31: Boldore, Woobat, Excadrill |
| Mistralton Cave (Unova) | 11, 12 | stairs | 2,586, 2,748 | 107: Boldore, Woobat, Aron, Axew, Drilbur |
| Granite Cave (Hoenn) | 10 (B2F) | stairs | 2,454 | 49: Aron, Zubat, Sableye, Abra, Mawile |
| Rusturf Tunnel (Hoenn) | 10 | stairs | 2,102 | 42: Whismur |
| Shoal Cave (Hoenn) | 9 (ice room) | stairs | 1,750 | 35: Spheal, Zubat, Snorunt, Golbat |
| Dark Cave (Johto) | 9 | stairs | 2,219 | 44: Geodude, Zubat, Graveler, Wobbuffet, Golbat |
| Mt. Mortar (Johto) | 9 (B1F), 10 (2F) | stairs, then rope | 2,474, 3,142 | 112: Zubat, Rattata, Machop, Geodude, Graveler, Machoke |
| Ice Path (Johto) | 9, 10 (B2F, B3F) | stairs | 2,011, 2,005 | 80: Swinub, Golbat, Zubat, Delibird, Jynx |
| Tohjo Falls (Johto) | 9 | stairs | 2,181 | 44: Raticate, Zubat, Golbat, Slowpoke, Rattata |

Seaside Cave (Unova) has no floor under it yet: the rock below it is taken by the floors already
there.

### End-game caves

The end-game caves get their game's deepest floors the same way, all for strong trainers (holes and
rope spots). They are meant for trainers with their region's 8 badges, once its gyms exist.

| Cave | New floors | Walkable tiles | Pokemon |
|---|---|---|---|
| Victory Road (Sinnoh, under Route 223) | 9, 10 (B1F, inside B1F) | 3,498, 2,410 | 118: Azumarill, Floatzel, Graveler, Golbat, Onix, Dewgong |
| Turnback Cave (Sinnoh) | 10, 11, 12 (between and after the pillars) | 2,755, 1,809, 2,266 | 136: Haunter, Dusclops, Golbat, Chingling, Chimecho, Bronzor, Bronzong |
| Giant Chasm (Unova) | 10, 11 (forest cave, main) | 2,164, 2,500 | 93: Piloswine, Clefairy, Ditto, Lunatone, Metang, Sneasel, Vanillish, Excadrill |
| Mt. Silver Cave (Johto) | 9, 10 (2F, 3F) | 2,645, 3,138 | 116: Quagsire, Sneasel, Donphan, Golduck, Ursaring |
| Stark Mountain (Sinnoh), new | 8 (entrance), 9, 10 (inside) | 3,109, 2,346, 2,414 | 157: Magcargo, Graveler, Weezing, Golbat, Rhydon |
| Victory Road (Unova), new | 8, 9, 10 (7F) | 3,423, 1,606, 2,797 (stairs) | 156: Boldore, Excadrill |

Stark Mountain and Unova's Victory Road had no cave: `scripts/mapper/build_endgame_caves.py` sets
Kanto's cave entrance flush in a south-facing rock face (Stark Mountain at the top of the dirt path
on its south foot, 1557,2644; Victory Road in the rock over the Pokemon League's ground, 850,133),
clears the ground in front of it (only the rock edge's flat half, no boulders, trees or logs), puts
Kanto's ramp under it and a grey cave on floor 8; build_story_caves.py adds the floors below.

Giant Chasm's floor 9 is reached by its own way in from outside, so its anchor is on floor 9.
Not built: Hoenn's Victory Road and Sky Pillar (Ever Grande is open sea on the map), Dragon's Den
(water Pokemon only in the games; Dragon Holy Land stands for it), Spear Pillar (already on Mt.
Coronet's top).

### Legendaries

Sinnoh's and Unova's legendaries live in their regions like the others (systems/078-wildLegendaries.lua),
with these places as their homes:

| Legendary | How it moves | Home |
|---|---|---|
| Uxie, Mesprit, Azelf (the lake guardians, a set) | Uxie and Azelf keep to their zone, Mesprit roams | Snowpoint, Twinleaf and Sandgem, Valor Lakefront |
| Heatran | stays in its cave | Stark Mountain |
| Regigigas (major) | asleep until woken | Snowpoint |
| Cresselia, Darkrai (mythical) | flies; teleports | Canalave |
| Giratina (major) | stays in its cave | Turnback Cave |
| Dialga, Palkia (major) | keep to their zone | Spear Pillar, Celestic, Route 211 |
| Shaymin (mythical) | in disguise | Floaroma, Eterna Forest |
| Manaphy (mythical) | swims the coasts | Sunyshore, Pastoria |
| Cobalion, Terrakion, Virizion (the Swords of Justice, a set) | roam | Mistralton, Opelucid, Pinwheel Forest |
| Tornadus, Thundurus, Landorus (the Forces of Nature, a set) | the first two fly (more in storms), Landorus roams | Undella, Route 7 |
| Reshiram, Zekrom (major) | fly | Dragonspiral Tower, Icirrus, Opelucid |
| Kyurem (major) | stays in its cave | Giant Chasm |
| Victini, Keldeo, Meloetta (mythical) | teleport; in disguise | Castelia, Moor of Icirrus, Nimbasa |

Dialga with Palkia, Reshiram with Zekrom and Tornadus with Thundurus in the same or next zones change
the weather there, as Groudon and Kyogre do. With twice the regions, up to 3 scheduled legendaries are
out at once (was 2). make-legendary-anchors.py now knows Sinnoh's and Unova's boxes and area names
(their points were counted as Hoenn's or Kanto's before).

## Work in progress

- **Vista Lighthouse (Sunyshore): WIP, finish after the towns.** `landmarks.lighthouse()` builds it
  from Kanto's big Center: the Center's shell as the base, a 5-wide white tower of the Centers' wall
  faces with bevelled corners up its height, a 7-wide ring of windows (the observation deck, one
  tile right and down from the tower, telescopes), a Center-style roof with a red rounded cap,
  stairs inside. Not on the dev map yet (only previewed). Still to do: the cliff and the path up
  to the door; the red stripes and white roof edges need new recoloured pieces (a client release);
  the small grey square in the cap's middle; a walk test from the door to the deck.
