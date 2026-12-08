POKEMON["Darkrai"] = {
    pTypes = { ELEMENT_DARK },
    dexStorage = 10491,
    atk = 90,
    def = 90,
    spAtk = 135,
    spDef = 90,
    energy = 100,
    chance = 100000,
    portrait = 30442,
    dexPortrait = 0,
    fastcallPortrait = 29110,
    catchStorage = -1,
    evolutions = {},
    description = "To protect itself, it afflicts those around it with nightmares. However, it means no harm.",
    skills = { "Tackle", 1, "Ominous Wind", 1, "Disable", 1, "Quick Attack", 11, "Hypnosis", 20, "Faint Attack", 29, "Nightmare", 38, "Double Team", 47, "Haze", 57, "Dark Void", 66, "Nasty Plot", 75, "Dream Eater", 84, "Dark Pulse", 93 },
    abilities = { "Cut", "Rock Smash", "Headbutt", "Flash", POKEMON_ABILITIES.STRENGTH },
    eggGroup = {},
    eggId = 0,
    eggChance = 0,
    specialAbilities = {},
    learnableTms = { TM_IDS.SWORDS_DANCE, TM_IDS.TOXIC, TM_IDS.ICE_BEAM, TM_IDS.BLIZZARD, TM_IDS.HYPER_BEAM, TM_IDS.THUNDERBOLT, TM_IDS.THUNDER, TM_IDS.PSYCHIC, TM_IDS.DOUBLE_TEAM, TM_IDS.DREAM_EATER, TM_IDS.REST, TM_IDS.THUNDER_WAVE, TM_IDS.ROCK_SLIDE, TM_IDS.SUBSTITUTE, TM_IDS.PROTECT, TM_IDS.RAIN_DANCE, TM_IDS.SHADOW_BALL, TM_IDS.SLUDGE_BOMB, TM_IDS.ROCK_TOMB, TM_IDS.AERIAL_ACE, TM_IDS.DRAIN_PUNCH, TM_IDS.POISON_JAB, TM_IDS.FOCUS_PUNCH, TM_IDS.CALM_MIND, TM_IDS.HIDDEN_POWER, TM_IDS.BRICK_BREAK, TM_IDS.SHOCK_WAVE, TM_IDS.FACADE, TM_IDS.SECRET_POWER },
    eggMoves = {}
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Darkrai"] = table.deepcopy(POKEMON["Darkrai"])
POKEMON["Mega Darkrai"].megaOf = "Darkrai"
POKEMON["Mega Darkrai"].pTypes = { ELEMENT_DARK }
POKEMON["Mega Darkrai"].atk = 120
POKEMON["Mega Darkrai"].def = 130
POKEMON["Mega Darkrai"].spAtk = 165
POKEMON["Mega Darkrai"].spDef = 130
POKEMON["Mega Darkrai"].portrait = 34832
POKEMON["Mega Darkrai"].fastcallPortrait = 34114
POKEMON["Mega Darkrai"].blockTransform = true
