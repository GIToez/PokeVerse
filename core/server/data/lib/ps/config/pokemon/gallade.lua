POKEMON["Gallade"] = {
    pTypes = { ELEMENT_PSYCHIC, ELEMENT_FIGHT },
    dexStorage = 10475,
    atk = 125,
    def = 65,
    spAtk = 65,
    spDef = 115,
    energy = 100,
    chance = 1000,
    portrait = 30426,
    dexPortrait = 0,
    fastcallPortrait = 29094,
    catchStorage = -1,
    evolutions = {},
    description = "When trying to protect someone, it extends its elbows as if they were swords and fights savagely.",
    skills = { "Tackle", 1, "Slash", 1, "Stored Power", 1, "Close Combat", 1, "Leaf Blade", 1, "Night Slash", 1, "Confusion", 1, "Double Team", 1, "Quick Guard", 11, "Fury Cutter", 14, "Aerial Ace", 17, "Magical Leaf", 17, "Heal Pulse", 19, "Draining Kiss", 22, "Calm Mind", 24, "Swords Dance", 26, "Psychic", 27, "Psycho Cut", 31, "Future Sight", 32, "Charm", 34, "Hypnosis", 37, "Dream Eater", 39, "Feint", 40, "Protect", 49 },
    abilities = { "Cut", "Rock Smash", "Headbutt", "Flash", POKEMON_ABILITIES.STRENGTH, "Teleport", "Blink" },
    eggGroup = { POKEMON_EGG_GROUP_HUMAN_LIKE, POKEMON_EGG_GROUP_AMORPHOUS },
    eggId = 28568,
    eggChance = 20,
    specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.STEADFAST },
    learnableTms = { TM_IDS.SWORDS_DANCE, TM_IDS.TOXIC, TM_IDS.HYPER_BEAM, TM_IDS.THUNDERBOLT, TM_IDS.EARTHQUAKE, TM_IDS.PSYCHIC, TM_IDS.DOUBLE_TEAM, TM_IDS.REFLECT, TM_IDS.DREAM_EATER, TM_IDS.REST, TM_IDS.THUNDER_WAVE, TM_IDS.ROCK_SLIDE, TM_IDS.SUBSTITUTE, TM_IDS.PROTECT, TM_IDS.RAIN_DANCE, TM_IDS.SHADOW_BALL, TM_IDS.ROCK_TOMB, TM_IDS.AERIAL_ACE, TM_IDS.DRAIN_PUNCH, TM_IDS.POISON_JAB, TM_IDS.FOCUS_PUNCH, TM_IDS.CALM_MIND, TM_IDS.BULK_UP, TM_IDS.HIDDEN_POWER, TM_IDS.LIGHT_SCREEN, TM_IDS.SAFEGUARD, TM_IDS.BRICK_BREAK, TM_IDS.SHOCK_WAVE, TM_IDS.FACADE, TM_IDS.SECRET_POWER },
    eggMoves = { "Ally Switch", "Confuse Ray", "Destiny Bond", "Disable", "Encore", "Knock Off", "Memento", "Misty Terrain", "Mystical Fire", "Shadow Sneak", "Synchronoise", "Will-O-Wisp" }
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Gallade"] = table.deepcopy(POKEMON["Gallade"])
POKEMON["Mega Gallade"].megaOf = "Gallade"
POKEMON["Mega Gallade"].pTypes = { ELEMENT_PSYCHIC, ELEMENT_FIGHT }
POKEMON["Mega Gallade"].atk = 165
POKEMON["Mega Gallade"].def = 95
POKEMON["Mega Gallade"].spAtk = 65
POKEMON["Mega Gallade"].spDef = 115
POKEMON["Mega Gallade"].specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.INNER_FOCUS }
POKEMON["Mega Gallade"].portrait = 34839
POKEMON["Mega Gallade"].fastcallPortrait = 34121
POKEMON["Mega Gallade"].blockTransform = true
