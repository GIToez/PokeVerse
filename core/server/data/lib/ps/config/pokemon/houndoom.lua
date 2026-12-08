POKEMON["Houndoom"] = {
    pTypes = { ELEMENT_DARK, ELEMENT_FIRE },
    dexStorage = 10229,
    atk = 90,
    def = 50,
    spAtk = 110,
    spDef = 80,
    energy = 100,
    chance = 800,
    portrait = 17518,
    dexPortrait = 15876,
    fastcallPortrait = 16076,
    catchStorage = 16229,
    evolutions = {},
    description = "Upon hearing its eerie howls, other POKEMON get the shivers and head straight back to their nests.",
    skills = { "Tackle", 1, "Inferno", 1, "Nasty Plot", 1, "Thunder Fang", 1, "Ember", 1, "Smog", 1, "Roar", 13, "Bite", 16, "Fire Fang", 28, "Faint Attack", 32, "Foul Play", 40, "Flamethrower", 44, "Crunch", 49 },
    abilities = { POKEMON_ABILITIES.STRENGTH, "Rock Smash", "Ride", "Headbutt" },
    eggGroup = { POKEMON_EGG_GROUP_FIELD },
    eggId = 17779,
    eggChance = 20,
    specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.EARLY_BIRD, POKEMON_SPECIAL_ABILITY_IDS.FLASH_FIRE },
    learnableTms = { TM_IDS.FLAMETHROWER, TM_IDS.NIGHTMARE, TM_IDS.SLUDGE_BOMB, TM_IDS.MUD_SLAP, TM_IDS.SHADOW_BALL, TM_IDS.IRON_TAIL, TM_IDS.HEADBUTT, TM_IDS.DREAM_EATER, TM_IDS.SWIFT, TM_IDS.FIRE_BLAST, TM_IDS.TOXIC, TM_IDS.DOUBLE_EDGE, TM_IDS.HYPER_BEAM, TM_IDS.RAGE, TM_IDS.SOLAR_BEAM, TM_IDS.MIMIC, TM_IDS.DOUBLE_TEAM, TM_IDS.REST, TM_IDS.BIDE, TM_IDS.SUBSTITUTE, TM_IDS.ROAR, TM_IDS.TAUNT, TM_IDS.OVERHEAT },
    eggMoves = { "Beat Up", "Counter", "Destiny Bond", "Feint", "Fire Fang", "Fire Spin", "Nasty Plot", "Punishment", "Pursuit", "Rage", "Reversal", "Spite", "Sucker Punch", "Thunder Fang" }
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Houndoom"] = table.deepcopy(POKEMON["Houndoom"])
POKEMON["Mega Houndoom"].megaOf = "Houndoom"
POKEMON["Mega Houndoom"].pTypes = { ELEMENT_DARK, ELEMENT_FIRE }
POKEMON["Mega Houndoom"].atk = 90
POKEMON["Mega Houndoom"].def = 90
POKEMON["Mega Houndoom"].spAtk = 140
POKEMON["Mega Houndoom"].spDef = 90
POKEMON["Mega Houndoom"].specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.SOLAR_POWER }
POKEMON["Mega Houndoom"].portrait = 34841
POKEMON["Mega Houndoom"].fastcallPortrait = 34123
POKEMON["Mega Houndoom"].blockTransform = true
