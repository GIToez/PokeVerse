# Main story quests of the new regions

Each region's main story is told with the anime's people, part by part like Kanto's. The quests are
in `core/server/data/lib/ps/config/storyQuests.lua` (merged into the quests in
`systems/002-quest.lua`); where everyone stands is in `storyPlaces.lua`, written by
`scripts/mapper/build_story_quests.py`, which also puts the NPCs and the story spots on the map.
Their quest log entries are in `data/XML/quests.xml`, between the story quests marks.

## Building blocks

- **Quest givers** use `quest_default.lua`. Ash Ketchum keeps his name in every region: his quests
  there are added after his Kanto ones and only start and finish at their own `startPosition`.
  The companions have full names (Misty Waterflower, Brock Harrison) so the Kanto gym leaders keep theirs.
- **Story trainers** (`StoryTrainers`, `npc/scripts/npcbattle_story.lua`) battle once, only while
  their quest is under way (`required`), and say `idle`, `intro` or `after` depending on where the
  trainer is. A trainer can need others beaten first (Proton after his grunts).
- **Story spots** (`StoryTiles`) are activation tiles (item 23563) with an action id from 44100:
  walking onto one while its quest is under way finishes the step and can hand over an item (again,
  if it was lost). A spot can need another first (the Bell Tower needs the Silver Wing).
- Every quest lists its `steps` (a battle or a storage, with its place), so the quest log's Go there
  leads the way and shows the progress.

Storages: quests 44000-44099 (Johto 44000+, Hoenn 44020+, Sinnoh 44040+, Unova 44060+), spot action ids
44100-44199 (by tens the same way), trainers 44500-44999 (two each).
Items (drawn with existing sprites): mystery egg 34868, rocket orders 34869, red scale 34870,
silver wing 34871, rainbow wing 34872.

## Johto

| Part | Giver, where | Level | What to do |
| --- | --- | --- | --- |
| #01 The Mystery Egg | Ash Ketchum, New Bark | 8 | Mr. Pokemon (house north of Cherrygrove) gives the egg; beat Silver in Cherrygrove's north square |
| #02 Slowpoke Well | Brock Harrison, Azalea | 15 | Down the trapdoor by the well: beat two grunts and Executive Proton |
| #03 Tails for Sale | Misty Waterflower, Goldenrod | 28 | Beat the shady salesman west of the fountain (he drops the Rocket orders) |
| #04 The Red Gyarados | Ash Ketchum, Lake of Rage | 33, 35 | Find the red scale on the west shore; then beat the grunt and Executive Petrel in the hideout under Mahogany |
| #05 The Radio Tower | Ash Ketchum, Goldenrod | 40 | Climb the tower: a grunt, Executive Ariana, Executive Archer at the top |
| #06 The Legendary Bird | Ash Ketchum, then Misty Waterflower, Ecruteak | 48, 50 | Beat Eusine in the Burned Tower; find the Silver Wing in the I.S.S. Raspberry's cabin and ring the Bell Tower's bells |

Each part needs the one before.

## Hoenn

Team Magma and Team Aqua, with May, Max, Brock and Ash. The hideouts are built by
`scripts/mapper/build_story_buildings.py` from Kanto's Rocket Hideout (four floors): Magma's through a
cave in the cliff east of Jagged Pass, Aqua's through a cave in Lilycove's east sea cliff (Surf). The
map has no Weather Institute or Seafloor Cavern yet, so those parts are on Route 119 and in the cave
under Sootopolis.

| Part | Giver, where | Level | What to do |
| --- | --- | --- | --- |
| #01 The Devon Goods | May Maple, Rustboro | 12 | Beat the Aqua grunt in Rusturf Tunnel; take the Devon Goods to Captain Stern in Slateport |
| #02 The Meteorite | Max Maple, Fallarbor | 23 | Beat the Magma grunt in Meteor Falls and Admin Tabitha on Mt. Chimney's summit |
| #03 The Weather Research | Brock Harrison, Route 119 | 28 | Beat an Aqua grunt and Admin Shelly on the route |
| #04 Mt. Pyre's Orbs | May Maple, Mt. Pyre | 36 | Past a Magma and an Aqua grunt to the summit's altar: the orbs are gone |
| #05 The Hideouts | Ash Ketchum, Lilycove | 40 | Beat Admin Courtney and Admin Matt on their hideouts' bottom floors |
| #06 Under Sootopolis | Ash Ketchum, Sootopolis | 50 | Beat Maxie and Archie in the cave and reach its far end |

Items: devon goods 34873, meteorite 34874.

## Sinnoh

Team Galactic, with Dawn, Brock, Looker, Ash and Cynthia. The Galactic HQ (also from Kanto's Rocket
Hideout) is under Veilstone, reached by a warp in the house on the city's north side. The map has no
Galactic Building, so Jupiter is met in Eterna Forest; the lakes are the shores west of
Twinleaf (Verity), north of Valor Lakefront (Valor) and by Snowpoint (Acuity).

