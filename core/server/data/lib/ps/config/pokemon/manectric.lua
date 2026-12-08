POKEMON["Manectric"] = {
    pTypes = { ELEMENT_ELECTRIC },
    dexStorage = 10310,
    atk = 75,
    def = 60,
    spAtk = 105,
    spDef = 60,
    energy = 100,
    chance = 500,
    portrait = 28460,
    dexPortrait = -1,
    fastcallPortrait = 27304,
    catchStorage = -1,
    evolutions = {  },
    description = "It rarely appears before people. It is said to nest where lightning has fallen.",
    skills = { "Tackle", 1, "Fire Fang", 1, "Thunder Wave", 1, "Quick Attack", 10, "Spark", 13, "Thunder Fang", 19, "Bite", 24, "Discharge", 29, "Roar", 34, "Wild Charge", 39, "Charge", 44, "Thunder", 49 },
    abilities = { "Strenght", "Flash", "Ride", POKEMON_ABILITIES.FIND },
    eggGroup = { POKEMON_EGG_GROUP_FIELD },
    eggId = 28550,
    eggChance = 20,
    specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.LIGHTNINGROD, POKEMON_SPECIAL_ABILITY_IDS.STATIC },
    learnableTms = { TM_IDS.TOXIC, TM_IDS.PROTECT, TM_IDS.RAIN_DANCE, TM_IDS.THUNDERBOLT, TM_IDS.THUNDER, TM_IDS.DOUBLE_TEAM, TM_IDS.FLAMETHROWER, TM_IDS.REST, TM_IDS.THUNDER_WAVE, TM_IDS.SUBSTITUTE, TM_IDS.HYPER_BEAM, TM_IDS.ROAR, TM_IDS.LIGHT_SCREEN, TM_IDS.SHOCK_WAVE, TM_IDS.OVERHEAT },
    eggMoves = { "Crunch", "Curse", "Eerie Impulse", "Electro Ball", "Flame Burst", "Headbutt", "Shock Wave", "Swift", "Ice Fang", "Uproar" }
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Manectric"] = table.deepcopy(POKEMON["Manectric"])
POKEMON["Mega Manectric"].megaOf = "Manectric"
POKEMON["Mega Manectric"].pTypes = { ELEMENT_ELECTRIC }
POKEMON["Mega Manectric"].atk = 75
POKEMON["Mega Manectric"].def = 80
POKEMON["Mega Manectric"].spAtk = 135
POKEMON["Mega Manectric"].spDef = 80
POKEMON["Mega Manectric"].specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.INTIMIDATE }
POKEMON["Mega Manectric"].portrait = 34843
POKEMON["Mega Manectric"].fastcallPortrait = 34125
POKEMON["Mega Manectric"].blockTransform = true
