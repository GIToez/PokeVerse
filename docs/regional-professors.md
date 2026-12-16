# Professor Oak's missions in every starting town

Each region's professor gives Professor Oak's missions, so a trainer who starts in Johto, Hoenn,
Sinnoh or Unova doesn't have to travel to Pallet for them. They are the same quests, with the same
storages: a mission done with Oak is done with Elm too, and the other way round.

| Region | Professor (lab) | Mart clerk (the order) | Lab assistant (fishing, Headbutt) | Seal teacher | Their Pokemon (in the pen) |
|---|---|---|---|---|---|
| Kanto | Professor Oak (Pallet) | Patton (Pallet) | Assistant Jofrey | Doroty | (Oak's reserve) |
| Johto | Professor Elm (New Bark) | Clerk Hollis (Cherrygrove) | Assistant Corwin | Mabel | Marill, Togepi |
| Hoenn | Professor Birch (Littleroot) | Clerk Dara (Oldale) | Assistant Tobin | Lucette | Zigzagoon, Wingull |
| Sinnoh | Professor Rowan (Sandgem) | Clerk Ostin (Sandgem) | Assistant Pell | Nadine | Starly, Bidoof |
| Unova | Professor Juniper (Nuvema) | Clerk Wilda (Accumula) | Assistant Fenn | Coralie | Minccino, Lillipup |

## How it works

- `lib/ps/config/questAliases.lua`: `QUEST_ALIASES` names each regional NPC and the Kanto NPC whose
  quests it gives. The quest system looks NPCs up through it (`002-quest.lua`, a metatable on
  `QUESTS`), so `pairs(QUESTS)` still lists each quest once, under Oak's NPCs.
- When a regional NPC speaks a Kanto NPC's line, the places and people in it are swapped for the
  region's (`QUEST_HUBS[region].words`: "Pallet PokeMart" becomes "Cherrygrove PokeMart", Jofrey
  becomes Corwin...). Translated lines (pt_br) keep the Kanto names.
- The region whose NPC last started one of these quests is kept (`playersStorages.questHub`), and the
  lessons' map marks (the Mart, the assistant, nest trees, water to fish in) are that region's.
- Jofrey's fishing lesson counts what an Old Rod hooks first in each region (Magikarp, Lotad, Mantyke,
  Tympole), the Headbutt lesson what a nest tree drops first (Caterpie, Weedle, Wurmple, Starly,
  Sewaddle, Venipede): `questAlternatives` in `003-quest.lua`.
- Elm, Birch, Rowan and Juniper run Oak's script (`npc/scripts/quest_professorOak.lua`): they also
  give a trainer with no Pokemon yet their own region's starters, and take the Mega Evolution research.
- The quest log's Go there leads to the nearest of the NPCs who give the quest (`075-quests.lua`,
  `make-quest-steps.py`).

## The labs

`scripts/mapper/build_labs.py` copies Pallet's lab, from its basement to its roof, into each
starting town, with a fenced pen on its east side (its side doors open into it, as Oak's lab opens
onto his reserve) for the professor's Pokemon:

- it goes where it fits in the town: on open ground, two tiles clear of every other building, its
  pen over no path, the town's houses all still joined up round it, its front porch (south-west) as
  near a street as it can be, in line with the houses along it;
- the lab's own ground (the dirt patch at its porch, the grass under its eaves) is laid as the town's
  ground and its borders redone, so it blends in; a dirt path joins the porch to the town's streets;
- Pallet's activation tiles ("talk to Oak first") are left out.

`scripts/mapper/make_quest_hubs.py` then puts the NPCs on the map and writes
`lib/ps/config/questHubs.lua` (the map marks and the swapped words), checking each NPC can be walked
to from the town's Pokemon Center.
