POKEMON["Diancie"] = {
    pTypes = { ELEMENT_ROCK, ELEMENT_FAIRY },
    dexStorage = 10719,
    atk = 100,
    def = 150,
    spAtk = 100,
    spDef = 150,
    energy = 100,
    chance = 100000,
    portrait = 31495,
    dexPortrait = 0,
    fastcallPortrait = 30282,
    catchStorage = -1,
    evolutions = {},
    description = "A sudden transformation of Carbink, its pink, glimmering body is said to be the loveliest sight in the whole world.",
    skills = { "Tackle", 1, "Harden", 1, "Rock Throw", 1, "Smack Down", 8, "Reflect", 12, "Stealth Rock", 18, "Ancient Power", 27, "Flail", 31, "Power Gem", 40, "Stone Edge", 49, "Moonblast", 50, "Light Screen", 60, "Safeguard", 70 },
    abilities = { "Flash" },
    eggGroup = {},
    eggId = 0,
    eggChance = 0,
    specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.CLEAR_BODY },
    learnableTms = { TM_IDS.TOXIC, TM_IDS.BODY_SLAM, TM_IDS.TAKE_DOWN, TM_IDS.HYPER_BEAM, TM_IDS.PSYCHIC, TM_IDS.DOUBLE_TEAM, TM_IDS.REFLECT, TM_IDS.METRONOME, TM_IDS.SWIFT, TM_IDS.REST, TM_IDS.EXPLOSION, TM_IDS.ROCK_SLIDE, TM_IDS.SUBSTITUTE, TM_IDS.SNORE, TM_IDS.PROTECT, TM_IDS.RAIN_DANCE, TM_IDS.ROCK_TOMB, TM_IDS.CALM_MIND, TM_IDS.HAIL, TM_IDS.HIDDEN_POWER, TM_IDS.LIGHT_SCREEN, TM_IDS.SAFEGUARD, TM_IDS.SANDSTORM, TM_IDS.FACADE, TM_IDS.SECRET_POWER },
    eggMoves = {}
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Diancie"] = table.deepcopy(POKEMON["Diancie"])
POKEMON["Mega Diancie"].megaOf = "Diancie"
POKEMON["Mega Diancie"].pTypes = { ELEMENT_ROCK, ELEMENT_FAIRY }
POKEMON["Mega Diancie"].atk = 160
POKEMON["Mega Diancie"].def = 110
POKEMON["Mega Diancie"].spAtk = 160
POKEMON["Mega Diancie"].spDef = 110
POKEMON["Mega Diancie"].specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.MAGIC_BOUNCE }
POKEMON["Mega Diancie"].portrait = 34833
POKEMON["Mega Diancie"].fastcallPortrait = 34115
POKEMON["Mega Diancie"].blockTransform = true
