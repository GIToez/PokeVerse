POKEMON["Medicham"] = {
    pTypes = { ELEMENT_FIGHT, ELEMENT_PSYCHIC },
    dexStorage = 10308,
    atk = 60,
    def = 75,
    spAtk = 60,
    spDef = 75,
    energy = 100,
    chance = 600,
    portrait = 28458,
    dexPortrait = -1,
    fastcallPortrait = 27302,
    catchStorage = -1,
    evolutions = {  },
    description = "It elegantly avoids attacks with dance-like steps, then launches a devastating blow in the same motion.",
    skills = { "Tackle", 1, "Zen Headbutt", 1, "Fire Punch", 1, "Thunder Punch", 1, "Ice Punch", 1, "Bide", 1, "Meditate", 1, "Confusion", 1, "Detect", 1, "Endure", 12, "Feint", 15, "Force Palm", 17, "Hidden Power", 20, "Calm Mind", 23, "Mind Reader", 25, "Hi Jump Kick", 28, "Reversal", 39, "Recover", 41, "Counter", 44 },
    abilities = { "Strenght", "Flash", "Rock Smash", POKEMON_ABILITIES.BLINK, POKEMON_ABILITIES.TELEPORT },
    eggGroup = { POKEMON_EGG_GROUP_HUMAN_LIKE },
    eggId = 28560,
    eggChance = 20,
    specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.PURE_POWER },
    learnableTms = { TM_IDS.TOXIC, TM_IDS.PROTECT, TM_IDS.RAIN_DANCE, TM_IDS.PSYCHIC, TM_IDS.SHADOW_BALL, TM_IDS.DOUBLE_TEAM, TM_IDS.REFLECT, TM_IDS.ROCK_TOMB, TM_IDS.REST, TM_IDS.ROCK_SLIDE, TM_IDS.POISON_JAB, TM_IDS.DREAM_EATER, TM_IDS.SUBSTITUTE, TM_IDS.HYPER_BEAM, TM_IDS.ENERGY_BALL, TM_IDS.FOCUS_PUNCH, TM_IDS.CALM_MIND, TM_IDS.BULK_UP, TM_IDS.BRICK_BREAK, TM_IDS.LIGHT_SCREEN },
    eggMoves = { "Bullet Punch", "Dynamic Punch", "Fake Out", "Fire Punch", "Foresight", "Ice Punch", "Psycho Cut", "Quick Guard", "Secret Power", "Thunder Punch" }
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Medicham"] = table.deepcopy(POKEMON["Medicham"])
POKEMON["Mega Medicham"].megaOf = "Medicham"
POKEMON["Mega Medicham"].pTypes = { ELEMENT_FIGHT, ELEMENT_PSYCHIC }
POKEMON["Mega Medicham"].atk = 100
POKEMON["Mega Medicham"].def = 85
POKEMON["Mega Medicham"].spAtk = 80
POKEMON["Mega Medicham"].spDef = 85
POKEMON["Mega Medicham"].specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.PURE_POWER }
POKEMON["Mega Medicham"].portrait = 34831
POKEMON["Mega Medicham"].fastcallPortrait = 34113
POKEMON["Mega Medicham"].blockTransform = true
