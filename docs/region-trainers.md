# Route and cave trainers in Johto, Hoenn, Sinnoh and Unova

`scripts/mapper/build_region_trainers.py` puts trainers to battle on the new regions' routes and in
their caves (549 on the first run: Johto 107, Hoenn 135, Sinnoh 165, Unova 142).

- **How many:** every route, outskirts and cave area (the client's area names) gets one trainer for
  about every 45 wild Pokemon spawning in it, one to four. Towns, houses and the sea get none.
- **Teams:** the area's own Pokemon (the commoner ones more often): three at low levels, then four,
  five and six from level 15, 30 and 50, at the area's level (the species' ranges where they spawn).
- **Like Kanto's route trainers:** battle again after six hours; experience (3.5 x the level) and
  respect for winning, a 27 bet; the Pokemon give experience (`setPokemonDefeatExperienced`).
- **Where:** on open ground in the area (every tile round it walkable), near where its Pokemon spawn
  and by a path when one is close, off spawn spots, 12 tiles from other trainers and 4 from other NPCs.
- **Files:** `lib/ps/config/regionTrainers.lua` (name: region, area, level, team, storage), one NPC
  file each (`npcbattle_region.lua`), their spawns in `map-spawn.xml`. A rerun replaces them all.
- **Storages:** 48000 + 2n (last battle) and 48001 + 2n (level), up to 49999.

Run `scripts/mapper/publish.py` and `scripts/make-npc-roles.py` after a rerun.

Once they're live, don't rerun with other settings: the storages would move with the trainers.
