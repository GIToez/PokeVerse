POKEMON["Lucario"] = {
    pTypes = { ELEMENT_FIGHT, ELEMENT_STEEL },
    dexStorage = 10448,
    atk = 110,
    def = 70,
    spAtk = 115,
    spDef = 70,
    energy = 100,
    chance = 500,
    portrait = 30399,
    dexPortrait = 0,
    fastcallPortrait = 29067,
    catchStorage = -1,
    evolutions = {},
    description = "A well-trained one can sense auras to identify and take in the feelings of creatures over half a mile away.",
    skills = { "Tackle", 1, "Aura Sphere", 1, "Foresight", 1, "Endure", 1, "Quick Attack", 1, "Detect", 1, "Metal Claw", 1, "Counter", 6, "Feint", 11, "Power-Up Punch", 15, "Force Palm", 15, "Swords Dance", 19, "Copycat", 19, "Metal Sound", 24, "Screech", 24, "Bone Rush", 29, "Reversal", 29, "Quick Guard", 33, "Calm Mind", 47, "Nasty Plot", 47, "Heal Pulse", 51, "Close Combat", 55, "Dragon Pulse", 60, "Extreme Speed", 65 },
    abilities = { "Rock Smash", "Headbutt", POKEMON_ABILITIES.STRENGTH, POKEMON_ABILITIES.DIG },
    eggGroup = { POKEMON_EGG_GROUP_FIELD, POKEMON_EGG_GROUP_HUMAN_LIKE },
    eggId = 30967,
    eggChance = 20,
    specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.STEADFAST, POKEMON_SPECIAL_ABILITY_IDS.INNER_FOCUS },
    learnableTms = { TM_IDS.SWORDS_DANCE, TM_IDS.TOXIC, TM_IDS.HYPER_BEAM, TM_IDS.EARTHQUAKE, TM_IDS.PSYCHIC, TM_IDS.DOUBLE_TEAM, TM_IDS.REST, TM_IDS.ROCK_SLIDE, TM_IDS.SUBSTITUTE, TM_IDS.PROTECT, TM_IDS.RAIN_DANCE, TM_IDS.IRON_TAIL, TM_IDS.SHADOW_BALL, TM_IDS.WATER_PULSE, TM_IDS.ROCK_TOMB, TM_IDS.DRAIN_PUNCH, TM_IDS.POISON_JAB, TM_IDS.FOCUS_PUNCH, TM_IDS.CALM_MIND, TM_IDS.ROAR, TM_IDS.BULK_UP, TM_IDS.HIDDEN_POWER, TM_IDS.BRICK_BREAK, TM_IDS.FACADE, TM_IDS.SECRET_POWER },
    eggMoves = { "Agility", "Bite", "Blaze Kick", "Bullet Punch", "Circle Throw", "Cross Chop", "Crunch", "Detect", "Iron Defense", "Low Kick", "Meteor Mash", "Mind Reader", "Sky Uppercut", "Vacuum Wave" }
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Lucario"] = table.deepcopy(POKEMON["Lucario"])
POKEMON["Mega Lucario"].megaOf = "Lucario"
POKEMON["Mega Lucario"].pTypes = { ELEMENT_FIGHT, ELEMENT_STEEL }
POKEMON["Mega Lucario"].atk = 145
POKEMON["Mega Lucario"].def = 88
POKEMON["Mega Lucario"].spAtk = 140
POKEMON["Mega Lucario"].spDef = 70
POKEMON["Mega Lucario"].specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.ADAPTABILITY }
POKEMON["Mega Lucario"].portrait = 34830
POKEMON["Mega Lucario"].fastcallPortrait = 34112
POKEMON["Mega Lucario"].blockTransform = true
