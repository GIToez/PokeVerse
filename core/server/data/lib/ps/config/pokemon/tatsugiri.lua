POKEMON["Tatsugiri"] = {
    pTypes = { ELEMENT_DRAGON, ELEMENT_WATER },
    dexStorage = 10978,
    atk = 50,
    def = 60,
    spAtk = 120,
    spDef = 95,
    energy = 100,
    chance = 400,
    portrait = 31732,
    dexPortrait = 0,
    fastcallPortrait = 30519,
    catchStorage = -1,
    evolutions = {},
    description = "This is a small dragon POKEMON. It lives inside the mouth of Dondozo to protect itself from enemies on the outside.",
    skills = { "Tackle", 1, "Water Gun", 1, "Splash", 1, "Harden", 6, "Water Pulse", 17, "Memento", 34, "Muddy Water", 39, "Nasty Plot", 43, "Mirror Coat", 47, "Dragon Pulse", 52 },
    abilities = {},
    eggGroup = { POKEMON_EGG_GROUP_WATER_2 },
    eggId = 34311,
    eggChance = 20,
    specialAbilities = {},
    learnableTms = { TM_IDS.TAKE_DOWN, TM_IDS.HYPER_BEAM, TM_IDS.REST, TM_IDS.SUBSTITUTE, TM_IDS.ICY_WIND, TM_IDS.PROTECT, TM_IDS.RAIN_DANCE, TM_IDS.WATER_PULSE, TM_IDS.FACADE },
    eggMoves = { "Counter", "Rapid Spin" }
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Tatsugiri"] = table.deepcopy(POKEMON["Tatsugiri"])
POKEMON["Mega Tatsugiri"].megaOf = "Tatsugiri"
POKEMON["Mega Tatsugiri"].pTypes = { ELEMENT_DRAGON, ELEMENT_WATER }
POKEMON["Mega Tatsugiri"].atk = 65
POKEMON["Mega Tatsugiri"].def = 90
POKEMON["Mega Tatsugiri"].spAtk = 135
POKEMON["Mega Tatsugiri"].spDef = 125
POKEMON["Mega Tatsugiri"].portrait = 34846
POKEMON["Mega Tatsugiri"].fastcallPortrait = 34128
POKEMON["Mega Tatsugiri"].blockTransform = true
