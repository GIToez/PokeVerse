POKEMON["Floette"] = {
    pTypes = { ELEMENT_FAIRY },
    dexStorage = 10670,
    atk = 45,
    def = 47,
    spAtk = 75,
    spDef = 98,
    energy = 100,
    chance = 300,
    portrait = 31447,
    dexPortrait = 0,
    fastcallPortrait = 30234,
    catchStorage = -1,
    evolutions = { { name = "Florges", requiredLevel = 50, requiredItems = { ITEMS.SHINY_STONE } } },
    description = "It raises flowers and uses them as weapons. The more gorgeous the blossom, the more power it contains.",
    skills = { "Tackle", 1, "Vine Whip", 1, "Fairy Wind", 1, "Razor Leaf", 15, "Wish", 20, "Magical Leaf", 22, "Grassy Terrain", 24, "Petal Blizzard", 28, "Aromatherapy", 33, "Misty Terrain", 37, "Moonblast", 41, "Petal Dance", 45, "Solar Beam", 48 },
    abilities = { "Flash" },
    eggGroup = { POKEMON_EGG_GROUP_FAIRY },
    eggId = 34160,
    eggChance = 20,
    specialAbilities = {},
    learnableTms = { TM_IDS.TOXIC, TM_IDS.SOLAR_BEAM, TM_IDS.PSYCHIC, TM_IDS.DOUBLE_TEAM, TM_IDS.METRONOME, TM_IDS.SWIFT, TM_IDS.REST, TM_IDS.SUBSTITUTE, TM_IDS.PROTECT, TM_IDS.RAIN_DANCE, TM_IDS.GIGA_DRAIN, TM_IDS.ENERGY_BALL, TM_IDS.CALM_MIND, TM_IDS.HIDDEN_POWER, TM_IDS.LIGHT_SCREEN, TM_IDS.SAFEGUARD, TM_IDS.FACADE, TM_IDS.SECRET_POWER },
    eggMoves = { "Camouflage", "Captivate", "Copycat", "Endeavor" }
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Floette"] = table.deepcopy(POKEMON["Floette"])
POKEMON["Mega Floette"].megaOf = "Floette"
POKEMON["Mega Floette"].pTypes = { ELEMENT_FAIRY }
POKEMON["Mega Floette"].atk = 85
POKEMON["Mega Floette"].def = 87
POKEMON["Mega Floette"].spAtk = 155
POKEMON["Mega Floette"].spDef = 148
POKEMON["Mega Floette"].portrait = 34838
POKEMON["Mega Floette"].fastcallPortrait = 34120
POKEMON["Mega Floette"].blockTransform = true
