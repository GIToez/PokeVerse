POKEMON["Scrafty"] = {
    pTypes = { ELEMENT_DARK, ELEMENT_FIGHT },
    dexStorage = 10560,
    atk = 90,
    def = 115,
    spAtk = 45,
    spDef = 115,
    energy = 100,
    chance = 500,
    portrait = 31337,
    dexPortrait = 0,
    fastcallPortrait = 30124,
    catchStorage = -1,
    evolutions = {},
    description = "This POKEMON may be rude, but it takes very good care of its family, its friends, and its turf.",
    skills = { "Tackle", 1, "Headbutt", 1, "Sand-Attack", 1, "Faint Attack", 1, "Low Kick", 16, "Payback", 20, "Brick Break", 23, "Chip Away", 27, "Hi Jump Kick", 31, "Scary Face", 34, "Crunch", 38, "Facade", 42, "Rock Climb", 45, "Focus Punch", 48, "Head Smash", 50 },
    abilities = { "Rock Smash", "Headbutt", POKEMON_ABILITIES.STRENGTH, POKEMON_ABILITIES.DIG },
    eggGroup = { POKEMON_EGG_GROUP_FIELD, POKEMON_EGG_GROUP_DRAGON },
    eggId = 34113,
    eggChance = 20,
    specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.SHED_SKIN },
    learnableTms = { TM_IDS.MEGA_PUNCH, TM_IDS.SWORDS_DANCE, TM_IDS.MEGA_KICK, TM_IDS.TOXIC, TM_IDS.BODY_SLAM, TM_IDS.TAKE_DOWN, TM_IDS.DOUBLE_EDGE, TM_IDS.HYPER_BEAM, TM_IDS.DOUBLE_TEAM, TM_IDS.METRONOME, TM_IDS.REST, TM_IDS.ROCK_SLIDE, TM_IDS.SUBSTITUTE, TM_IDS.CURSE, TM_IDS.SNORE, TM_IDS.PROTECT, TM_IDS.RAIN_DANCE, TM_IDS.IRON_TAIL, TM_IDS.ICE_PUNCH, TM_IDS.SLUDGE_BOMB, TM_IDS.THUNDER_PUNCH, TM_IDS.FIRE_PUNCH, TM_IDS.ROCK_TOMB, TM_IDS.DRAIN_PUNCH, TM_IDS.POISON_JAB, TM_IDS.FOCUS_PUNCH, TM_IDS.DRAGON_CLAW, TM_IDS.ROAR, TM_IDS.BULK_UP, TM_IDS.HIDDEN_POWER, TM_IDS.BRICK_BREAK, TM_IDS.FACADE, TM_IDS.SECRET_POWER },
    eggMoves = { "Acid Spray", "Amnesia", "Counter", "Detect", "Dragon Dance", "Drain Punch", "Fake Out", "Fire Punch", "Ice Punch", "Power-Up Punch", "Quick Guard", "Thunder Punch", "Zen Headbutt" }
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Scrafty"] = table.deepcopy(POKEMON["Scrafty"])
POKEMON["Mega Scrafty"].megaOf = "Scrafty"
POKEMON["Mega Scrafty"].pTypes = { ELEMENT_DARK, ELEMENT_FIGHT }
POKEMON["Mega Scrafty"].atk = 130
POKEMON["Mega Scrafty"].def = 135
POKEMON["Mega Scrafty"].spAtk = 55
POKEMON["Mega Scrafty"].spDef = 135
POKEMON["Mega Scrafty"].specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.INTIMIDATE }
POKEMON["Mega Scrafty"].portrait = 34844
POKEMON["Mega Scrafty"].fastcallPortrait = 34126
POKEMON["Mega Scrafty"].blockTransform = true
