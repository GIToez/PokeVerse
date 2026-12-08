POKEMON["Lopunny"] = {
    pTypes = { ELEMENT_NORMAL },
    dexStorage = 10428,
    atk = 76,
    def = 84,
    spAtk = 54,
    spDef = 96,
    energy = 100,
    chance = 500,
    portrait = 30379,
    dexPortrait = 0,
    fastcallPortrait = 29047,
    catchStorage = -1,
    evolutions = {},
    description = "The ears appear to be delicate. If they are touched roughly, it kicks with its graceful legs.",
    skills = { "Tackle", 1, "Healing Wish", 1, "Bounce", 1, "Mirror Coat", 1, "Magic Coat", 1, "Defense Curl", 1, "Splash", 1, "Pound", 1, "Foresight", 1, "Endure", 6, "Quick Attack", 16, "Jump Kick", 23, "Agility", 33, "Dizzy Punch", 36, "Charm", 46, "Hi Jump Kick", 66 },
    abilities = { "Cut", "Rock Smash", "Headbutt", POKEMON_ABILITIES.STRENGTH, POKEMON_ABILITIES.DIG },
    eggGroup = { POKEMON_EGG_GROUP_FIELD, POKEMON_EGG_GROUP_HUMAN_LIKE },
    eggId = 30955,
    eggChance = 20,
    specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.CUTE_CHARM },
    learnableTms = { TM_IDS.TOXIC, TM_IDS.ICE_BEAM, TM_IDS.BLIZZARD, TM_IDS.HYPER_BEAM, TM_IDS.SOLAR_BEAM, TM_IDS.THUNDERBOLT, TM_IDS.THUNDER, TM_IDS.DOUBLE_TEAM, TM_IDS.REST, TM_IDS.THUNDER_WAVE, TM_IDS.SUBSTITUTE, TM_IDS.PROTECT, TM_IDS.RAIN_DANCE, TM_IDS.IRON_TAIL, TM_IDS.SHADOW_BALL, TM_IDS.WATER_PULSE, TM_IDS.DRAIN_PUNCH, TM_IDS.FOCUS_PUNCH, TM_IDS.HIDDEN_POWER, TM_IDS.SHOCK_WAVE, TM_IDS.FACADE, TM_IDS.SECRET_POWER },
    eggMoves = { "Circle Throw", "Copycat", "Cosmic Power", "Double Hit", "Encore", "Fake Out", "Fake Tears", "Fire Punch", "Flail", "Focus Punch", "Ice Punch", "Low Kick", "Mud Sport", "Power-Up Punch", "Sky Uppercut", "Sweet Kiss", "Thunder Punch" }
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Lopunny"] = table.deepcopy(POKEMON["Lopunny"])
POKEMON["Mega Lopunny"].megaOf = "Lopunny"
POKEMON["Mega Lopunny"].pTypes = { ELEMENT_NORMAL, ELEMENT_FIGHT }
POKEMON["Mega Lopunny"].atk = 136
POKEMON["Mega Lopunny"].def = 94
POKEMON["Mega Lopunny"].spAtk = 54
POKEMON["Mega Lopunny"].spDef = 96
POKEMON["Mega Lopunny"].specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.SCRAPPY }
POKEMON["Mega Lopunny"].portrait = 34842
POKEMON["Mega Lopunny"].fastcallPortrait = 34124
POKEMON["Mega Lopunny"].blockTransform = true
