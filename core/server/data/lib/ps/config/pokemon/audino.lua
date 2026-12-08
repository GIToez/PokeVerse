POKEMON["Audino"] = {
    pTypes = { ELEMENT_NORMAL },
    dexStorage = 10531,
    atk = 60,
    def = 86,
    spAtk = 60,
    spDef = 86,
    energy = 100,
    chance = 400,
    portrait = 31308,
    dexPortrait = 0,
    fastcallPortrait = 30095,
    catchStorage = -1,
    evolutions = {},
    description = "Using the feelers on its ears, it can tell how someone is feeling or when an egg might hatch.",
    skills = { "Tackle", 1, "Last Resort", 1, "Hyper Voice", 1, "Misty Terrain", 1, "Pound", 1, "Growl", 1, "Refresh", 9, "Disarming Voice", 13, "Double Slap", 17, "Secret Power", 25, "Take Down", 33, "Heal Pulse", 37, "Simple Beam", 45, "Double-Edge", 49 },
    abilities = { "Flash", POKEMON_ABILITIES.DIG },
    eggGroup = { POKEMON_EGG_GROUP_FAIRY },
    eggId = 34099,
    eggChance = 20,
    specialAbilities = {},
    learnableTms = { TM_IDS.MEGA_PUNCH, TM_IDS.MEGA_KICK, TM_IDS.TOXIC, TM_IDS.BODY_SLAM, TM_IDS.ICE_BEAM, TM_IDS.BLIZZARD, TM_IDS.HYPER_BEAM, TM_IDS.SOLAR_BEAM, TM_IDS.THUNDERBOLT, TM_IDS.THUNDER, TM_IDS.PSYCHIC, TM_IDS.DOUBLE_TEAM, TM_IDS.REFLECT, TM_IDS.FIRE_BLAST, TM_IDS.DREAM_EATER, TM_IDS.REST, TM_IDS.THUNDER_WAVE, TM_IDS.SUBSTITUTE, TM_IDS.SNORE, TM_IDS.ICY_WIND, TM_IDS.PROTECT, TM_IDS.RAIN_DANCE, TM_IDS.IRON_TAIL, TM_IDS.SHADOW_BALL, TM_IDS.ICE_PUNCH, TM_IDS.THUNDER_PUNCH, TM_IDS.FIRE_PUNCH, TM_IDS.FLAMETHROWER, TM_IDS.DRAIN_PUNCH, TM_IDS.CALM_MIND, TM_IDS.HIDDEN_POWER, TM_IDS.LIGHT_SCREEN, TM_IDS.SAFEGUARD, TM_IDS.FACADE, TM_IDS.SECRET_POWER },
    eggMoves = { "Amnesia", "Draining Kiss", "Encore", "Heal Bell", "Healing Wish", "Sleep Talk", "Sweet Kiss", "Wish", "Yawn" }
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Audino"] = table.deepcopy(POKEMON["Audino"])
POKEMON["Mega Audino"].megaOf = "Audino"
POKEMON["Mega Audino"].pTypes = { ELEMENT_NORMAL, ELEMENT_FAIRY }
POKEMON["Mega Audino"].atk = 60
POKEMON["Mega Audino"].def = 126
POKEMON["Mega Audino"].spAtk = 80
POKEMON["Mega Audino"].spDef = 126
POKEMON["Mega Audino"].portrait = 34828
POKEMON["Mega Audino"].fastcallPortrait = 34110
POKEMON["Mega Audino"].blockTransform = true
