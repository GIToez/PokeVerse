# Townsfolk quests in Johto, Hoenn, Sinnoh and Unova

`scripts/mapper/build_region_quests.py` gives every town of the new regions people with quests
(203 on the first run: Johto 31, Hoenn 47, Sinnoh 64, Unova 61; 389 quests). Pacifidlog has none
(no open ground away from its Pokemon Center).

- **How many:** 2 in a starting town, 3 in a small town, 4 in a city, 5 in a big city (by its houses).
- **Where:** in town beside a house door (never in front of one), out of the way (every tile round
  them walkable, nothing drawn over them), well away from the Pokemon Center, Mart and Gym doors.
- **What they ask:** one to three things, easiest first, all about the Pokemon living around the town
  (the wild spawns within 140 tiles, the town's usual levels): catch one to three of a common one,
  bring items they drop (about 30 battles' worth), or defeat 15 to 40 of one.
- **Rewards:** each step asks the level of its Pokemon less five; experience 25 x level squared and
  a hundred-dollar note per five levels, like Kanto's.
- **Files:** `lib/ps/config/regionQuests.lua` (merged into the quests by `systems/002-quest.lua`), one
  NPC file each (`quest_default.lua`), their spawns, and their missions in `data/XML/quests.xml`
  between the region quests marks (quest ids from 1000), so the quest log names each one.
- **Storages:** from 45000 (a quest's, then its counter's), up to 46999.

A rerun replaces them all with the same seed. Once they're live, don't rerun with other towns or
settings: the storages would move and players' progress with them.
