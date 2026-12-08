POKEMON["Hawlucha"] = {
    pTypes = { ELEMENT_FIGHT, ELEMENT_FLYING },
    dexStorage = 10701,
    atk = 92,
    def = 75,
    spAtk = 74,
    spDef = 63,
    energy = 100,
    chance = 700,
    portrait = 31477,
    dexPortrait = 0,
    fastcallPortrait = 30264,
    catchStorage = -1,
    evolutions = {},
    description = "It overwhelms opponents with quick moves, but sometimes it showboats for too long when it's using a special move and gets itself into a pinch.",
    skills = { "Tackle", 1, "Detect", 1, "Hone Claws", 1, "Karate Chop", 4, "Wing Attack", 8, "Roost", 12, "Aerial Ace", 16, "Encore", 20, "Bounce", 32, "Endeavor", 36, "Feather Dance", 40, "Hi Jump Kick", 44, "Sky Attack", 48, "Sky Drop", 55, "Swords Dance", 60 },
    abilities = { "Cut", "Rock Smash", POKEMON_ABILITIES.STRENGTH, POKEMON_ABILITIES.DIG },
    eggGroup = { POKEMON_EGG_GROUP_FLYING, POKEMON_EGG_GROUP_HUMAN_LIKE },
    eggId = 34176,
    eggChance = 20,
    specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.LIMBER },
    learnableTms = { TM_IDS.MEGA_PUNCH, TM_IDS.SWORDS_DANCE, TM_IDS.MEGA_KICK, TM_IDS.TOXIC, TM_IDS.BODY_SLAM, TM_IDS.TAKE_DOWN, TM_IDS.HYPER_BEAM, TM_IDS.DOUBLE_TEAM, TM_IDS.SWIFT, TM_IDS.REST, TM_IDS.ROCK_SLIDE, TM_IDS.SUBSTITUTE, TM_IDS.SNORE, TM_IDS.PROTECT, TM_IDS.RAIN_DANCE, TM_IDS.THUNDER_PUNCH, TM_IDS.STEEL_WING, TM_IDS.FIRE_PUNCH, TM_IDS.ROCK_TOMB, TM_IDS.AERIAL_ACE, TM_IDS.DRAIN_PUNCH, TM_IDS.POISON_JAB, TM_IDS.FOCUS_PUNCH, TM_IDS.BULK_UP, TM_IDS.HIDDEN_POWER, TM_IDS.BRICK_BREAK, TM_IDS.FACADE, TM_IDS.SECRET_POWER },
    eggMoves = { "Agility", "Ally Switch", "Cross Chop", "Defog", "Feint", "Mud Sport", "Quick Guard" }
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Hawlucha"] = table.deepcopy(POKEMON["Hawlucha"])
POKEMON["Mega Hawlucha"].megaOf = "Hawlucha"
POKEMON["Mega Hawlucha"].pTypes = { ELEMENT_FIGHT, ELEMENT_FLYING }
POKEMON["Mega Hawlucha"].atk = 137
POKEMON["Mega Hawlucha"].def = 100
POKEMON["Mega Hawlucha"].spAtk = 74
POKEMON["Mega Hawlucha"].spDef = 93
POKEMON["Mega Hawlucha"].specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.NO_GUARD }
POKEMON["Mega Hawlucha"].portrait = 34840
POKEMON["Mega Hawlucha"].fastcallPortrait = 34122
POKEMON["Mega Hawlucha"].blockTransform = true
