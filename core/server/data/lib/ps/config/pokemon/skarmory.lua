POKEMON["Skarmory"] = {
    pTypes = { ELEMENT_STEEL, ELEMENT_FLYING },
    dexStorage = 10227,
    atk = 80,
    def = 140,
    spAtk = 40,
    spDef = 70,
    energy = 100,
    chance = 900,
    portrait = 17516,
    dexPortrait = 15874,
    fastcallPortrait = 16074,
    catchStorage = 16227,
    evolutions = {},
    description = "After nesting in bramble bushes, the wings of its chicks grow hard from scratches by thorns.",
    skills = { "Tackle", 1, "Peck", 1, "Sand-Attack", 6, "Metal Claw", 9, "Air Cutter", 12, "Fury Attack", 17, "Feint", 20, "Swift", 23, "Spikes", 28, "Agility", 31, "Steel Wing", 34, "Slash", 39, "Metal Sound", 42, "Air Slash", 45, "Night Slash", 53 },
    abilities = { "Find", "Cut", "Fly" },
    eggGroup = { POKEMON_EGG_GROUP_FLYING },
    eggId = 17778,
    eggChance = 20,
    specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.KEEN_EYE, POKEMON_SPECIAL_ABILITY_IDS.STURDY },
    learnableTms = { TM_IDS.AERIAL_ACE, TM_IDS.ROCK_TOMB, TM_IDS.STEEL_WING, TM_IDS.MUD_SLAP, TM_IDS.SWIFT, TM_IDS.SWORDS_DANCE, TM_IDS.TOXIC, TM_IDS.DOUBLE_EDGE, TM_IDS.RAGE, TM_IDS.MIMIC, TM_IDS.DOUBLE_TEAM, TM_IDS.REST, TM_IDS.BIDE, TM_IDS.SUBSTITUTE, TM_IDS.ROCK_SLIDE, TM_IDS.ROAR, TM_IDS.TAUNT, TM_IDS.SANDSTORM },
    eggMoves = { "Assurance", "Brave Bird", "Curse", "Drill Peck", "Endure", "Guard Swap", "Pursuit", "Sky Attack", "Stealth Rock", "Whirlwind" }
}

POKEMON["Cloned Skarmory"] = table.deepcopy(POKEMON["Skarmory"])
POKEMON["Cloned Skarmory"].blockTransform = true

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Skarmory"] = table.deepcopy(POKEMON["Skarmory"])
POKEMON["Mega Skarmory"].megaOf = "Skarmory"
POKEMON["Mega Skarmory"].pTypes = { ELEMENT_STEEL, ELEMENT_FLYING }
POKEMON["Mega Skarmory"].atk = 140
POKEMON["Mega Skarmory"].def = 110
POKEMON["Mega Skarmory"].spAtk = 40
POKEMON["Mega Skarmory"].spDef = 100
POKEMON["Mega Skarmory"].portrait = 34845
POKEMON["Mega Skarmory"].fastcallPortrait = 34127
POKEMON["Mega Skarmory"].blockTransform = true
