POKEMON["Eelektross"] = {
    pTypes = { ELEMENT_ELECTRIC },
    dexStorage = 10604,
    atk = 115,
    def = 80,
    spAtk = 105,
    spDef = 80,
    energy = 100,
    chance = 800,
    portrait = 31381,
    dexPortrait = 0,
    fastcallPortrait = 30168,
    catchStorage = -1,
    evolutions = {},
    description = "With their sucker mouths, they suck in prey. Then they use their fangs to shock the prey with electricity.",
    skills = { "Tackle", 1, "Crunch", 1, "Thrash", 1, "Thunder Wave", 1, "Zap Cannon", 1, "Spark", 1, "Gastro Acid", 1, "Charge Beam", 1, "Coil", 1, "Crush Claw", 1, "Headbutt", 1, "Acid", 1, "Discharge", 1, "Thunderbolt", 44, "Acid Spray", 49, "Wild Charge", 59 },
    abilities = { "Cut", "Rock Smash", "Headbutt", "Flash", POKEMON_ABILITIES.STRENGTH },
    eggGroup = { POKEMON_EGG_GROUP_AMORPHOUS },
    eggId = 34134,
    eggChance = 20,
    specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.LEVITATE },
    learnableTms = { TM_IDS.TOXIC, TM_IDS.BODY_SLAM, TM_IDS.TAKE_DOWN, TM_IDS.HYPER_BEAM, TM_IDS.THUNDERBOLT, TM_IDS.THUNDER, TM_IDS.DOUBLE_TEAM, TM_IDS.SWIFT, TM_IDS.REST, TM_IDS.THUNDER_WAVE, TM_IDS.ROCK_SLIDE, TM_IDS.SUBSTITUTE, TM_IDS.PROTECT, TM_IDS.RAIN_DANCE, TM_IDS.GIGA_DRAIN, TM_IDS.THUNDER_PUNCH, TM_IDS.FIRE_PUNCH, TM_IDS.ROCK_TOMB, TM_IDS.FLAMETHROWER, TM_IDS.DRAIN_PUNCH, TM_IDS.FOCUS_PUNCH, TM_IDS.DRAGON_CLAW, TM_IDS.ROAR, TM_IDS.BULK_UP, TM_IDS.HIDDEN_POWER, TM_IDS.LIGHT_SCREEN, TM_IDS.BRICK_BREAK, TM_IDS.FACADE, TM_IDS.SECRET_POWER },
    eggMoves = {}
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Eelektross"] = table.deepcopy(POKEMON["Eelektross"])
POKEMON["Mega Eelektross"].megaOf = "Eelektross"
POKEMON["Mega Eelektross"].pTypes = { ELEMENT_ELECTRIC }
POKEMON["Mega Eelektross"].atk = 145
POKEMON["Mega Eelektross"].def = 80
POKEMON["Mega Eelektross"].spAtk = 135
POKEMON["Mega Eelektross"].spDef = 90
POKEMON["Mega Eelektross"].portrait = 34836
POKEMON["Mega Eelektross"].fastcallPortrait = 34118
POKEMON["Mega Eelektross"].blockTransform = true
