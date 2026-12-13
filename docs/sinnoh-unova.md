# Sinnoh and Unova

The plan for the next two regions, approved on 2026-12-09. Nothing is on the map yet: the build
happens in phases on the dev map, like Johto, and each phase is published on its own.

![Where they go](concepts/regions/world-concept.png)

## Decisions

- **Shapes follow the official region art.** Sinnoh follows Platinum's art and Unova follows Black
  and White's. The coastlines are traced from the art. Where the art is cut off at its edges, the land
  carries on to a coast of its own. Clouds in the art are not land.
- **Each region is its own island**, with sea all round:
  - Sinnoh has Battle Zone and Lily of the Valley Island (the League island) off its north-east.
  - Unova is three islands split by its two rivers and joined by five bridges: Tubeline, Village,
    Driftveil Drawbridge, Marvelous and Skyarrow.
- **Kanto is the template.** Towns, routes and the look are built the way Kanto's are, the same as
  Johto. Sizes are set by what each region holds compared with Kanto (10 towns and 25 routes, about
  635,000 land tiles):

  | Region | Holds | Land tiles | Size | Where |
  | --- | --- | --- | --- | --- |
  | Kanto | 10 towns, 25 routes | ~635,000 | ~1,240 × 820 | |
  | Sinnoh | 14 towns, 3 Battle Zone areas, 30 routes | ~850,000 (1.3×) | ~1,580 × 1,170 | South of Hoenn, x 397–1977, y 2399–3565 |
  | Unova | 19 towns (Black/White and Black 2/White 2), 23 routes | ~760,000 (1.2×) | ~1,330 × 850 | North-west, beside Johto, x 69–1396, y 59–907 |

- **The games' layout, checked against Bulbapedia:**
  - **Routes:** they join the towns as in Platinum and Black 2/White 2.
  - **Boats** where the games use water or ferries:
    - Sinnoh: Canalave to Iron Island and to Fullmoon Island, Sandgem to Pal Park (Routes 219–221),
      Snowpoint to Fight Area, Fight Area to Resort Area (Route 230), and Sunyshore to the League
      (Route 223).
    - Unova: Virbank to Castelia, Castelia to Liberty Garden, and Undella to Humilau and to the
      P2 Laboratory.
  - **Placements:**
    - Turnback Cave is at Sendoff Spring.
    - Humilau is in the north-east, with Route 22 to Giant Chasm.
    - Lentimas is reached from Undella through Reversal Mountain.
    - Dragonspiral Tower is north of Icirrus.
    - Anville Town is in the north-west.
- **Few anime places, as in Kanto.** Kanto has none, so only a handful of anime places stay, each
  with a job:
  - **Sinnoh:**
    - Lily of the Valley Island is the name of the League island, with its stadium on the south end.
    - Alamos Town is a home for a Darkrai event.
  - **Unova:**
    - The Village of Dragons, near Opelucid, is a home for Dragon types.
    - Milos Island, off Driftveil, is for the Forces of Nature.
    - The White Ruins, by Dragonspiral, are tied to the dragon legendaries.
  - Empty land stays open country for routes and wild Pokémon.
- **Secret island.** A round island shaped like a Poké Ball sits in the lake at the middle of
  Unova's Entralink forest: red on top, white below, with a dark band and a button across the middle.
- **Map size.** Sinnoh's southern tip runs past the bottom of today's map (row 3541), so the build
  adds 200 rows at the bottom. Nothing that is already on the map moves.
- **Region boxes.** `Weather.REGIONS` (`079-weather.lua`) and `make-legendary-anchors.py` find a
  region by box, in order. Unova's south (y 773–907) is inside Hoenn's box, so Unova's box goes
  before Hoenn's and Hoenn's is tightened when Unova is built.
- **Getting there.** Castelia is Unova's port toward Hoenn. Sinnoh's port is Canalave or Sunyshore.
  Each region is hidden until it opens.

