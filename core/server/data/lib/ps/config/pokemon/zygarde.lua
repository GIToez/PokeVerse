POKEMON["Zygarde"] = {
    pTypes = { ELEMENT_DRAGON, ELEMENT_GROUND },
    dexStorage = 10718,
    atk = 100,
    def = 121,
    spAtk = 81,
    spDef = 95,
    energy = 100,
    chance = 10000,
    portrait = 31494,
    dexPortrait = 0,
    fastcallPortrait = 30281,
    catchStorage = -1,
    evolutions = {},
    description = "This is Zygarde's form when about half of its pieces have been assembled. It plays the role of monitoring the ecosystem.",
    skills = { "Tackle", 1, "Glare", 1, "Bulldoze", 1, "Dragon Breath", 1, "Bite", 1, "Safeguard", 5, "Dig", 10, "Sandstorm", 35, "Haze", 44, "Crunch", 51, "Earthquake", 55, "Camouflage", 59, "Dragon Pulse", 63, "Coil", 72, "Outrage", 80 },
    abilities = { "Rock Smash", POKEMON_ABILITIES.STRENGTH, POKEMON_ABILITIES.DIG },
    eggGroup = {},
    eggId = 0,
    eggChance = 0,
    specialAbilities = {},
    learnableTms = { TM_IDS.TOXIC, TM_IDS.BODY_SLAM, TM_IDS.HYPER_BEAM, TM_IDS.EARTHQUAKE, TM_IDS.DOUBLE_TEAM, TM_IDS.SWIFT, TM_IDS.REST, TM_IDS.ROCK_SLIDE, TM_IDS.SUBSTITUTE, TM_IDS.SNORE, TM_IDS.PROTECT, TM_IDS.IRON_TAIL, TM_IDS.HIDDEN_POWER, TM_IDS.SAFEGUARD, TM_IDS.BRICK_BREAK, TM_IDS.SANDSTORM, TM_IDS.FACADE, TM_IDS.SECRET_POWER },
    eggMoves = {}
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Zygarde"] = table.deepcopy(POKEMON["Zygarde"])
POKEMON["Mega Zygarde"].megaOf = "Zygarde"
POKEMON["Mega Zygarde"].pTypes = { ELEMENT_DRAGON, ELEMENT_GROUND }
POKEMON["Mega Zygarde"].atk = 70
POKEMON["Mega Zygarde"].def = 91
POKEMON["Mega Zygarde"].spAtk = 216
POKEMON["Mega Zygarde"].spDef = 85
POKEMON["Mega Zygarde"].portrait = 34848
POKEMON["Mega Zygarde"].fastcallPortrait = 34130
POKEMON["Mega Zygarde"].blockTransform = true