| Part | Giver, where | Level | What to do |
| --- | --- | --- | --- |
| #01 The Valley Windworks | Dawn Berlitz, Floaroma | 12 | Beat a grunt and Commander Mars at the windworks |
| #02 The Moon's Clefairy | Brock Harrison, Eterna | 18 | Beat a grunt and Commander Jupiter in Eterna Forest |
| #03 The Three Lakes | Dawn Berlitz, Sandgem | 36 | Check Lake Verity and Lake Acuity, beat Commander Saturn at Lake Valor |
| #04 The Prisoners | Looker, Veilstone | 44 | Beat a grunt and Charon in the Galactic HQ under Veilstone |
| #05 Spear Pillar | Ash Ketchum, Celestic | 50 | Beat a grunt on Mt. Coronet and Cyrus at Spear Pillar |
| #06 The Torn World | Cynthia, Turnback Cave | 70 | Reach the bottom floor of Turnback Cave |

## Unova

Team Plasma's return (Black 2 and White 2), with Iris, Cilan and Ash. The map has no Castelia sewers
or Plasma Frigate, so the grunts are met in Castelia's streets and on the cliffs west of Driftveil,
where the frigate lies at anchor. Cilan is "Connoisseur Cilan" and Iris is "Iris", so the gym
leaders can keep their own names.

| Part | Giver, where | Level | What to do |
| --- | --- | --- | --- |
| #01 The Stolen Purrloin | Iris, Aspertia | 10 | Beat the grunts in Floccesy and Virbank |
| #02 Plasma in Castelia | Connoisseur Cilan, Castelia | 22 | Beat a grunt and the Shadow Triad's agent by the piers |
| #03 The Relic Castle | Ash Ketchum, Driftveil | 28 | Beat the grunt at the Relic Castle and search inside |
| #04 The Plasma Frigate | Connoisseur Cilan, north of Driftveil | 38 | Beat a grunt and Sage Zinzolin on the cliffs west of Driftveil |
| #05 Opelucid Frozen | Iris, Opelucid | 48 | Beat a grunt and Colress |
| #06 The Giant Chasm | Ash Ketchum, Humilau | 60 | Beat Ghetsis at the chasm and reach Kyurem's lair on its deepest floor |

## Outfit addons in every region

Kanto's four outfit addon givers (Stiller, Roman, Julia, Abi) each have a stand-in in a big city of
every region, giving the very same quests (`QUEST_ALIASES` in `config/questAliases.lua`, like Oak's
missions in every starting town): an addon half done in Kanto can be finished in Unova. They stand
together: Goldenrod (Sachiko, Kenji, Haru, Aiko), Lilycove (Marisol, Dario, Talia, Nerissa),
Hearthome (Odette, Viggo, Linnea, Ingrid) and Castelia (Vivienne, Rex, Marlowe, Zara). The quest
log's Go there leads to the nearest one.

## Regional Pokédex

Each region's professor has an aide by them in the lab (Aide Nora with Elm, Aide Wesley with Birch,
Aide Penny with Rowan, Aide Kemal with Juniper) asking for that region's own Pokemon in the Pokedex,
by national number (`getPlayerRegionDexed`): five steps each, up to most of the region (Johto 90 of
100, Hoenn 120 of 135, Sinnoh 95 of 107, Unova 140 of 156), with experience, Ultra Balls and
potions. Storages 44080-44099.

## Exploration

Each region's story caves, deepened by `build_story_caves.py`, get a quest: someone in the town by
the cave asks you to reach the spot in the far chamber of its deepest floor (`EXPLORATIONS` in
`storyQuests.lua`, places in `build_story_quests.py`), and in four of them a trainer waits there.
Storages 44200-44299 (the quest, then its spot), spots 44140-44199, trainers 44700-44799.

| Region | Cave | Giver, town | Level | Trainer |
| --- | --- | --- | --- | --- |
| Johto | Mt. Mortar | Karate Student Koji, Mahogany | 40 | Karate King Kiyo |
| Johto | Ice Path | Guide Yuki, Blackthorn | 35 | |
| Johto | Dark Cave | Hiker Dunn, Violet | 18 | |
| Johto | Mt. Silver Cave | Ranger Sora, Mt. Silver | 70 | Pokemon Trainer Red |
| Hoenn | Granite Cave | Hiker Rocco, Dewford | 20 | Steven Stone |
| Hoenn | Shoal Cave | Shell Bell Maker, Mossdeep | 40 | |
| Hoenn | Rusturf Tunnel | Hiker Mike, Verdanturf | 15 | |
| Sinnoh | Stark Mountain | Survival Guide Ona, Survival Area | 70 | Buck |
| Sinnoh | Victory Road | Ace Trainer Hal, Survival Area | 65 | |
| Unova | Chargestone Cave | Cedric Juniper, Mistralton | 30 | |
| Unova | Twist Mountain | Hiker Brann, Icirrus | 40 | |
| Unova | Mistralton Cave | Ranger Fae, Mistralton | 45 | |
| Unova | Wellspring Cave | Hiker Tod, Nacrene | 15 | |
