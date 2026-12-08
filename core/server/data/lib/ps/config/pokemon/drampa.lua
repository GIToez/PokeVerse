POKEMON["Drampa"] = {
    pTypes = { ELEMENT_NORMAL, ELEMENT_DRAGON },
    dexStorage = 10780,
    atk = 60,
    def = 85,
    spAtk = 135,
    spDef = 91,
    energy = 100,
    chance = 400,
    portrait = 31551,
    dexPortrait = 0,
    fastcallPortrait = 30338,
    catchStorage = -1,
    evolutions = {},
    description = "If a child it has made friends with is bullied, Drampa will find the bully's house and burn it to the ground.",
    skills = { "Tackle", 1, "Echoed Voice", 1, "Twister", 5, "Protect", 9, "Glare", 13, "Light Screen", 17, "Dragon Rage", 21, "Dragon Breath", 29, "Safeguard", 33, "Extrasensory", 37, "Dragon Pulse", 41, "Fly", 45, "Hyper Voice", 49, "Outrage", 53 },
    abilities = {},
    eggGroup = { POKEMON_EGG_GROUP_MONSTER, POKEMON_EGG_GROUP_DRAGON },
    eggId = 34215,
    eggChance = 20,
    specialAbilities = {},
    learnableTms = { TM_IDS.TOXIC, TM_IDS.ICE_BEAM, TM_IDS.BLIZZARD, TM_IDS.HYPER_BEAM, TM_IDS.SOLAR_BEAM, TM_IDS.THUNDERBOLT, TM_IDS.THUNDER, TM_IDS.EARTHQUAKE, TM_IDS.DOUBLE_TEAM, TM_IDS.FIRE_BLAST, TM_IDS.SWIFT, TM_IDS.REST, TM_IDS.THUNDER_WAVE, TM_IDS.ROCK_SLIDE, TM_IDS.SUBSTITUTE, TM_IDS.SNORE, TM_IDS.ICY_WIND, TM_IDS.PROTECT, TM_IDS.RAIN_DANCE, TM_IDS.SHADOW_BALL, TM_IDS.STEEL_WING, TM_IDS.FLAMETHROWER, TM_IDS.ENERGY_BALL, TM_IDS.DRAGON_CLAW, TM_IDS.CALM_MIND, TM_IDS.ROAR, TM_IDS.HIDDEN_POWER, TM_IDS.LIGHT_SCREEN, TM_IDS.SAFEGUARD, TM_IDS.FACADE },
    eggMoves = { "Dragon Rush", "Hurricane", "Mist", "Play Rough", "Razor Wind", "Tickle" }
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Drampa"] = table.deepcopy(POKEMON["Drampa"])
POKEMON["Mega Drampa"].megaOf = "Drampa"
POKEMON["Mega Drampa"].pTypes = { ELEMENT_NORMAL, ELEMENT_DRAGON }
POKEMON["Mega Drampa"].atk = 85
POKEMON["Mega Drampa"].def = 110
POKEMON["Mega Drampa"].spAtk = 160
POKEMON["Mega Drampa"].spDef = 116
POKEMON["Mega Drampa"].portrait = 34835
POKEMON["Mega Drampa"].fastcallPortrait = 34117
POKEMON["Mega Drampa"].blockTransform = true
