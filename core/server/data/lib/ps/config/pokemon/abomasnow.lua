POKEMON["Abomasnow"] = {
    pTypes = { ELEMENT_GRASS, ELEMENT_ICE },
    dexStorage = 10460,
    atk = 92,
    def = 75,
    spAtk = 92,
    spDef = 85,
    energy = 100,
    chance = 500,
    portrait = 30411,
    dexPortrait = 0,
    fastcallPortrait = 29079,
    catchStorage = -1,
    evolutions = {},
    description = "They appear when the snow flowers bloom. When the petals fall, they retreat to places unknown again.",
    skills = { "Tackle", 1, "Ice Punch", 1, "Powder Snow", 1, "Razor Leaf", 1, "Icy Wind", 1, "Grass Whistle", 13, "Mist", 21, "Ice Shard", 26, "Ingrain", 31, "Wood Hammer", 36, "Blizzard", 41, "Sheer Cold", 46 },
    abilities = { "Rock Smash", "Headbutt", "Flash", POKEMON_ABILITIES.STRENGTH },
    eggGroup = { POKEMON_EGG_GROUP_MONSTER, POKEMON_EGG_GROUP_GRASS },
    eggId = 30974,
    eggChance = 20,
    specialAbilities = {},
    learnableTms = { TM_IDS.SWORDS_DANCE, TM_IDS.TOXIC, TM_IDS.ICE_BEAM, TM_IDS.BLIZZARD, TM_IDS.HYPER_BEAM, TM_IDS.SOLAR_BEAM, TM_IDS.EARTHQUAKE, TM_IDS.DOUBLE_TEAM, TM_IDS.REST, TM_IDS.ROCK_SLIDE, TM_IDS.SUBSTITUTE, TM_IDS.PROTECT, TM_IDS.RAIN_DANCE, TM_IDS.GIGA_DRAIN, TM_IDS.IRON_TAIL, TM_IDS.SHADOW_BALL, TM_IDS.WATER_PULSE, TM_IDS.ROCK_TOMB, TM_IDS.ENERGY_BALL, TM_IDS.AVALANCHE, TM_IDS.FOCUS_PUNCH, TM_IDS.HAIL, TM_IDS.BULLET_SEED, TM_IDS.HIDDEN_POWER, TM_IDS.LIGHT_SCREEN, TM_IDS.SAFEGUARD, TM_IDS.BRICK_BREAK, TM_IDS.FACADE, TM_IDS.SECRET_POWER },
    eggMoves = { "Avalanche", "Bullet Seed", "Double-Edge", "Leech Seed", "Magical Leaf", "Mist", "Seed Bomb", "Skull Bash", "Stomp", "Weather Ball" }
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Abomasnow"] = table.deepcopy(POKEMON["Abomasnow"])
POKEMON["Mega Abomasnow"].megaOf = "Abomasnow"
POKEMON["Mega Abomasnow"].pTypes = { ELEMENT_GRASS, ELEMENT_ICE }
POKEMON["Mega Abomasnow"].atk = 132
POKEMON["Mega Abomasnow"].def = 105
POKEMON["Mega Abomasnow"].spAtk = 132
POKEMON["Mega Abomasnow"].spDef = 105
POKEMON["Mega Abomasnow"].portrait = 34827
POKEMON["Mega Abomasnow"].fastcallPortrait = 34109
POKEMON["Mega Abomasnow"].blockTransform = true