![Sinnoh](concepts/regions/sinnoh-concept.png)
![Unova](concepts/regions/unova-concept.png)

## Phases

Each region is built in this order, one at a time, starting with Sinnoh:

1. **Land, routes and the game towns** on the dev map, by a generator like `build_johto.py`:
   ground and borders, mountains, caves, forests, snow, lakes, towns after their Kanto mirrors, and
   the boats. The region is hidden until it opens.
2. **Wild Pokémon** from the official encounter tables (Platinum, Black 2/White 2), with
   `build_region_spawns.py`.
3. **The extras:** the anime places, the secret island and their events.

## Progress

- **Phase 1, land (both regions):** `scripts/mapper/build_region.py sinnoh` and `unova` lay the land:
  ground and borders, terraced hills with ramps from the roads, mountains in tiers with uneven feet
  and a strip of land between them and the sea (Mt. Coronet up to floor 0, its north peaks snowy
  and the rest bare rock; Stark Mountain bare rock; Unova's snowy ranges), ragged snowfields with
  snowy hills, lakes, the Great Marsh, the Desert Resort, Unova's five bridges, the Poké Ball secret
  island, beaches, Kanto-style roads (`kanto_style.py`) and a clearing for each town. On the dev map
  since 2026-12-10, hidden in `hidden-regions.txt`. Unova's south coast runs past y 809, so the north
  side of Hoenn's fly barrier moved down to y 960 (Hoenn's land starts at y 998). Still to come:
  the towns' buildings, the caves, the boats, area names and the regions' fences.
- **Land audit (2026-12-10):** bridges are Kanto's: a wooden deck one floor up on pillars, railed
  both sides, square on the road, from high bank to high bank (like Nugget Bridge's north end and
  Silence Bridge): round each end the bank is raised a floor with cliffs down to the water, and the
  road climbs onto it by ordinary ramps well back from the river. A bridge with an end in a town
  (Victory Road's, by the Pokémon League) lies level with the road instead. routes run in straight legs with a turn now and then; lakes have ragged shores; each
  mountain tier's cliff wanders on its own (no even rings); the feet of the mountains and the
  snowfields' edges wave every few dozen tiles instead of running straight.
- **Mountains like Kanto's (2026-12-11):** mountain tops are mostly grass on the lower tiers, with
  more bare rock higher up; each range's summits rise to different heights (Mt. Coronet is no
  longer one even band, broad ranges have several tops with saddles between); a town is all snow
  or none (no snow patches in a town's clearing). Stark Mountain stays bare rock (a volcano).
- **Organic landscape (2026-12-11):** cliffs are thick like Kanto's (a band of rock of wandering
  width at the foot of every rise, with boulders), hills fewer and bigger with rough outlines,
  mountains in broad terraces (a tier every 16 tiles, summits from tier 2 to 5) instead of stacked
  rings, open meadows between groves and tree lines along the cliffs, patchy beaches, roads that
  turn more often with rougher edges. The rock bands' width wanders from none (a sheer drop) to a
  broad slope, snowy rock on the snowfields; a town among mountains opens on a valley along its
  roads instead of a ring of cliffs; Stark Mountain is one volcanic cone with a lava crater.
