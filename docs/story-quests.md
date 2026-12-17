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

Storages: quests 44000-44099, spot action ids 44100-44199, trainers 44500-44999 (two each).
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

Each part needs the one before. Hoenn, Sinnoh and Unova follow the same way.
