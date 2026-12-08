POKEMON["Zeraora"] = {
    pTypes = { ELEMENT_ELECTRIC },
    dexStorage = 10807,
    atk = 112,
    def = 75,
    spAtk = 102,
    spDef = 80,
    energy = 100,
    chance = 100000,
    portrait = 31578,
    dexPortrait = 0,
    fastcallPortrait = 30365,
    catchStorage = -1,
    evolutions = {},
    description = "It electrifies its claws and tears its opponents apart with them. Even if they dodge its attack, they'll be electrocuted by the flying sparks.",
    skills = { "Tackle", 1, "Scratch", 1, "Spark", 1, "Hone Claws", 5, "Quick Attack", 8, "Fury Swipes", 12, "Volt Switch", 15, "Fake Out", 22, "Charge", 26, "Thunder Punch", 29, "Slash", 33, "Wild Charge", 36, "Quick Guard", 40, "Close Combat", 47, "Discharge", 50 },
    abilities = {},
    eggGroup = {},
    eggId = 0,
    eggChance = 0,
    specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.VOLT_ABSORB },
    learnableTms = { TM_IDS.MEGA_PUNCH, TM_IDS.MEGA_KICK, TM_IDS.TOXIC, TM_IDS.HYPER_BEAM, TM_IDS.THUNDERBOLT, TM_IDS.THUNDER, TM_IDS.DOUBLE_TEAM, TM_IDS.SWIFT, TM_IDS.REST, TM_IDS.THUNDER_WAVE, TM_IDS.SUBSTITUTE, TM_IDS.SNORE, TM_IDS.PROTECT, TM_IDS.IRON_TAIL, TM_IDS.THUNDER_PUNCH, TM_IDS.FIRE_PUNCH, TM_IDS.AERIAL_ACE, TM_IDS.DRAIN_PUNCH, TM_IDS.CALM_MIND, TM_IDS.BULK_UP, TM_IDS.HIDDEN_POWER, TM_IDS.BRICK_BREAK, TM_IDS.FACADE },
    eggMoves = {}
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Zeraora"] = table.deepcopy(POKEMON["Zeraora"])
POKEMON["Mega Zeraora"].megaOf = "Zeraora"
POKEMON["Mega Zeraora"].pTypes = { ELEMENT_ELECTRIC }
POKEMON["Mega Zeraora"].atk = 157
POKEMON["Mega Zeraora"].def = 75
POKEMON["Mega Zeraora"].spAtk = 147
POKEMON["Mega Zeraora"].spDef = 80
POKEMON["Mega Zeraora"].portrait = 34847
POKEMON["Mega Zeraora"].fastcallPortrait = 34129
POKEMON["Mega Zeraora"].blockTransform = true