- **Caves (2026-12-11, `region_caves.py`; made Kanto's the next day):** one floor down, like Mt.
  Moon and Rock Tunnel: brown cave dirt behind dirt walls in solid earth, a way of uneven width
  with side passages (dead ends opening into chambers, passages off those, loops back), rock
  standing between passages, earth pillars in the big rooms, gravel patches, mud rock clusters and
  stones. A mouth is Kanto's hole (stairs down in cave dirt, ringed by its dirt edges) at the end
  of a ravine of the same dirt, Kanto's earthen stairs up below it.
  Where a route runs into a range and out the far side, a cave takes it underneath, a mouth in a
  ravine at each end (Sinnoh: Mt. Coronet x4, Ruin Maniac Cave on Route 214; Unova: Chargestone
  Cave, Twist Mountain, Seaside Cave on Route 13, and a pass on Route 14); the cave landmarks get
  one mouth in the nearest rock face, or under a rock mound raised for them (Sinnoh: Oreburgh Gate,
  Oreburgh Mine, Ravaged Path, Wayward Cave, Iron Island, Turnback Cave, Victory Road, Solaceon
  Ruins; Unova: Wellspring Cave, Giant Chasm, Relic Castle). Every pass is walked through end to
  end underground, and the cliffs' rock leaves room between rises, so every town of both regions
  is reached on foot from every other (walkcheck), Sinnoh's League and Battle Zone aside (by sea).
  Wild Pokémon in the caves come with the spawns (phase 2).
- **Cave sizes (2026-12-12):** the games' great caves are big (`region_caves.BIG`: Mt. Coronet,
  Victory Road, Iron Island, Turnback Cave, Wayward Cave, Oreburgh Mine, Twist Mountain,
  Chargestone Cave, Giant Chasm, Relic Castle): a side passage every 8 tiles, passages off
  passages three deep, a landmark cave running on round a wide bend, and a floor below (floor 9)
  down Kanto's hole in a far chamber, its own maze of passages. The caves a route only passes
  through stay simple (a way and a side passage or two: Oreburgh Gate, Ravaged Path, Ruin Maniac
  Cave, Seaside Cave, the unnamed passes); the rest are in between. Chargestone Cave is the pass
  under Route 6 again (a mouth where the rock is thin stands in the open). A lone cave's ravine
  gets a way on to a road, the cheapest one (over open ground where it can, through a rise only
  where it must, as a winding gully of the cave's dirt), so every cave is reached on foot
  (walkcheck), Iron Island and Victory Road aside (by sea, as in the games). Turnback Cave's runs
  down from Sendoff Spring along the cliffs to Route 214.
- **Ruins and short rock (2026-12-12):** Solaceon Ruins and Relic Castle are ruins, not caves
  (`region_caves.build_ruins`): square chambers of laid sandstone in rows under the ground,
  joined like a maze by straight passages, statues in the chambers' corners and candles on the
  walls. A route crossing less than 24 tiles of rock gets a notch cut through it for the road
  instead of a cave a few tiles long (Route 13 by Undella, Route 14), and Seaside Cave is a cave of
  its own by the coast at its landmark. Caves' mouths keep beside the roads, never on them.
- **One open world (2026-12-12, `edit_world_fence.py`, run after `build_region.py`):** the lines
  between Hoenn and Unova, Hoenn and Sinnoh, round the box of sea south of Johto, the Orange
  Islands' west side and the stub south of Johto's coast fence come out, and the gaps where the
  map had nothing (between Sinnoh and the Orange Islands, west of Hoenn) are filled with sea. One
  fence runs round the outside where the map ends (buoys on the sea, the invisible wall above), so
  players fly and surf between every region; the boats are the easy way. Kanto's, Johto's coast
  and the no-fly zones are untouched. A stray bracket of wall on floor 2 north of the Orange
  Islands goes too.
- **Johto's roads** were brought into line with Kanto's on the dev map the same day
  (`edit_johto_roads.py`).

## The concept files

`scripts/mapper/region_concept.py` draws the concept pictures and exports the builder's input to
`scripts/mapper/data/`:

- `sinnoh-concept.png` and `unova-concept.png`: one pixel per tile over the region's box (in the
  layout's `box`). The pixel value is the class: 0 sea, 1 land, 2 snow, 3 forest, 4 desert,
  5 marsh, 6 mountain, 7 snowy mountain, 8 lake.
- `sinnoh-layout.json` and `unova-layout.json`: towns (x, y, size), anime towns, landmarks, anime
  places, routes, boats, bridges, lakes and names, in map tiles.

The region art it traces is Nintendo's and is not in the repo. The exported files are, so the build
doesn't need the art.
