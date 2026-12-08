POKEMON["Excadrill"] = {
    pTypes = { ELEMENT_GROUND, ELEMENT_STEEL },
    dexStorage = 10530,
    atk = 135,
    def = 60,
    spAtk = 50,
    spDef = 65,
    energy = 100,
    chance = 500,
    portrait = 31307,
    dexPortrait = 0,
    fastcallPortrait = 30094,
    catchStorage = -1,
    evolutions = {},
    description = "It can help in tunnel construction. Its drill has evolved into steel strong enough to bore through iron plates.",
    skills = { "Tackle", 1, "Horn Drill", 1, "Scratch", 1, "Mud Sport", 1, "Rapid Spin", 1, "Mud-Slap", 1, "Fury Swipes", 12, "Metal Claw", 15, "Dig", 19, "Hone Claws", 22, "Slash", 26, "Rock Slide", 29, "Earthquake", 33, "Swords Dance", 36, "Sandstorm", 40, "Drill Run", 43, "Fissure", 47 },
    abilities = { "Cut", "Rock Smash", POKEMON_ABILITIES.STRENGTH, POKEMON_ABILITIES.DIG },
    eggGroup = { POKEMON_EGG_GROUP_FIELD },
    eggId = 34098,
    eggChance = 20,
    specialAbilities = { POKEMON_SPECIAL_ABILITY_IDS.SAND_FORCE },
    learnableTms = { TM_IDS.SWORDS_DANCE, TM_IDS.TOXIC, TM_IDS.BODY_SLAM, TM_IDS.TAKE_DOWN, TM_IDS.DOUBLE_EDGE, TM_IDS.HYPER_BEAM, TM_IDS.EARTHQUAKE, TM_IDS.DOUBLE_TEAM, TM_IDS.REST, TM_IDS.ROCK_SLIDE, TM_IDS.SUBSTITUTE, TM_IDS.CURSE, TM_IDS.SNORE, TM_IDS.PROTECT, TM_IDS.MUD_SLAP, TM_IDS.SLUDGE_BOMB, TM_IDS.ROCK_TOMB, TM_IDS.AERIAL_ACE, TM_IDS.POISON_JAB, TM_IDS.HIDDEN_POWER, TM_IDS.BRICK_BREAK, TM_IDS.SANDSTORM, TM_IDS.FACADE, TM_IDS.SECRET_POWER },
    eggMoves = { "Crush Claw", "Earth Power", "Iron Defense", "Metal Sound", "Rapid Spin", "Rock Climb", "Skull Bash", "Slash", "Submission" }
}

-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught
POKEMON["Mega Excadrill"] = table.deepcopy(POKEMON["Excadrill"])
POKEMON["Mega Excadrill"].megaOf = "Excadrill"
POKEMON["Mega Excadrill"].pTypes = { ELEMENT_GROUND, ELEMENT_STEEL }
POKEMON["Mega Excadrill"].atk = 165
POKEMON["Mega Excadrill"].def = 100
POKEMON["Mega Excadrill"].spAtk = 65
POKEMON["Mega Excadrill"].spDef = 65
POKEMON["Mega Excadrill"].portrait = 34837
POKEMON["Mega Excadrill"].fastcallPortrait = 34119
POKEMON["Mega Excadrill"].blockTransform = true
