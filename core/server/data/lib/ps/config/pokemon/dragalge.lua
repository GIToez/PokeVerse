POKEMON["Dragalge"] = {
    pTypes = { ELEMENT_POISON, ELEMENT_DRAGON },
    dexStorage = 10691,
    atk = 75,
    def = 90,
    spAtk = 97,
    spDef = 123,
    energy = 100,
    chance = 500,
    portrait = 31467,
    dexPortrait = 0,
    fastcallPortrait = 30254,
    catchStorage = -1,
    evolutions = {},
    description = "This vicious POKEMON sprays a poisonous liquid on opponents that come near. For whatever reason, it gets along really well with Dhelmise.",
    skills = { "Tackle", 1, "Twister", 1, "Dragon Tail", 1, "Smoke Screen", 1, "Water Gun", 1, "Faint Attack", 1, "Bubble", 12, "Acid", 15, "Camouflage", 19, "Poison Tail", 23, "Water Pulse", 25, "Double Team", 28, "Toxic", 32, "Aqua Tail", 35, "Sludge Bomb", 38, "Hydro Pump", 42, "Dragon Pulse", 49 },
    abilities = {},
    eggGroup = { POKEMON_EGG_GROUP_WATER_1, POKEMON_EGG_GROUP_DRAGON },
    eggId = 34171,
    eggChance = 20,
    specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.POISON_POINT },
    learnableTms = { TM_IDS.TOXIC, TM_IDS.TAKE_DOWN, TM_IDS.HYPER_BEAM, TM_IDS.THUNDERBOLT, TM_IDS.THUNDER, TM_IDS.DOUBLE_TEAM, TM_IDS.REST, TM_IDS.SUBSTITUTE, TM_IDS.SNORE, TM_IDS.ICY_WIND, TM_IDS.PROTECT, TM_IDS.RAIN_DANCE, TM_IDS.IRON_TAIL, TM_IDS.SHADOW_BALL, TM_IDS.MUD_SLAP, TM_IDS.SLUDGE_BOMB, TM_IDS.WATER_PULSE, TM_IDS.HAIL, TM_IDS.HIDDEN_POWER, TM_IDS.FACADE, TM_IDS.SECRET_POWER },
    eggMoves = { "Acid Armor", "Dragon Tail", "Haze", "Play Rough", "Toxic Spikes", "Twister", "Venom Drench" }
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Dragalge"] = table.deepcopy(POKEMON["Dragalge"])
POKEMON["Mega Dragalge"].megaOf = "Dragalge"
POKEMON["Mega Dragalge"].pTypes = { ELEMENT_POISON, ELEMENT_DRAGON }
POKEMON["Mega Dragalge"].atk = 85
POKEMON["Mega Dragalge"].def = 105
POKEMON["Mega Dragalge"].spAtk = 132
POKEMON["Mega Dragalge"].spDef = 163
POKEMON["Mega Dragalge"].portrait = 34834
POKEMON["Mega Dragalge"].fastcallPortrait = 34116
POKEMON["Mega Dragalge"].blockTransform = true
