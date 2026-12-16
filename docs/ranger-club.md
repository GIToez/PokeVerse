# Ranger Club in every region

Kanto has a Ranger Club booth in every city but Pallet. Johto, Hoenn, Sinnoh and Unova now have them
too, and each region's clubs give tasks for that region's own Pokemon.

## Tasks and bosses

- `scripts/make-ranger-regions.py` writes `lib/ps/config/002-rangerClubRegions.lua` and the bosses'
  monsters (`monster/RangerClub/<species>.xml`, registered in `monsters.xml`).
- One Ranger rank for the whole game: a player's rank and points carry from region to region.
- Each rank gets its region's Pokemon by level: Rookie 1-19, Mentor 20-44, Coordinator 45-64,
  Coach 65+. The region's starters are Rookie tasks; their final forms are Coach tasks. No species is
  used twice, and Kanto's own species are left to Kanto.
- Each task carries `region`; a club only offers its own region's tasks
  (`RangerClub.regionOf(npc position)`, by the weather regions; the Orange Islands count as Kanto).
- Bosses are built like Kanto's (the nearest-level Kanto task of the same rank is the template) and
  fought in the same arena; the player goes back to where they were afterwards.
- Storages 47000-47415 (task kills and boss status).

## The booths

`scripts/mapper/build_ranger_shacks.py` copies Saffron's booth into each town of Johto, Hoenn,
Sinnoh and Unova that has none, except the starting towns:

- on grass on the town's outskirts (about as far out as its outer houses), a few steps off a path;
- never on a street or sidewalk, in the town's middle, by the Pokemon Center or in front of a door;
- with room round it, and every house door and the booth's doorways still reached from the town;
- with nothing in front of its doorways or against its walls (rocks, bushes, trees, tufts), and no rocks
  or litter within three tiles (`--tidy` reapplies this to the booths already placed).

It writes `build/ranger-shacks.json` and adds a "Ranger Club" NPC in each booth.

Not placed yet: Black City (all pavement), Sootopolis and Undella (no open grass that fits).
