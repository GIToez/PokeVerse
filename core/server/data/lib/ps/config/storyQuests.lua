-- The regions' main stories, told with the anime's people (docs/story-quests.md). Each region's
-- quests go into QUESTS by NPC name like Kanto's (002-quest.lua adds them; Ash Ketchum's join his
-- Kanto ones, told apart by startPosition). Where everyone stands is in storyPlaces.lua, written
-- by scripts/mapper/build_story_quests.py, which also puts the NPCs and the tiles on the map.
--
-- Three kinds of steps, all done by storages the quest log follows (quest.steps):
--   StoryTrainers  a trainer to beat once (npc/scripts/npcbattle_story.lua), by NPC name
--   StoryTiles     a spot to walk to (an activation tile with the action id, activationTile.lua),
--                  that may hand over an item
--   another NPC's quest started for the trainer (Mr. Pokemon's, by Ash's onStart)
--
-- Storages: quests 44000-44099, tiles' action ids 44100-44199, trainers 44500-44999 (two each:
-- the last battle and the level, getPlayerDefeatedNPC).

local QUEST_TYPE = { BRING_ITEMS = 0, DEFEAT_POKEMON = 3, CATCH_POKEMON = 4, CUSTOM = 5 }
local REWARD_TYPE = { ITEM = 1 } -- as in 003-quest.lua
local P = STORY_PLACES or {}

local function finished(cid, storage) return getCreatureStorage(cid, storage) == QUEST_STATUS.FINISHED end
local function started(cid, storage) return getCreatureStorage(cid, storage) == QUEST_STATUS.STARTED end
local function beat(cid, storage) return getPlayerDefeatedNPC(cid, storage) end
local function money(count) return { type = REWARD_TYPE.ITEM, id = 2152, count = count } end
local function item(id, count) return { type = REWARD_TYPE.ITEM, id = id, count = count } end

local GREAT_POTION, ENERGY_POTION = 12245, 13653
local MYSTERY_EGG, ROCKET_ORDERS, RED_SCALE, SILVER_WING, RAINBOW_WING = 34868, 34869, 34870, 34871, 34872

-- Johto ---------------------------------------------------------------------------------------
local J = {
    EGG = 44000, MR_POKEMON = 44001, WELL = 44002, GOLDENROD = 44003, RED_GYARADOS = 44004,
    RED_SCALE_FOUND = 44005, HIDEOUT = 44006, RADIO_TOWER = 44007, BURNED_TOWER = 44008,
    WINGS = 44009, SILVER_WING_FOUND = 44010, BELL_TOWER_TOP = 44011,
}
-- the level storage of each trainer (the last battle is one less)
local T = {
    SILVER = 44501, WELL_GRUNT_1 = 44503, WELL_GRUNT_2 = 44505, PROTON = 44507, SALESMAN = 44509,
    HIDEOUT_GRUNT = 44511, PETREL = 44513, RADIO_GRUNT = 44515, ARIANA = 44517, ARCHER = 44519, EUSINE = 44521,
}
STORY_STORAGES = { johto = J, johtoTrainers = T }

StoryTrainers = {
    ["Silver"] = {
        storage = T.SILVER, level = 12, team = { "Totodile", "Gastly", "Zubat" },
        required = function(cid) return finished(cid, J.MR_POKEMON) and not finished(cid, J.EGG) end,
        idle = "... What are you staring at? Get lost.",
        intro = "You got a Pokemon from Elm's crowd too? Let's see if you deserve it. {Battle} me!",
        after = "Hmph. I'm going to be the strongest trainer in the world. Remember the name Silver.",
    },
    ["Rocket Grunt Dex"] = {
        storage = T.WELL_GRUNT_1, level = 16, team = { "Rattata", "Zubat", "Ekans" },
        required = function(cid) return started(cid, J.WELL) end,
        idle = "Nothing to see down here, kid. Just a well.",
        intro = "Slowpoke Tails sell for a fortune! Want to stop us? Then {battle} me!",
        after = "Ugh... the boss is further in. He won't go easy on you.",
    },
    ["Rocket Grunt Lyle"] = {
        storage = T.WELL_GRUNT_2, level = 17, team = { "Koffing", "Rattata", "Zubat" },
        required = function(cid) return started(cid, J.WELL) end,
        idle = "Beat it. Team Rocket business.",
        intro = "You got past Dex? Not past me! {Battle}!",
        after = "Executive Proton is by the Slowpoke pool. Good luck, you'll need it.",
    },
    ["Executive Proton"] = {
        storage = T.PROTON, level = 19, team = { "Zubat", "Koffing", "Golbat" },
        required = function(cid) return started(cid, J.WELL) and beat(cid, T.WELL_GRUNT_1) and beat(cid, T.WELL_GRUNT_2) end,
        requiredMessage = "My grunts will deal with you first. Beat them, if you can.",
        idle = "Team Rocket is back, and Johto is ours.",
        intro = "I'm the scariest man in Team Rocket, and you're interrupting the harvest. {Battle}!",
        after = "Fine, we'll leave the Slowpoke alone... this time. Team Rocket has bigger plans.",
    },
    ["Shady Salesman"] = {
        storage = T.SALESMAN, level = 31, team = { "Koffing", "Grimer", "Ekans", "Raticate" },
        required = function(cid) return started(cid, J.GOLDENROD) end,
        idle = "Tasty Slowpoke Tails! Get them while they last! ... Not buying? Move along.",
        intro = "You've been asking about my Slowpoke Tails, huh? A nosy kid. Let's {battle} and settle it.",
        after = "Okay, okay! I work for Team Rocket. Take those orders and leave me alone!",
        onWin = function(cid)
            if (getPlayerItemCount(cid, ROCKET_ORDERS) == 0) then
                doPlayerAddItem(cid, ROCKET_ORDERS, 1)
                doPlayerSendTextMessage(cid, MESSAGE_EVENT_ADVANCE, __L(cid, "The salesman dropped a crumpled note: rocket orders."))
            end
        end,
    },
    ["Rocket Grunt Myra"] = {
        storage = T.HIDEOUT_GRUNT, level = 36, team = { "Raticate", "Golbat", "Koffing", "Arbok" },
        required = function(cid) return started(cid, J.HIDEOUT) end,
        idle = "How did a kid get down here?",
        intro = "The signal must not stop! {Battle}!",
        after = "The executive is in the room at the bottom. You'll never get past him.",
    },
    ["Executive Petrel"] = {
        storage = T.PETREL, level = 39, team = { "Koffing", "Weezing", "Raticate", "Golbat" },
        required = function(cid) return started(cid, J.HIDEOUT) and beat(cid, T.HIDEOUT_GRUNT) end,
        requiredMessage = "Who let you in? My grunt upstairs will throw you out.",
        idle = "The Magikarp are evolving nicely, don't you think?",
        intro = "Our radio signal forces the Magikarp of the lake to evolve. Brilliant, isn't it? Try and stop it! {Battle}!",
        after = "Bah! Shut the signal down then. It was only a test anyway. Goldenrod will hear from us soon.",
    },
    ["Rocket Grunt Vance"] = {
        storage = T.RADIO_GRUNT, level = 41, team = { "Golbat", "Muk", "Arbok", "Raticate" },
        required = function(cid) return started(cid, J.RADIO_TOWER) end,
        idle = "The Radio Tower is closed. Team Rocket's orders.",
        intro = "We've taken over the Radio Tower! Giovanni will hear us wherever he is! {Battle}!",
        after = "Executive Ariana is upstairs. She'll finish you.",
    },
    ["Executive Ariana"] = {
        storage = T.ARIANA, level = 43, team = { "Arbok", "Vileplume", "Murkrow", "Weezing" },
        required = function(cid) return started(cid, J.RADIO_TOWER) and beat(cid, T.RADIO_GRUNT) end,
        requiredMessage = "You haven't even beaten the grunts downstairs. Come back when you're worth my time.",
        idle = "Team Rocket will rise again.",
        intro = "A child playing hero? How tiresome. {Battle}!",
        after = "Not bad... but Archer is the one in charge. He's on the floor above.",
    },
    ["Executive Archer"] = {
        storage = T.ARCHER, level = 46, team = { "Houndour", "Koffing", "Houndoom", "Golbat", "Weezing" },
        required = function(cid) return started(cid, J.RADIO_TOWER) and beat(cid, T.ARIANA) end,
        requiredMessage = "Ariana is on the floor below. Get past her first.",
        idle = "Giovanni will come back. He must.",
        intro = "We meant to call Giovanni back with this broadcast. I won't let a child spoil it. {Battle}!",
        after = "We failed... Team Rocket is finished. Giovanni, forgive us.",
    },
    ["Eusine"] = {
        storage = T.EUSINE, level = 50, team = { "Drowzee", "Haunter", "Electrode", "Hypno" },
        required = function(cid) return started(cid, J.BURNED_TOWER) end,
        idle = "I am Eusine. I follow the legendary Suicune. One day it will come to me.",
        intro = "You've come to see the legendary beasts too? Show me your strength, then. {Battle}!",
        after = "Suicune, Entei and Raikou were reborn here when the tower burned. Ho-Oh brought them back to life. Tell your friend.",
    },
}

StoryTiles = {
    [44100] = {
        quest = J.RED_GYARADOS, storage = J.RED_SCALE_FOUND, item = RED_SCALE,
        text = "Something glitters in the shallows: a red scale, shed by the Red Gyarados.",
    },
    [44101] = {
        quest = J.WINGS, storage = J.SILVER_WING_FOUND, item = SILVER_WING,
        text = "Wedged behind the captain's desk, you find a silver-colored feather: the Silver Wing!",
    },
    [44102] = {
        quest = J.WINGS, storage = J.BELL_TOWER_TOP, needs = J.SILVER_WING_FOUND,
        notYet = "The bells are silent. Misty said you need the Silver Wing first.",
        text = "The Silver Wing glows and the tower's bells ring out on their own. Far away, a great bird cries.",
    },
}

STORY_QUESTS_CONFIG = {
    ["Ash Ketchum"] = {
        -- Johto Main #01: The Mystery Egg (New Bark)
        {
            storage = J.EGG,
            talk_questStarting = "Hey, welcome to Johto! I'm Ash, from Pallet Town. Professor Elm got a call from his friend Mr. Pokemon about some strange discovery. Pikachu and I can't leave the lab right now... could you go for us?",
            talk_questStarted = "Mr. Pokemon lives in the house just north of Cherrygrove City, where Route 30 starts. Bring back whatever he found!",
            talk_questFinishing = "You're back! Did you get it from Mr. Pokemon?",
            talk_questFinished = "An egg?! Professor Elm is going to love this. And a red-haired kid challenged you on the way? Sounds like someone who stole a Pokemon from the lab... Thanks, you're a real Pokemon trainer! Brock is in Azalea Town; he wrote that something is wrong with the Slowpoke there.",
            talk_questFinishFail = "Not yet? Mr. Pokemon is north of Cherrygrove. Oh, and watch out for that kid hanging around the road there.",
            talk_questDone = "Professor Elm is studying the egg day and night. I can't wait to see what hatches!",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return finished(cid, J.MR_POKEMON) and beat(cid, T.SILVER) end,
            requiredLevel = 8,
            rewardExp = 4000,
            rewardItems = { money(10), item(GREAT_POTION, 5) },
            onStart = function(cid) doCreatureSetStorage(cid, J.MR_POKEMON, QUEST_STATUS.STARTED) end,
            onEnd = function(cid) doPlayerRemoveItem(cid, MYSTERY_EGG, getPlayerItemCount(cid, MYSTERY_EGG)) end,
            steps = {
                { storage = J.MR_POKEMON, pos = P.mr_pokemon, label = "Visit Mr. Pokemon" },
                { battle = T.SILVER, pos = P.silver, label = "Battle the rival on Route 30" },
            },
            startPosition = P.ash_newbark,
            finishPosition = P.ash_newbark,
        },
        -- Johto Main #04: The Red Gyarados (Lake of Rage)
        {
            storage = J.RED_GYARADOS,
            talk_questStarting = "Can you believe it? A red Gyarados! Everyone says the Magikarp here are evolving all at once and going wild. Something's not right. Will you help me look around?",
            talk_questStarted = "The Red Gyarados keeps to the west shore of the lake. If it's been there, it may have left something behind. Search the shore!",
            talk_questFinishing = "Did you find anything on the shore?",
            talk_questFinished = "A red scale! So the Red Gyarados is real... and Misty heard a strange radio noise all over the lake. I bet Team Rocket is behind this. Talk to me again when you're ready.",
            talk_questFinishFail = "Nothing yet? Try the west shore.",
            talk_questDone = "The lake is calm again. The Magikarp can grow up at their own pace.",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return finished(cid, J.RED_SCALE_FOUND) end,
            requiredLevel = 33,
            canStart = function(cid) return finished(cid, J.GOLDENROD) end,
            rewardExp = 30000,
            rewardItems = { money(25), item(GREAT_POTION, 10) },
            steps = {
                { storage = J.RED_SCALE_FOUND, pos = P.tile_red_scale, label = "Search the west shore" },
            },
            startPosition = P.ash_lake,
            finishPosition = P.ash_lake,
        },
        -- Johto Main #04, part two: the hideout under Mahogany
        {
            storage = J.HIDEOUT,
            talk_questStarting = "The orders you found said Team Rocket is testing a signal here. It must come from Mahogany Town, just south. Let's shut it down!",
            talk_questStarted = "There's a souvenir shop in Mahogany with stairs going down behind the counter. That's their hideout! Beat whoever is running it.",
            talk_questFinishing = "Is the signal off?",
            talk_questFinished = "You did it! The Magikarp are calming down. But if this was only a test... Team Rocket must be planning something big in Goldenrod. Meet me by the Radio Tower!",
            talk_questFinishFail = "The Magikarp are still going crazy. The hideout is under the Mahogany souvenir shop!",
            talk_questDone = "",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return beat(cid, T.PETREL) end,
            requiredLevel = 35,
            canStart = function(cid) return finished(cid, J.RED_GYARADOS) end,
            rewardExp = 55000,
            rewardItems = { money(30), item(ENERGY_POTION, 15) },
            onEnd = function(cid) doPlayerRemoveItem(cid, RED_SCALE, getPlayerItemCount(cid, RED_SCALE)) end,
            steps = {
                { battle = T.HIDEOUT_GRUNT, pos = P.grunt_hideout, label = "Battle the grunt in the hideout" },
                { battle = T.PETREL, pos = P.petrel, label = "Battle Executive Petrel" },
            },
            startPosition = P.ash_lake,
            finishPosition = P.ash_lake,
        },
        -- Johto Main #05: The Radio Tower (Goldenrod)
        {
            storage = J.RADIO_TOWER,
            talk_questStarting = "Team Rocket took over the Radio Tower! They're broadcasting a message to call their boss Giovanni back. We have to stop them. Are you in?",
            talk_questStarted = "Pikachu and I will keep watch out here. Climb the tower and beat every Rocket on the way to the top!",
            talk_questFinishing = "Is it over? Did you beat their leader?",
            talk_questFinished = "Team Rocket is done for! Goldenrod's radio is back on air. You're amazing! Come find me in Ecruteak City; I've heard stories about the towers there and the legendary Pokemon.",
            talk_questFinishFail = "They're still broadcasting! Archer must be at the top.",
            talk_questDone = "",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return beat(cid, T.ARCHER) end,
            requiredLevel = 40,
            canStart = function(cid) return finished(cid, J.HIDEOUT) end,
            rewardExp = 70000,
            rewardItems = { money(40), item(GREAT_POTION, 15), item(ENERGY_POTION, 15) },
            steps = {
                { battle = T.RADIO_GRUNT, pos = P.grunt_radio, label = "Battle the grunt on the second floor" },
                { battle = T.ARIANA, pos = P.ariana, label = "Battle Executive Ariana" },
                { battle = T.ARCHER, pos = P.archer, label = "Battle Executive Archer" },
            },
            startPosition = P.ash_radio,
            finishPosition = P.ash_radio,
        },
        -- Johto Main #06, part one: the Burned Tower (Ecruteak)
        {
            storage = J.BURNED_TOWER,
            talk_questStarting = "This is the Burned Tower. People say three Pokemon died in the fire long ago, and Ho-Oh brought them back. A man named Eusine is inside, chasing Suicune. Want to meet him?",
            talk_questStarted = "Eusine is in the middle of the tower, by the fallen pillar. He only talks to trainers who can beat him!",
            talk_questFinishing = "What did Eusine say?",
            talk_questFinished = "Raikou, Entei and Suicune... reborn by Ho-Oh! I saw Ho-Oh on the very first day of my journey, you know. Misty is by the Bell Tower; she has an idea how to call it. Go see her!",
            talk_questFinishFail = "He's inside the Burned Tower, by the fallen pillar.",
            talk_questDone = "Someday I'll battle Ho-Oh. I just know it.",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return beat(cid, T.EUSINE) end,
            requiredLevel = 48,
            canStart = function(cid) return finished(cid, J.RADIO_TOWER) end,
            rewardExp = 100000,
            rewardItems = { money(50), item(ENERGY_POTION, 20) },
            steps = {
                { battle = T.EUSINE, pos = P.eusine, label = "Battle Eusine" },
            },
            startPosition = P.ash_ecruteak,
            finishPosition = P.ash_ecruteak,
        },
    },

    ["Mr. Pokemon"] = {
        {
            -- started by Ash (Johto Main #01)
            storage = J.MR_POKEMON,
            talk_questStarting = "",
            talk_questStarted = "",
            talk_questFinishing = "Ah, you came for Professor Elm! Are you here for the discovery?",
            talk_questFinished = "Here it is: an egg! A Day-Care couple gave it to me and I've never seen one like it. Take it to Professor Elm. Oh, and a gloomy red-haired boy went by not long ago... be careful on your way back.",
            talk_questFinishFail = "Hmm?",
            talk_questDone = "I travel the world collecting curiosities. That egg was my best find in years!",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return true end,
            rewardItems = { item(MYSTERY_EGG, 1) },
            rewardExp = 0,
            blockStart = true,
            startPosition = P.mr_pokemon,
            finishPosition = P.mr_pokemon,
        },
    },

    ["Brock Harrison"] = {
        -- Johto Main #02: Slowpoke Well (Azalea)
        {
            storage = J.WELL,
            talk_questStarting = "Hi, I'm Brock! Ash's friend. Kurt the Poke Ball maker says all of Azalea's Slowpoke have disappeared, and people saw men in black going into the well. I don't like this. Can you help?",
            talk_questStarted = "Climb down the trapdoor next to the well. Team Rocket is cutting off the Slowpoke's tails to sell them! Beat their grunts and whoever is giving the orders.",
            talk_questFinishing = "Is everything all right down there?",
            talk_questFinished = "The Slowpoke are safe! You know, there's no cure for a broken heart... but there is one for a missing tail: it grows back. Misty went to Goldenrod; she'll want to hear about this.",
            talk_questFinishFail = "Team Rocket is still in the well. Their leader is down by the Slowpoke pool.",
            talk_questDone = "Kurt says thanks. Maybe someday he'll make you a special Poke Ball.",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return beat(cid, T.PROTON) end,
            requiredLevel = 15,
            canStart = function(cid) return finished(cid, J.EGG) end,
            rewardExp = 13000,
            rewardItems = { money(15), item(GREAT_POTION, 5), item(ENERGY_POTION, 5) },
            steps = {
                { battle = T.WELL_GRUNT_1, pos = P.grunt_well_1, label = "Battle the grunt in the well" },
                { battle = T.WELL_GRUNT_2, pos = P.grunt_well_2, label = "Battle the second grunt" },
                { battle = T.PROTON, pos = P.proton, label = "Battle Executive Proton" },
            },
            startPosition = P.brock_azalea,
            finishPosition = P.brock_azalea,
        },
    },

    ["Misty Waterflower"] = {
        -- Johto Main #03: Goldenrod
        {
            storage = J.GOLDENROD,
            talk_questStarting = "Oh, you're the one who helped Brock! I'm Misty, Cerulean's Gym Leader. Somebody here in Goldenrod is selling Slowpoke Tails. That has to be Team Rocket! Will you find out who?",
            talk_questStarted = "There's a fishy salesman by the fountain. Make him talk!",
            talk_questFinishing = "So, was it Team Rocket?",
            talk_questFinished = "Orders to meet at the Lake of Rage and test a signal on the Magikarp? Poor Magikarp! Ash already went up north to the Lake of Rage. Go and help him!",
            talk_questFinishFail = "He's still out there selling those tails! He stands just west of the fountain.",
            talk_questDone = "Water Pokemon are the best, don't you think?",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return beat(cid, T.SALESMAN) end,
            requiredLevel = 28,
            canStart = function(cid) return finished(cid, J.WELL) end,
            rewardExp = 36000,
            rewardItems = { money(20), item(GREAT_POTION, 10) },
            onEnd = function(cid) doPlayerRemoveItem(cid, ROCKET_ORDERS, getPlayerItemCount(cid, ROCKET_ORDERS)) end,
            steps = {
                { battle = T.SALESMAN, pos = P.salesman, label = "Battle the shady salesman" },
            },
            startPosition = P.misty_goldenrod,
            finishPosition = P.misty_goldenrod,
        },
        -- Johto Main #06, part two: the Silver Wing (Ecruteak)
        {
            storage = J.WINGS,
            talk_questStarting = "There you are! The legends say Ho-Oh comes to the Bell Tower when it hears the bells, and that the Silver Wing makes them ring. Want to try?",
            talk_questStarted = "The Silver Wing sank with a ship, the I.S.S. Raspberry. Its wreck lies south of the Whirl Islands; look in the captain's cabin. Then take the wing to the top of the Bell Tower!",
            talk_questFinishing = "Did the bells ring?",
            talk_questFinished = "I heard them from here! And look at the sky... a rainbow! Ho-Oh is out there somewhere. Keep this rainbow-colored feather I found at the foot of the tower; it's yours. You've done everything Johto needed and more. Thank you!",
            talk_questFinishFail = "Not yet? The wreck is south of the Whirl Islands, and the bells are at the top of the Bell Tower.",
            talk_questDone = "Whenever I hear the bells, I think of you. Good luck out there!",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return finished(cid, J.SILVER_WING_FOUND) and finished(cid, J.BELL_TOWER_TOP) end,
            requiredLevel = 50,
            canStart = function(cid) return finished(cid, J.BURNED_TOWER) end,
            rewardExp = 120000,
            rewardItems = { money(60), item(GREAT_POTION, 20), item(ENERGY_POTION, 20), item(RAINBOW_WING, 1) },
            onEnd = function(cid) doPlayerRemoveItem(cid, SILVER_WING, getPlayerItemCount(cid, SILVER_WING)) end,
            steps = {
                { storage = J.SILVER_WING_FOUND, pos = P.tile_silver_wing, label = "Search the captain's cabin of the wreck" },
                { storage = J.BELL_TOWER_TOP, pos = P.tile_bell_tower, label = "Ring the bells at the top of the Bell Tower" },
            },
            startPosition = P.misty_ecruteak,
            finishPosition = P.misty_ecruteak,
        },
    },
}

-- Hoenn ----------------------------------------------------------------------------------------
-- Team Magma and Team Aqua, with May, Max, Brock and Ash. (Hoenn's map has no Weather Institute or
-- Seafloor Cavern: the teams meet you on Route 119 and in the cave under Sootopolis. Their hideouts
-- are caves east of Jagged Pass and in Lilycove's east sea cliff.)
local DEVON_GOODS, METEORITE = 34873, 34874
local H = {
    DEVON_GOODS = 44020, STERN = 44021, METEORITE = 44022, WEATHER = 44023, ORBS = 44024,
    ORBS_SEEN = 44025, HIDEOUTS = 44026, CAVE = 44027, CAVE_CALM = 44028,
}
local HT = {
    FINN = 44531, DIRK = 44533, TABITHA = 44535, CORAL = 44537, SHELLY = 44539, BLAZE = 44541,
    MARINA = 44543, COURTNEY = 44545, MATT = 44547, MAXIE = 44549, ARCHIE = 44551,
}
STORY_STORAGES.hoenn, STORY_STORAGES.hoennTrainers = H, HT

local function addTrainers(list)
    for name, t in pairs(list) do
        StoryTrainers[name] = t
    end
end
local function addQuests(list)
    for name, quests in pairs(list) do
        STORY_QUESTS_CONFIG[name] = STORY_QUESTS_CONFIG[name] or {}
        for _, quest in ipairs(quests) do
            table.insert(STORY_QUESTS_CONFIG[name], quest)
        end
    end
end

addTrainers({
    ["Aqua Grunt Finn"] = {
        storage = HT.FINN, level = 14, team = { "Poochyena", "Carvanha" },
        required = function(cid) return started(cid, H.DEVON_GOODS) end,
        idle = "Nothing to see in this tunnel. Shoo!",
        intro = "These Devon Goods are Team Aqua's now! Want them back? {Battle} me!",
        after = "Fine, take the stupid parcel! Team Aqua will expand the sea anyway.",
        onWin = function(cid)
            if (getPlayerItemCount(cid, DEVON_GOODS) == 0) then
                doPlayerAddItem(cid, DEVON_GOODS, 1)
                doPlayerSendTextMessage(cid, MESSAGE_EVENT_ADVANCE, __L(cid, "You got the Devon Goods back."))
            end
        end,
    },
    ["Magma Grunt Dirk"] = {
        storage = HT.DIRK, level = 24, team = { "Numel", "Poochyena", "Zubat" },
        required = function(cid) return started(cid, H.METEORITE) end,
        idle = "Team Magma is busy here. Move along.",
        intro = "We came for the meteorite and we got it. You won't stop Team Magma! {Battle}!",
        after = "Too late! Admin Tabitha took the meteorite up Mt. Chimney.",
    },
    ["Magma Admin Tabitha"] = {
        storage = HT.TABITHA, level = 29, team = { "Numel", "Mightyena", "Zubat", "Camerupt" },
        required = function(cid) return started(cid, H.METEORITE) and beat(cid, HT.DIRK) end,
        requiredMessage = "Who are you? My grunt at Meteor Falls should have stopped people like you.",
        idle = "The volcano sleeps. Not for long.",
        intro = "With this meteorite in the machine, Mt. Chimney will erupt and the land will grow! {Battle}!",
        after = "Hah... keep your meteorite. Our leader Maxie has other ways to wake the land.",
        onWin = function(cid)
            if (getPlayerItemCount(cid, METEORITE) == 0) then
                doPlayerAddItem(cid, METEORITE, 1)
                doPlayerSendTextMessage(cid, MESSAGE_EVENT_ADVANCE, __L(cid, "You took the meteorite out of Team Magma's machine."))
            end
        end,
    },
    ["Aqua Grunt Coral"] = {
        storage = HT.CORAL, level = 30, team = { "Carvanha", "Mightyena", "Wailmer" },
        required = function(cid) return started(cid, H.WEATHER) end,
        idle = "Lovely weather. For now.",
        intro = "We're taking the weather research. Rain forever, seas forever! {Battle}!",
        after = "Admin Shelly has the research notes. Good luck getting them from her.",
    },
    ["Aqua Admin Shelly"] = {
        storage = HT.SHELLY, level = 33, team = { "Carvanha", "Mightyena", "Sharpedo" },
        required = function(cid) return started(cid, H.WEATHER) and beat(cid, HT.CORAL) end,
        requiredMessage = "Ahahaha! Get past my grunt first, kid.",
        idle = "Ahahaha! The sea always wins.",
        intro = "With these weather readings we'll find the Pokemon that brings the rain. Ahahaha! {Battle}!",
        after = "You're tough... Take your notes back. We already know where to look: Mt. Pyre.",
    },
    ["Magma Grunt Blaze"] = {
        storage = HT.BLAZE, level = 37, team = { "Mightyena", "Golbat", "Camerupt" },
        required = function(cid) return started(cid, H.ORBS) end,
        idle = "This mountain's for the dead. Go home.",
        intro = "The Blue Orb belongs to Team Magma! Out of my way! {Battle}!",
        after = "Aqua's up there too. Ugh, those sea-loving fools.",
    },
    ["Aqua Grunt Marina"] = {
        storage = HT.MARINA, level = 38, team = { "Mightyena", "Golbat", "Sharpedo" },
        required = function(cid) return started(cid, H.ORBS) end,
        idle = "Shh. This is a quiet place.",
        intro = "The Red Orb is ours, not Magma's! {Battle}!",
        after = "Whatever. By now our boss has the orb.",
    },
    ["Magma Admin Courtney"] = {
        storage = HT.COURTNEY, level = 41, team = { "Camerupt", "Mightyena", "Swalot", "Golbat" },
        required = function(cid) return started(cid, H.HIDEOUTS) end,
        idle = "... Analyzing. You are... irrelevant.",
        intro = "You came all the way down here. Our hideout. Found. That means... I erase you. {Battle}.",
        after = "Maxie... took the Red Orb to Sootopolis. To wake... Groudon.",
    },
    ["Aqua Admin Matt"] = {
        storage = HT.MATT, level = 42, team = { "Mightyena", "Golbat", "Sharpedo", "Swalot" },
        required = function(cid) return started(cid, H.HIDEOUTS) end,
        idle = "Hoo, hah! Nothing like the sound of the sea in a cave!",
        intro = "You found our hideout? Hoo, hah! Too late, we took Captain Stern's submarine! {Battle}!",
        after = "Hoo... Archie dove under Sootopolis with the Blue Orb. Kyogre's going to wake!",
    },
    ["Magma Leader Maxie"] = {
        storage = HT.MAXIE, level = 54, team = { "Mightyena", "Crobat", "Camerupt", "Weezing" },
        required = function(cid) return started(cid, H.CAVE) end,
        idle = "The land must grow. Humanity needs it.",
        intro = "Groudon will dry the seas and give us land! A child can't understand. {Battle}!",
        after = "What have I done... Groudon won't obey anyone. Stop Archie before it's too late!",
    },
    ["Aqua Leader Archie"] = {
        storage = HT.ARCHIE, level = 55, team = { "Mightyena", "Crobat", "Sharpedo", "Muk" },
        required = function(cid) return started(cid, H.CAVE) end,
        idle = "All life came from the sea.",
        intro = "Kyogre will flood the world and every Pokemon will have a home! Get out of my way! {Battle}!",
        after = "The rain won't stop... This isn't what I wanted. Go to the depths and calm them!",
    },
})

StoryTiles[44110] = {
    quest = H.ORBS, storage = H.ORBS_SEEN,
    needs = function(cid) return beat(cid, HT.BLAZE) and beat(cid, HT.MARINA) end,
    notYet = "Team Magma and Team Aqua are still on the mountain. Get past them first.",
    text = "The altar is empty: both orbs are gone. An old couple tells you the teams took them, one each.",
}
StoryTiles[44111] = {
    quest = H.CAVE, storage = H.CAVE_CALM,
    needs = function(cid) return beat(cid, HT.MAXIE) and beat(cid, HT.ARCHIE) end,
    notYet = "The ground shakes and the water churns. Maxie and Archie are still down here.",
    text = "Deep in the cave, the rumbling fades. Groudon and Kyogre sink back to sleep, and the sky over Sootopolis clears.",
}

addQuests({
    ["May Maple"] = {
        -- Hoenn Main #01: The Devon Goods (Rustboro)
        {
            storage = H.DEVON_GOODS,
            talk_questStarting = "Hi! I'm May, from Petalburg. A Team Aqua guy just stole a parcel from the Devon Corporation and ran into Rusturf Tunnel! It's for Captain Stern in Slateport. Can you get it back?",
            talk_questStarted = "Rusturf Tunnel is east of Rustboro. Beat that grunt, then take the Devon Goods to Captain Stern by Slateport's harbour.",
            talk_questFinishing = "Did Captain Stern get his parcel?",
            talk_questFinished = "That's great! My brother Max is in Fallarbor; he said Team Magma is snooping around Meteor Falls. Will you check on him?",
            talk_questFinishFail = "Not yet? The grunt is in Rusturf Tunnel, and the captain is by Slateport's harbour.",
            talk_questDone = "I'm going to be a great Coordinator one day, you'll see!",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return finished(cid, H.STERN) end,
            requiredLevel = 12,
            rewardExp = 6000,
            rewardItems = { money(12), item(GREAT_POTION, 5) },
            onStart = function(cid) doCreatureSetStorage(cid, H.STERN, QUEST_STATUS.STARTED) end,
            steps = {
                { battle = HT.FINN, pos = P.grunt_rusturf, label = "Battle the Aqua grunt in Rusturf Tunnel" },
                { storage = H.STERN, pos = P.stern, label = "Bring the Devon Goods to Captain Stern" },
            },
            startPosition = P.may_rustboro,
            finishPosition = P.may_rustboro,
        },
        -- Hoenn Main #04: Mt. Pyre's orbs
        {
            storage = H.ORBS,
            talk_questStarting = "Both teams went up Mt. Pyre! An old couple there guards two orbs, a red one and a blue one. Let's protect them!",
            talk_questStarted = "Climb the mountain past both teams and check the orbs at the summit's altar.",
            talk_questFinishing = "Are the orbs safe?",
            talk_questFinished = "Gone? Both of them?! The orbs can control Groudon and Kyogre... Ash is in Lilycove. We need his help. Go!",
            talk_questFinishFail = "The altar is at the very top of Mt. Pyre.",
            talk_questDone = "I hope the old couple is okay.",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return finished(cid, H.ORBS_SEEN) end,
            requiredLevel = 36,
            canStart = function(cid) return finished(cid, H.WEATHER) end,
            rewardExp = 52000,
            rewardItems = { money(30), item(ENERGY_POTION, 15) },
            steps = {
                { battle = HT.BLAZE, pos = P.grunt_pyre_magma, label = "Battle the Magma grunt" },
                { battle = HT.MARINA, pos = P.grunt_pyre_aqua, label = "Battle the Aqua grunt" },
                { storage = H.ORBS_SEEN, pos = P.tile_pyre_orbs, label = "Check the orbs at the summit" },
            },
            startPosition = P.may_pyre,
            finishPosition = P.may_pyre,
        },
    },

    ["Captain Stern"] = {
        {
            -- started by May (Hoenn Main #01)
            storage = H.STERN,
            talk_questStarting = "",
            talk_questStarted = "",
            talk_questFinishing = "Ahoy! Is that a Devon parcel you're carrying?",
            talk_questFinished = "The parts for my submarine! Now I can explore the seafloor. Thank you, young trainer!",
            talk_questFinishFail = "Hmm, no parcel? Team Aqua grabbed it in Rusturf Tunnel, you say? Bring it to me when you have it.",
            talk_questDone = "My submarine will go deeper than anyone has gone before!",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return getPlayerItemCount(cid, DEVON_GOODS) > 0 end,
            rewardExp = 0,
            rewardItems = {},
            onEnd = function(cid) doPlayerRemoveItem(cid, DEVON_GOODS, getPlayerItemCount(cid, DEVON_GOODS)) end,
            blockStart = true,
            startPosition = P.stern,
            finishPosition = P.stern,
        },
    },

    ["Max Maple"] = {
        -- Hoenn Main #02: The meteorite (Fallarbor)
        {
            storage = H.METEORITE,
            talk_questStarting = "I'm Max! I know everything about Pokemon. Team Magma took a meteorite from Meteor Falls, and Professor Cozmo says they want to use it to make Mt. Chimney erupt! You have to stop them!",
            talk_questStarted = "First Meteor Falls, west of here, then the top of Mt. Chimney. Bring the meteorite back!",
            talk_questFinishing = "Did you get the meteorite?",
            talk_questFinished = "You did it! Professor Cozmo will be so happy. My dad is a Gym Leader, you know, and Brock says Team Aqua is on Route 119 now. He could use you!",
            talk_questFinishFail = "Team Magma still has it! Admin Tabitha went up Mt. Chimney.",
            talk_questDone = "When I'm old enough, I'll get a Ralts!",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return beat(cid, HT.TABITHA) end,
            requiredLevel = 23,
            canStart = function(cid) return finished(cid, H.DEVON_GOODS) end,
            rewardExp = 24000,
            rewardItems = { money(20), item(GREAT_POTION, 10) },
            onEnd = function(cid) doPlayerRemoveItem(cid, METEORITE, getPlayerItemCount(cid, METEORITE)) end,
            steps = {
                { battle = HT.DIRK, pos = P.grunt_meteor, label = "Battle the Magma grunt in Meteor Falls" },
                { battle = HT.TABITHA, pos = P.tabitha, label = "Battle Admin Tabitha on Mt. Chimney" },
            },
            startPosition = P.max_fallarbor,
            finishPosition = P.max_fallarbor,
        },
    },

    ["Brock Harrison"] = {
        -- Hoenn Main #03: The weather research (Route 119)
        {
            storage = H.WEATHER,
            talk_questStarting = "Hey, it's Brock! Team Aqua stole the weather research from the scientists studying Castform here on Route 119. Why would they want weather data? Help me find out.",
            talk_questStarted = "They're on this route, further west. Beat the grunt and their admin, Shelly.",
            talk_questFinishing = "Did you get the research back?",
            talk_questFinished = "So they're looking for the Pokemon that brings the rain... and Team Magma wants the one that brings the sun. May went to Mt. Pyre to see what's going on. Go!",
            talk_questFinishFail = "Shelly is still around. Further west on this route!",
            talk_questDone = "Castform changes with the weather. Isn't that amazing?",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return beat(cid, HT.SHELLY) end,
            requiredLevel = 28,
            canStart = function(cid) return finished(cid, H.METEORITE) end,
            rewardExp = 36000,
            rewardItems = { money(25), item(GREAT_POTION, 10) },
            steps = {
                { battle = HT.CORAL, pos = P.grunt_119, label = "Battle the Aqua grunt on Route 119" },
                { battle = HT.SHELLY, pos = P.shelly, label = "Battle Admin Shelly" },
            },
            startPosition = P.brock_119,
            finishPosition = P.brock_119,
        },
    },

    ["Ash Ketchum"] = {
        -- Hoenn Main #05: The hideouts (Lilycove)
        {
            storage = H.HIDEOUTS,
            talk_questStarting = "May told me everything. Magma has a hideout in the cliff east of Jagged Pass, by Mt. Chimney, and Aqua's is a cave in the sea cliff on Lilycove's east shore. They stole Captain Stern's submarine! We have to find out where they're going. You take both, okay?",
            talk_questStarted = "Admin Courtney is at the bottom of Magma's hideout, east of Jagged Pass. Admin Matt is at the bottom of Aqua's, in the sea cliff east of here: you'll have to Surf. Make them talk!",
            talk_questFinishing = "Where are they headed?",
            talk_questFinished = "Sootopolis! The legends say Groudon and Kyogre sleep under it. Pikachu and I are going right now. Meet us there!",
            talk_questFinishFail = "We still don't know where they went. Courtney is deep in Magma's hideout east of Jagged Pass, Matt deep in Aqua's, in Lilycove's east sea cliff.",
            talk_questDone = "",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return beat(cid, HT.COURTNEY) and beat(cid, HT.MATT) end,
            requiredLevel = 40,
            canStart = function(cid) return finished(cid, H.ORBS) end,
            rewardExp = 70000,
            rewardItems = { money(40), item(GREAT_POTION, 15), item(ENERGY_POTION, 15) },
            steps = {
                { battle = HT.COURTNEY, pos = P.courtney, label = "Battle Admin Courtney in the Magma Hideout" },
                { battle = HT.MATT, pos = P.matt, label = "Battle Admin Matt in the Aqua Hideout" },
            },
            startPosition = P.ash_lilycove,
            finishPosition = P.ash_lilycove,
        },
        -- Hoenn Main #06: Under Sootopolis
        {
            storage = H.CAVE,
            talk_questStarting = "Look at the sky! Burning sun on one side, pouring rain on the other. Groudon and Kyogre are waking up in the cave under Sootopolis. Are you ready?",
            talk_questStarted = "Maxie and Archie are both in the cave. Beat them, then go to the deepest part and calm the legends!",
            talk_questFinishing = "Is it over?",
            talk_questFinished = "The sky is clear again! You saved all of Hoenn. May, Max and Brock say thanks... and so do I. You're one of the best trainers I've ever met!",
            talk_questFinishFail = "The ground is still shaking! Get to the deepest part of the cave.",
            talk_questDone = "Someday I want to battle Groudon or Kyogre. In a fair fight!",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return finished(cid, H.CAVE_CALM) end,
            requiredLevel = 50,
            canStart = function(cid) return finished(cid, H.HIDEOUTS) end,
            rewardExp = 120000,
            rewardItems = { money(60), item(GREAT_POTION, 20), item(ENERGY_POTION, 20) },
            steps = {
                { battle = HT.MAXIE, pos = P.maxie, label = "Battle Maxie" },
                { battle = HT.ARCHIE, pos = P.archie, label = "Battle Archie" },
                { storage = H.CAVE_CALM, pos = P.tile_cave_depths, label = "Reach the cave's depths" },
            },
            startPosition = P.ash_sootopolis,
            finishPosition = P.ash_sootopolis,
        },
    },
})

-- Sinnoh ---------------------------------------------------------------------------------------
-- Team Galactic, with Dawn, Brock, Looker, Ash and Cynthia. (The map has no Galactic Building or
-- HQ: their commanders are met in Eterna Forest and on Veilstone's outskirts.)
local S = { WINDWORKS = 44040, CLEFAIRY = 44041, LAKES = 44042, VERITY = 44043, ACUITY = 44044, HQ = 44045,
    PILLAR = 44046, TORN = 44047, GIRATINA = 44048 }
local ST = { PAX = 44561, MARS = 44563, RHEA = 44565, JUPITER = 44567, SATURN = 44569, ORION = 44571,
    CHARON = 44573, VEGA = 44575, CYRUS = 44577 }
STORY_STORAGES.sinnoh, STORY_STORAGES.sinnohTrainers = S, ST

addTrainers({
    ["Galactic Grunt Pax"] = {
        storage = ST.PAX, level = 13, team = { "Glameow", "Zubat" },
        required = function(cid) return started(cid, S.WINDWORKS) end,
        idle = "The Valley Windworks is closed. Team Galactic's orders.",
        intro = "We need the energy of this place for Team Galactic! Go away... or {battle}!",
        after = "Commander Mars is further in. She'll blow you away.",
    },
    ["Commander Mars"] = {
        storage = ST.MARS, level = 16, team = { "Zubat", "Purugly" },
        required = function(cid) return started(cid, S.WINDWORKS) and beat(cid, ST.PAX) end,
        requiredMessage = "A kid? My grunt should have sent you home.",
        idle = "Team Galactic will make a new world. Isn't that wonderful?",
        intro = "We're collecting energy, and the Drifloon here have so much of it. You want the plant back? {Battle} me!",
        after = "Fine, take the windworks back. We have all the data we need anyway.",
    },
    ["Galactic Grunt Rhea"] = {
        storage = ST.RHEA, level = 21, team = { "Glameow", "Stunky", "Zubat" },
        required = function(cid) return started(cid, S.CLEFAIRY) end,
        idle = "Lost in the forest? Not my problem.",
        intro = "The Clefairy are coming with us! Want them? {Battle}!",
        after = "Commander Jupiter has the rest of them. Good luck.",
    },
    ["Commander Jupiter"] = {
        storage = ST.JUPITER, level = 24, team = { "Zubat", "Skuntank", "Golbat" },
        required = function(cid) return started(cid, S.CLEFAIRY) and beat(cid, ST.RHEA) end,
        requiredMessage = "Hmph. Deal with my grunt first.",
        idle = "Our boss will make a world without spirit.",
        intro = "These Clefairy came from the moon... we wanted to know why. You'll pay for interfering. {Battle}!",
        after = "Take your Clefairy. We have bigger things to find: the three lakes.",
    },
    ["Commander Saturn"] = {
        storage = ST.SATURN, level = 40, team = { "Kadabra", "Bronzor", "Toxicroak" },
        required = function(cid) return started(cid, S.LAKES) end,
        idle = "Lake Valor. Calm, isn't it? For now.",
        intro = "We set off a bomb at the lake and caught Azelf. The other lakes are next. {Battle}!",
        after = "You're too late. Our boss Cyrus has what he needs.",
    },
    ["Galactic Grunt Orion"] = {
        storage = ST.ORION, level = 44, team = { "Golbat", "Skuntank", "Purugly" },
        required = function(cid) return started(cid, S.HQ) end,
        idle = "Keep walking. Nothing to see.",
        intro = "Looker? That pest! Nobody gets near Charon! {Battle}!",
        after = "Charon's just past here. He holds the key to the lake Pokemon's cages.",
    },
    ["Galactic Scientist Charon"] = {
        storage = ST.CHARON, level = 47, team = { "Bronzong", "Rotom", "Toxicroak", "Golbat" },
        required = function(cid) return started(cid, S.HQ) and beat(cid, ST.ORION) end,
        requiredMessage = "Hm? My guard is still standing, so you aren't my concern yet.",
        idle = "Science doesn't care about feelings. Heh heh.",
        intro = "Uxie, Mesprit and Azelf's power, in my machine! Wonderful! Oh, you want to stop me? {Battle} then.",
        after = "Bah. Take the key, free your little lake Pokemon. Cyrus has already gone to Spear Pillar.",
    },
    ["Galactic Grunt Vega"] = {
        storage = ST.VEGA, level = 52, team = { "Golbat", "Skuntank", "Houndoom", "Purugly" },
        required = function(cid) return started(cid, S.PILLAR) end,
        idle = "The mountain is closed.",
        intro = "Boss Cyrus is making a new world up there. Nobody passes! {Battle}!",
        after = "It's too late... the red chain is already working.",
    },
    ["Galactic Boss Cyrus"] = {
        storage = ST.CYRUS, level = 58, team = { "Honchkrow", "Crobat", "Gyarados", "Houndoom", "Weavile" },
        required = function(cid) return started(cid, S.PILLAR) and beat(cid, ST.VEGA) end,
        requiredMessage = "My subordinate guards the way. You are not yet worth my attention.",
        idle = "Spirit is the source of all strife. I will make a world without it.",
        intro = "With the red chain, Dialga and Palkia will obey me and I will remake the universe. You cannot stop it. {Battle}.",
        after = "So this world keeps its spirit... For now. There is another world. I will find it.",
    },
})

StoryTiles[44120] = {
    quest = S.LAKES, storage = S.VERITY,
    text = "The lake shore is torn up by an explosion. Mesprit is gone: Team Galactic got here first.",
}
StoryTiles[44121] = {
    quest = S.LAKES, storage = S.ACUITY,
    text = "Footprints in the snow lead away from the lake. Uxie was taken too.",
}
StoryTiles[44122] = {
    quest = S.TORN, storage = S.GIRATINA,
    text = "The air twists. For a moment a huge shadow coils through the rock, and you hear Giratina's cry from the Distortion World.",
}

addQuests({
    ["Dawn Berlitz"] = {
        -- Sinnoh Main #01: The Valley Windworks (Floaroma)
        {
            storage = S.WINDWORKS,
            talk_questStarting = "Hi! I'm Dawn, from Twinleaf. Team Galactic took over the Valley Windworks east of here, and a little girl's dad is trapped inside! No need to worry... I mean, can you help?",
            talk_questStarted = "The windworks is just east of Floaroma. Beat the grunt and whoever is in charge!",
            talk_questFinishing = "Is her dad okay?",
            talk_questFinished = "He's free! And the Drifloon too. Brock went to Eterna; he wrote that Team Galactic is up to something in the forest there.",
            talk_questFinishFail = "Team Galactic is still at the windworks, east of town.",
            talk_questDone = "My Piplup and I are going to be Top Coordinators!",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return beat(cid, ST.MARS) end,
            requiredLevel = 12,
            rewardExp = 6000,
            rewardItems = { money(12), item(GREAT_POTION, 5) },
            steps = {
                { battle = ST.PAX, pos = P.grunt_windworks, label = "Battle the grunt at the Valley Windworks" },
                { battle = ST.MARS, pos = P.mars, label = "Battle Commander Mars" },
            },
            startPosition = P.dawn_floaroma,
            finishPosition = P.dawn_floaroma,
        },
        -- Sinnoh Main #03: The three lakes (Sandgem)
        {
            storage = S.LAKES,
            talk_questStarting = "Professor Rowan says Team Galactic is after the Pokemon of the three lakes: Uxie, Mesprit and Azelf! We have to warn them. Will you go?",
            talk_questStarted = "Lake Verity is west of Twinleaf, Lake Acuity by Snowpoint, and Lake Valor north of Valor Lakefront. Hurry!",
            talk_questFinishing = "What did you find?",
            talk_questFinished = "All three, taken... Looker the detective is in Veilstone; he says they're held near Team Galactic's base. Go help him!",
            talk_questFinishFail = "Not all the lakes yet! Verity by Twinleaf, Acuity by Snowpoint, Valor by the Lakefront.",
            talk_questDone = "No need to worry! We'll get them back.",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return finished(cid, S.VERITY) and finished(cid, S.ACUITY) and beat(cid, ST.SATURN) end,
            requiredLevel = 36,
            canStart = function(cid) return finished(cid, S.CLEFAIRY) end,
            rewardExp = 52000,
            rewardItems = { money(30), item(ENERGY_POTION, 15) },
            steps = {
                { storage = S.VERITY, pos = P.tile_verity, label = "Check Lake Verity" },
                { battle = ST.SATURN, pos = P.saturn, label = "Battle Commander Saturn at Lake Valor" },
                { storage = S.ACUITY, pos = P.tile_acuity, label = "Check Lake Acuity" },
            },
            startPosition = P.dawn_sandgem,
            finishPosition = P.dawn_sandgem,
        },
    },

    ["Brock Harrison"] = {
        -- Sinnoh Main #02: The Clefairy (Eterna)
        {
            storage = S.CLEFAIRY,
            talk_questStarting = "Brock here! Team Galactic caught a group of Clefairy in Eterna Forest. Clefairy are so cute... I mean, so rare! Let's save them.",
            talk_questStarted = "They're in Eterna Forest, west of town. Beat the grunt and Commander Jupiter.",
            talk_questFinishing = "Are the Clefairy safe?",
            talk_questFinished = "They're free! And Team Galactic wants the lakes next? Dawn is in Sandgem with Professor Rowan. Tell her!",
            talk_questFinishFail = "The Clefairy are still caught. Eterna Forest, west of town!",
            talk_questDone = "Taking care of Pokemon is my dream, you know.",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return beat(cid, ST.JUPITER) end,
            requiredLevel = 18,
            canStart = function(cid) return finished(cid, S.WINDWORKS) end,
            rewardExp = 18000,
            rewardItems = { money(18), item(GREAT_POTION, 10) },
            steps = {
                { battle = ST.RHEA, pos = P.grunt_forest, label = "Battle the grunt in Eterna Forest" },
                { battle = ST.JUPITER, pos = P.jupiter, label = "Battle Commander Jupiter" },
            },
            startPosition = P.brock_eterna,
            finishPosition = P.brock_eterna,
        },
    },

    ["Looker"] = {
        -- Sinnoh Main #04: Team Galactic's prisoners (Veilstone)
        {
            storage = S.HQ,
            talk_questStarting = "Psst. I am Looker, of the International Police. Team Galactic holds the lake Pokemon in their headquarters under Veilstone. Their scientist, Charon, has the key. Will you assist me in this mission?",
            talk_questStarted = "The way in is a warp inside the house on the north side of the city. Charon is on the bottom floor, guarded by a grunt. Defeat them both. I will be... looking.",
            talk_questFinishing = "Well? The key?",
            talk_questFinished = "Excellent! The lake Pokemon are free. But Cyrus has gone to Spear Pillar, at the top of Mt. Coronet. Your friend Ash waits in Celestic Town. Go!",
            talk_questFinishFail = "Charon is at the bottom of the headquarters. The warp is in the house on the city's north side. Be careful.",
            talk_questDone = "Looker is not my real name, you know. It is a code name.",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return beat(cid, ST.CHARON) end,
            requiredLevel = 44,
            canStart = function(cid) return finished(cid, S.LAKES) end,
            rewardExp = 75000,
            rewardItems = { money(40), item(GREAT_POTION, 15), item(ENERGY_POTION, 15) },
            steps = {
                { battle = ST.ORION, pos = P.grunt_veilstone, label = "Battle the grunt in the Galactic HQ" },
                { battle = ST.CHARON, pos = P.charon, label = "Battle Charon in the Galactic HQ" },
            },
            startPosition = P.looker,
            finishPosition = P.looker,
        },
    },

    ["Ash Ketchum"] = {
        -- Sinnoh Main #05: Spear Pillar (Celestic)
        {
            storage = S.PILLAR,
            talk_questStarting = "The elder showed me the shrine. The legends say Dialga rules time and Palkia rules space, and Cyrus wants both! He's at Spear Pillar, west of here on Mt. Coronet. Let's go!",
            talk_questStarted = "Spear Pillar is west of Celestic. A grunt guards the way. Stop Cyrus!",
            talk_questFinishing = "Did you stop him?",
            talk_questFinished = "You beat Cyrus! Time and space are safe. But he said something about another world... Cynthia is waiting at Turnback Cave, south of here. She knows more.",
            talk_questFinishFail = "Cyrus is still at Spear Pillar. Hurry!",
            talk_questDone = "",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return beat(cid, ST.CYRUS) end,
            requiredLevel = 50,
            canStart = function(cid) return finished(cid, S.HQ) end,
            rewardExp = 110000,
            rewardItems = { money(60), item(GREAT_POTION, 20), item(ENERGY_POTION, 20) },
            steps = {
                { battle = ST.VEGA, pos = P.grunt_coronet, label = "Battle the grunt on the way" },
                { battle = ST.CYRUS, pos = P.cyrus, label = "Battle Cyrus at Spear Pillar" },
            },
            startPosition = P.ash_celestic,
            finishPosition = P.ash_celestic,
        },
    },

    ["Cynthia"] = {
        -- Sinnoh Main #06: The torn world (Turnback Cave)
        {
            storage = S.TORN,
            talk_questStarting = "I'm Cynthia. Cyrus fled into a world behind ours, the Distortion World, where Giratina lives. Its door is said to lie at the bottom of Turnback Cave. Strong trainers only... are you one?",
            talk_questStarted = "Go down through every floor of Turnback Cave to the very bottom. Tell me what you find.",
            talk_questFinishing = "You came back. What was down there?",
            talk_questFinished = "Giratina... so the stories are true. Cyrus may never come back from that world. You've seen more of Sinnoh's legends than anyone. I'm proud to have met you.",
            talk_questFinishFail = "Not yet? The way goes through the cave's deepest floor.",
            talk_questDone = "When you're ready, come challenge me at the Pokemon League.",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return finished(cid, S.GIRATINA) end,
            requiredLevel = 70,
            canStart = function(cid) return finished(cid, S.PILLAR) end,
            rewardExp = 250000,
            rewardItems = { money(100), item(GREAT_POTION, 30), item(ENERGY_POTION, 30) },
            steps = {
                { storage = S.GIRATINA, pos = P.tile_turnback, label = "Reach the bottom of Turnback Cave" },
            },
            startPosition = P.cynthia,
            finishPosition = P.cynthia,
        },
    },
})

-- Unova -----------------------------------------------------------------------------------------
-- Team Plasma's return (Black 2 and White 2), with Iris, Cilan and Ash. (The map has no Castelia
-- sewers or Plasma Frigate: the grunts are met in Castelia's streets and on the cliffs west of
-- Driftveil, where the frigate lies at anchor.)
local U = { SISTER = 44060, CASTELIA = 44061, RELIC = 44062, RELIC_DUG = 44063, FRIGATE = 44064,
    OPELUCID = 44065, CHASM = 44066, KYUREM = 44067 }
local UT = { TOBIN = 44581, LARK = 44583, DACE = 44585, SHADOW = 44587, SABLE = 44589, WREN = 44591,
    ZINZOLIN = 44593, QUILL = 44595, COLRESS = 44597, GHETSIS = 44599 }
STORY_STORAGES.unova, STORY_STORAGES.unovaTrainers = U, UT

addTrainers({
    ["Plasma Grunt Tobin"] = {
        storage = UT.TOBIN, level = 10, team = { "Patrat", "Purrloin" },
        required = function(cid) return started(cid, U.SISTER) end,
        idle = "Team Plasma liberates Pokemon. Want to donate yours?",
        intro = "That Purrloin is liberated now! You want it back? {Battle}!",
        after = "Ugh. My partner ran off to Virbank with it. You'll never catch him!",
    },
    ["Plasma Grunt Lark"] = {
        storage = UT.LARK, level = 14, team = { "Purrloin", "Trubbish", "Patrat" },
        required = function(cid) return started(cid, U.SISTER) and beat(cid, UT.TOBIN) end,
        requiredMessage = "Huh? Nobody's following me. Go away.",
        idle = "Virbank's noisy. I like it.",
        intro = "You chased me all the way from Floccesy?! Fine. {Battle}!",
        after = "Take the stupid Purrloin! Team Plasma doesn't need it anyway.",
    },
    ["Plasma Grunt Dace"] = {
        storage = UT.DACE, level = 25, team = { "Watchog", "Trubbish", "Scraggy" },
        required = function(cid) return started(cid, U.CASTELIA) end,
        idle = "Just enjoying the city. Nothing suspicious.",
        intro = "You found our meeting point! Team Plasma won't be stopped! {Battle}!",
        after = "The Shadow Triad watches the piers. You won't like them.",
    },
    ["Plasma Shadow"] = {
        storage = UT.SHADOW, level = 28, team = { "Pawniard", "Liepard", "Scraggy" },
        required = function(cid) return started(cid, U.CASTELIA) and beat(cid, UT.DACE) end,
        requiredMessage = "...",
        idle = "...",
        intro = "Lord Ghetsis does not tolerate meddlers. {Battle}.",
        after = "...We withdraw. For now.",
    },
    ["Plasma Grunt Sable"] = {
        storage = UT.SABLE, level = 31, team = { "Sandile", "Krokorok", "Liepard" },
        required = function(cid) return started(cid, U.RELIC) end,
        idle = "Hot out here, huh? Move along.",
        intro = "We're digging for something old and powerful in the castle. Nobody interrupts! {Battle}!",
        after = "Go on, look inside. We already found what we needed.",
    },
    ["Plasma Grunt Wren"] = {
        storage = UT.WREN, level = 40, team = { "Golbat", "Liepard", "Krokorok", "Garbodor" },
        required = function(cid) return started(cid, U.FRIGATE) end,
        idle = "Pretty view of the sea, isn't it?",
        intro = "The frigate leaves soon, and you're not getting near it! {Battle}!",
        after = "Sage Zinzolin is right there. He'll freeze you solid.",
    },
    ["Plasma Sage Zinzolin"] = {
        storage = UT.ZINZOLIN, level = 43, team = { "Cryogonal", "Weavile", "Sneasel", "Froslass" },
        required = function(cid) return started(cid, U.FRIGATE) and beat(cid, UT.WREN) end,
        requiredMessage = "Brr... my grunt deals with children. Not me.",
        idle = "Ahh, the cold. Wonderful, isn't it?",
        intro = "With the frigate's cannon and Kyurem's power we'll freeze all of Unova! {Battle}!",
        after = "Too late! The frigate sails for Opelucid. Let them have their Dragon Skull... we'll take it!",
    },
    ["Plasma Grunt Quill"] = {
        storage = UT.QUILL, level = 50, team = { "Golbat", "Liepard", "Garbodor", "Krookodile" },
        required = function(cid) return started(cid, U.OPELUCID) end,
        idle = "Cold today, huh? Heh heh.",
        intro = "Opelucid is frozen and the Dragon Skull is ours! {Battle}!",
        after = "Colress has the skull. Good luck with him.",
    },
    ["Plasma Scientist Colress"] = {
        storage = UT.COLRESS, level = 53, team = { "Magneton", "Klinklang", "Metang", "Beheeyem", "Magnezone" },
        required = function(cid) return started(cid, U.OPELUCID) and beat(cid, UT.QUILL) end,
        requiredMessage = "I'm in the middle of an experiment. Beat my grunt first, if you want to be data.",
        idle = "What brings out a Pokemon's full power? That's all I want to know.",
        intro = "I'm only here to study strength. Let's see how strong you are! {Battle}!",
        after = "Fascinating! Take the Dragon Skull. Ghetsis is waiting at the Giant Chasm, by the way. Kyurem is there.",
    },
    ["Plasma Lord Ghetsis"] = {
        storage = UT.GHETSIS, level = 62, team = { "Cofagrigus", "Bouffalant", "Seismitoad", "Bisharp", "Eelektross", "Hydreigon" },
        required = function(cid) return started(cid, U.CHASM) end,
        idle = "Unova will bow to me.",
        intro = "Kyurem's ice will make Unova mine! A mere child stands in my way? {Battle}!",
        after = "Impossible! How could I lose to a child... Kyurem... will not obey...",
    },
})

StoryTiles[44130] = {
    quest = U.RELIC, storage = U.RELIC_DUG,
    needs = function(cid) return beat(cid, UT.SABLE) end,
    notYet = "A Team Plasma grunt is guarding the way in.",
    text = "Fresh digging marks in the sand... Team Plasma took a cold, glowing stone from here: a piece of the ice that holds Kyurem.",
}
StoryTiles[44131] = {
    quest = U.CHASM, storage = U.KYUREM,
    needs = function(cid) return beat(cid, UT.GHETSIS) end,
    notYet = "A freezing wind blows you back. Ghetsis is still at the chasm's way in.",
    text = "Deep in the chasm, a huge frozen dragon stirs, then sinks back into the ice. Kyurem sleeps, and the cold over Opelucid lifts.",
}

addQuests({
    ["Iris"] = {
        -- Unova Main #01: The stolen Purrloin (Aspertia)
        {
            storage = U.SISTER,
            talk_questStarting = "Hey, you! I'm Iris. Team Plasma stole a little girl's Purrloin and ran toward Floccesy! You're such a kid if you don't help... I mean, will you help?",
            talk_questStarted = "One grunt went to Floccesy, the other on to Virbank. Catch them!",
            talk_questFinishing = "Did you get the Purrloin back?",
            talk_questFinished = "Yay! She's so happy. Cilan is in Castelia; he said Team Plasma is gathering there. Go see him!",
            talk_questFinishFail = "They're still running! Floccesy first, then Virbank.",
            talk_questDone = "Dragon types are the best. Axew and I are going to be Dragon Masters!",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return beat(cid, UT.LARK) end,
            requiredLevel = 10,
            rewardExp = 5000,
            rewardItems = { money(10), item(GREAT_POTION, 5) },
            steps = {
                { battle = UT.TOBIN, pos = P.grunt_floccesy, label = "Battle the grunt in Floccesy" },
                { battle = UT.LARK, pos = P.grunt_virbank, label = "Battle the grunt in Virbank" },
            },
            startPosition = P.iris_aspertia,
            finishPosition = P.iris_aspertia,
        },
        -- Unova Main #05: Opelucid frozen
        {
            storage = U.OPELUCID,
            talk_questStarting = "My grandpa Drayden's city... frozen! The frigate's cannon did this, and Team Plasma took the Dragon Skull from the gym. We have to get it back!",
            talk_questStarted = "A grunt and their scientist, Colress, are still in town. Beat them!",
            talk_questFinishing = "Did you get the Dragon Skull?",
            talk_questFinished = "You got it! The town is thawing already. Ash is in Humilau; the frigate went to the Giant Chasm. Kyurem is there. Go!",
            talk_questFinishFail = "Colress still has the skull. He's somewhere in town!",
            talk_questDone = "Opelucid is warm again. Thank you!",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return beat(cid, UT.COLRESS) end,
            requiredLevel = 48,
            canStart = function(cid) return finished(cid, U.FRIGATE) end,
            rewardExp = 95000,
            rewardItems = { money(50), item(GREAT_POTION, 20), item(ENERGY_POTION, 20) },
            steps = {
                { battle = UT.QUILL, pos = P.grunt_opelucid, label = "Battle the grunt in Opelucid" },
                { battle = UT.COLRESS, pos = P.colress, label = "Battle Colress" },
            },
            startPosition = P.iris_opelucid,
            finishPosition = P.iris_opelucid,
        },
    },

    ["Connoisseur Cilan"] = {
        -- Unova Main #02: Castelia
        {
            storage = U.CASTELIA,
            talk_questStarting = "Ah, a trainer with fine flavor! I'm Cilan, a Pokemon Connoisseur. Team Plasma is gathering in Castelia, and something about it tastes wrong. Shall we investigate?",
            talk_questStarted = "A grunt is meeting someone in the streets west of here, and something lurks by the piers. Beat them!",
            talk_questFinishing = "What did you uncover?",
            talk_questFinished = "The Shadow Triad! Ghetsis's own agents. A dark recipe indeed. Ash went to Driftveil; Plasma is digging in the desert, he says.",
            talk_questFinishFail = "Team Plasma is still in the city. West streets, then the piers!",
            talk_questDone = "It's evaluation time! You get full marks.",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return beat(cid, UT.SHADOW) end,
            requiredLevel = 22,
            canStart = function(cid) return finished(cid, U.SISTER) end,
            rewardExp = 22000,
            rewardItems = { money(20), item(GREAT_POTION, 10) },
            steps = {
                { battle = UT.DACE, pos = P.grunt_castelia, label = "Battle the grunt in Castelia" },
                { battle = UT.SHADOW, pos = P.shadow, label = "Battle the Shadow Triad's agent by the piers" },
            },
            startPosition = P.cilan_castelia,
            finishPosition = P.cilan_castelia,
        },
        -- Unova Main #04: The Plasma Frigate (north of Driftveil)
        {
            storage = U.FRIGATE,
            talk_questStarting = "The Plasma Frigate is anchored off the cliffs west of Driftveil! If it sails, who knows what it will do with that ice. Let's stop it.",
            talk_questStarted = "A grunt guards the cliffs, and Sage Zinzolin is with him. Beat them both!",
            talk_questFinishing = "Did the frigate stay?",
            talk_questFinished = "It sailed?! Toward Opelucid... Iris's hometown! Hurry there, she'll need you.",
            talk_questFinishFail = "Zinzolin is still on the cliffs west of town.",
            talk_questDone = "",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return beat(cid, UT.ZINZOLIN) end,
            requiredLevel = 38,
            canStart = function(cid) return finished(cid, U.RELIC) end,
            rewardExp = 65000,
            rewardItems = { money(40), item(GREAT_POTION, 15), item(ENERGY_POTION, 15) },
            steps = {
                { battle = UT.WREN, pos = P.grunt_harbour, label = "Battle the grunt on the cliffs" },
                { battle = UT.ZINZOLIN, pos = P.zinzolin, label = "Battle Sage Zinzolin" },
            },
            startPosition = P.cilan_driftveil,
            finishPosition = P.cilan_driftveil,
        },
    },

    ["Ash Ketchum"] = {
        -- Unova Main #03: The Relic Castle (Driftveil)
        {
            storage = U.RELIC,
            talk_questStarting = "Hey! Team Plasma is digging in the Relic Castle, in the Desert Resort east of here. Pikachu doesn't like it. Want to see what they're after?",
            talk_questStarted = "A grunt guards the castle. Get past him and look deep inside!",
            talk_questFinishing = "What were they digging for?",
            talk_questFinished = "A piece of Kyurem's ice?! They want the legendary dragon... Cilan is north of town; he's spotted their ship. Go tell him!",
            talk_questFinishFail = "Look deep inside the Relic Castle!",
            talk_questDone = "",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return finished(cid, U.RELIC_DUG) end,
            requiredLevel = 28,
            canStart = function(cid) return finished(cid, U.CASTELIA) end,
            rewardExp = 32000,
            rewardItems = { money(25), item(GREAT_POTION, 10) },
            steps = {
                { battle = UT.SABLE, pos = P.grunt_relic, label = "Battle the grunt at the Relic Castle" },
                { storage = U.RELIC_DUG, pos = P.tile_relic, label = "Search the Relic Castle" },
            },
            startPosition = P.ash_driftveil,
            finishPosition = P.ash_driftveil,
        },
        -- Unova Main #06: Giant Chasm (Humilau)
        {
            storage = U.CHASM,
            talk_questStarting = "This is it! Ghetsis took the frigate to the Giant Chasm, west of Humilau, to wake Kyurem. Pikachu and I are with you. Let's end this!",
            talk_questStarted = "Ghetsis is at the chasm's way in. Beat him, then go deep inside, to Kyurem's lair!",
            talk_questFinishing = "Is Kyurem calm?",
            talk_questFinished = "You did it! Team Plasma is finished for good. Iris and Cilan say thanks... you're a true Pokemon Master in the making!",
            talk_questFinishFail = "Kyurem is still stirring! Reach the deepest part of the Giant Chasm.",
            talk_questDone = "Every region has been an adventure. I wonder where we'll go next!",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return finished(cid, U.KYUREM) end,
            requiredLevel = 60,
            canStart = function(cid) return finished(cid, U.OPELUCID) end,
            rewardExp = 180000,
            rewardItems = { money(80), item(GREAT_POTION, 25), item(ENERGY_POTION, 25) },
            steps = {
                { battle = UT.GHETSIS, pos = P.ghetsis, label = "Battle Ghetsis at the Giant Chasm" },
                { storage = U.KYUREM, pos = P.tile_kyurem, label = "Reach Kyurem's lair" },
            },
            startPosition = P.ash_humilau,
            finishPosition = P.ash_humilau,
        },
    },
})

-- Regional Pokedex ------------------------------------------------------------------------------
-- Each region's professor has an aide who asks for that region's own Pokemon in the Pokedex (their
-- national numbers): five steps each, storages 44080-44099.
local DEX_RANGES = { johto = { 152, 251 }, hoenn = { 252, 386 }, sinnoh = { 387, 493 }, unova = { 494, 649 } }

function getPlayerRegionDexed(cid, region)
    local range = DEX_RANGES[region]
    local count = 0
    for number = range[1], range[2] do
        local name = getPokemonNameByNumber(number)
        if (name and hasPlayerDexedPokemon(cid, name)) then
            count = count + 1
        end
    end
    return count
end

local ULTRA_BALL = 12165 -- empty, as the Marts sell them
local function dexChain(region, aide, professor, first, steps, place)
    local quests = {}
    for i, need in ipairs(steps) do
        local storage = first + i - 1
        quests[i] = {
            storage = storage,
            talk_questStarting = i == 1 and string.format("Hello! I help %s study the Pokemon of this region. Will you register them in your Pokedex for us?", professor)
                    or "Your Pokedex data is wonderful. Can you register even more of this region's Pokemon?",
            talk_questStarted = string.format("Register %d different Pokemon from this region in your Pokedex, then come back.", need),
            talk_questFinishing = "Let's see your Pokedex...",
            talk_questFinished = i == #steps and string.format("Amazing! You've seen almost every Pokemon in this region. %s will be thrilled. Please take this!", professor)
                    or "Thank you! This helps our research a lot. Here's your reward.",
            talk_questFinishFail = string.format("Not yet... I need %d of this region's Pokemon in your Pokedex.", need),
            talk_questDone = "Thanks to you our research is going great!",
            questType = QUEST_TYPE.CUSTOM,
            questRequest = function(cid) return getPlayerRegionDexed(cid, region) >= need end,
            progress = function(cid) return math.min(getPlayerRegionDexed(cid, region), need), need end,
            requiredLevel = 10 * i,
            canStart = i > 1 and function(cid) return finished(cid, storage - 1) end or nil,
            rewardExp = need * 250 * i,
            rewardItems = { money(5 * i), item(ULTRA_BALL, 5 * i), item(GREAT_POTION, 5 * i) },
            startPosition = place,
            finishPosition = place,
        }
    end
    addQuests({ [aide] = quests })
end

dexChain("johto", "Aide Nora", "Professor Elm", 44080, { 20, 40, 60, 75, 90 }, P.dex_johto)
dexChain("hoenn", "Aide Wesley", "Professor Birch", 44085, { 25, 50, 80, 105, 120 }, P.dex_hoenn)
dexChain("sinnoh", "Aide Penny", "Professor Rowan", 44090, { 20, 40, 60, 80, 95 }, P.dex_sinnoh)
dexChain("unova", "Aide Kemal", "Professor Juniper", 44095, { 30, 60, 90, 115, 140 }, P.dex_unova)

-- Exploration -----------------------------------------------------------------------------------
-- A cave's depths, from the town by its way in: reach the spot on its deepest floor (and beat the
-- trainer waiting there, if any). Storages 44200-44299 (the quest, then its spot), spots 44140-44199,
-- trainers 44700-44799.
local function explore(e)
    local quest, spot = e.storage, e.storage + 1
    StoryTiles[e.aid] = { quest = quest, storage = spot, text = e.found }
    local steps = { { storage = spot, pos = P[e.key .. "_tile"], label = e.label } }
    local request = function(cid) return finished(cid, spot) end
    if (e.trainer) then
        local t = e.trainer
        StoryTrainers[t.name] = {
            storage = t.storage, level = t.level, team = t.team,
            required = function(cid) return started(cid, quest) end,
            idle = t.idle, intro = t.intro, after = t.after,
        }
        steps[2] = { battle = t.storage, pos = P[e.key .. "_battle"], label = "Battle " .. t.name }
        request = function(cid) return finished(cid, spot) and beat(cid, t.storage) end
    end
    addQuests({ [e.giver] = { {
        storage = quest,
        talk_questStarting = e.start,
        talk_questStarted = e.started,
        talk_questFinishing = "You're back! Did you make it to the bottom?",
        talk_questFinished = e.done,
        talk_questFinishFail = "Not yet? " .. e.started,
        talk_questDone = e.after or "Thanks again. Not many trainers make it that far.",
        questType = QUEST_TYPE.CUSTOM,
        questRequest = request,
        requiredLevel = e.level,
        rewardExp = 60 * e.level * e.level,
        rewardItems = { money(math.max(5, math.floor(e.level / 2))), item(GREAT_POTION, 10), item(12165, 10) },
        steps = steps,
        startPosition = P[e.key .. "_giver"],
        finishPosition = P[e.key .. "_giver"],
    } } })
end

local EXPLORATIONS = {
    -- Johto
    { key = "mortar", giver = "Karate Student Koji", storage = 44200, aid = 44140, level = 40, label = "Reach the depths of Mt. Mortar",
      start = "Osu! My master Kiyo went into Mt. Mortar to train and never came back. He must be in the deepest cave. Will you find him?",
      started = "Mt. Mortar is west of Mahogany. Go all the way down and find Master Kiyo!",
      found = "Deep in Mt. Mortar, the sound of punches echoes from the rock: someone is training down here.",
      done = "You found him, and you even beat him?! Master Kiyo will be proud... and sore. Osu!",
      trainer = { name = "Karate King Kiyo", storage = 44701, level = 42, team = { "Hitmonlee", "Hitmonchan", "Hitmontop", "Primeape", "Machoke" },
                  idle = "Hah! Hah! I train alone, in silence.", intro = "You came all the way down here? Then show me your strength! {Battle}!",
                  after = "Osu... my training isn't over yet. Tell Koji I'll be home soon." } },
    { key = "icepath", giver = "Guide Yuki", storage = 44202, aid = 44141, level = 35, label = "Reach the bottom of the Ice Path",
      start = "The Ice Path goes deeper than anyone has mapped. Want to be the first to reach the bottom?",
      started = "The Ice Path is northwest of Blackthorn. Slide carefully and go down to the lowest floor!",
      found = "The lowest floor of the Ice Path: frozen waterfalls and a silence like nothing else.",
      done = "The bottom of the Ice Path! I'll add it to my map. You're braver than you look." },
    { key = "darkcave", giver = "Hiker Dunn", storage = 44204, aid = 44142, level = 18, label = "Reach the far end of Dark Cave",
      start = "Dark Cave is pitch black, and I dropped my lucky lamp somewhere at the far end. Could you go look?",
      started = "Dark Cave's way in is east of Violet. Go to the far end, past the Route 45 side.",
      found = "At the far end of Dark Cave you find a dented old lamp, still half full of oil.",
      done = "My lamp! Wait, you didn't bring it? Ha, as long as it's still there, it's fine. Thanks, kid!" },
    { key = "silver", giver = "Ranger Sora", storage = 44206, aid = 44143, level = 70, label = "Reach the heart of Mt. Silver",
      start = "They say a silent trainer waits deep inside Mt. Silver, stronger than any Champion. Only the best should look for him.",
      started = "Go deep into Mt. Silver Cave. The trainer is waiting at its heart.",
      found = "The heart of Mt. Silver. Snow drifts in from somewhere far above.",
      done = "You beat him?! Then you're the strongest trainer in Johto and Kanto. Unbelievable.",
      trainer = { name = "Pokemon Trainer Red", storage = 44703, level = 80, team = { "Pikachu", "Espeon", "Snorlax", "Venusaur", "Charizard", "Blastoise" },
                  idle = "...", intro = "... {Battle}.", after = "..." } },
    -- Hoenn
    { key = "granite", giver = "Hiker Rocco", storage = 44208, aid = 44144, level = 20, label = "Reach the deepest floor of Granite Cave",
      start = "A man in a fancy suit went into Granite Cave looking for rare stones. Steven, he said. He hasn't come out. Could you check on him?",
      started = "Granite Cave is northwest of Dewford. He'll be on the deepest floor.",
      found = "Granite Cave's deepest floor: the walls glitter with tiny crystals.",
      done = "Steven's fine? He battled you? Ha! That man loves rocks and battles more than anything.",
      trainer = { name = "Steven Stone", storage = 44705, level = 24, team = { "Aron", "Skarmory", "Lairon" },
                  idle = "Rare stones are my passion.", intro = "You came all this way? Let's see how strong you are. {Battle}!",
                  after = "Impressive. I think we'll meet again, at the top of Hoenn." } },
    { key = "shoal", giver = "Shell Bell Maker", storage = 44210, aid = 44145, level = 40, label = "Reach the ice room of Shoal Cave",
      start = "I make Shell Bells from the shells of Shoal Cave. The best ones are in its icy depths. Would you go down for me?",
      started = "Shoal Cave is northwest of Mossdeep. Go down to its ice room.",
      found = "In Shoal Cave's ice room, shells glitter frozen in the floor.",
      done = "The ice room! Then the shells are still there. Thank you, I'll make bells for years!" },
    { key = "rusturf", giver = "Hiker Mike", storage = 44212, aid = 44146, level = 15, label = "Reach the depths of Rusturf Tunnel",
      start = "They dug Rusturf Tunnel deeper than anyone thought. Want to see how far it goes?",
      started = "Rusturf Tunnel is north of Verdanturf. Go down to its lowest passage.",
      found = "The lowest passage of Rusturf Tunnel. Old digging tools lie forgotten in the dirt.",
      done = "That far down? You've got the heart of a hiker!" },
    -- Sinnoh
    { key = "stark", giver = "Survival Guide Ona", storage = 44214, aid = 44147, level = 70, label = "Reach the magma chamber of Stark Mountain",
      start = "Buck, a strong young trainer, went into Stark Mountain after a legend that sleeps in its magma. Can you follow him?",
      started = "Stark Mountain is northwest of the Survival Area. Go to its deepest chamber.",
      found = "Stark Mountain's magma chamber. The heat is unbearable, and something huge sleeps nearby.",
      done = "You found Buck and beat him? He'll be furious... and thrilled. Thank you!",
      trainer = { name = "Buck", storage = 44707, level = 72, team = { "Claydol", "Skuntank", "Toxicroak", "Weavile", "Magmortar" },
                  idle = "Hot, hot, hot!", intro = "Hey, you followed me all the way here? Let's battle, then! {Battle}!",
                  after = "Wow, you're strong! I'm going to keep training here." } },
    { key = "victory_s", giver = "Ace Trainer Hal", storage = 44216, aid = 44148, level = 65, label = "Reach the depths of Victory Road",
      start = "Sinnoh's Victory Road hides a whole second cave under it. Only the toughest trainers go there. Interested?",
      started = "Victory Road is south of here. Go down past its main tunnels to the deepest floor.",
      found = "The deepest floor of Victory Road. Strong Pokemon watch you from the dark.",
      done = "You made it down there and back? You're ready for anything now." },
    -- Unova
    { key = "chargestone", giver = "Cedric Juniper", storage = 44218, aid = 44149, level = 30, label = "Reach the depths of Chargestone Cave",
      start = "I'm Cedric, Professor Juniper's father. The floating stones of Chargestone Cave fascinate me. Will you go to its lowest floor for me?",
      started = "Chargestone Cave is east of Mistralton. Go down to its lowest floor.",
      found = "Chargestone Cave's lowest floor. The stones hum and crackle as they float.",
      done = "Wonderful! My daughter will want to hear all about it." },
    { key = "twist", giver = "Hiker Brann", storage = 44220, aid = 44150, level = 40, label = "Reach the bottom of Twist Mountain",
      start = "Twist Mountain's tunnels wind down forever. I lost my way last winter. Do you dare to go to the bottom?",
      started = "Twist Mountain is far west of Icirrus. Go all the way down.",
      found = "The bottom of Twist Mountain. Ice crystals grow from the walls.",
      done = "You found the bottom! Next winter, I'll go with a map. Your map!" },
    { key = "mistralton", giver = "Ranger Fae", storage = 44222, aid = 44151, level = 45, label = "Reach the depths of Mistralton Cave",
      start = "People say a legendary Pokemon guards the deepest part of Mistralton Cave. I've never been brave enough. Will you go?",
      started = "Mistralton Cave is east of town, past Chargestone Cave. Go down to its deepest floor.",
      found = "Mistralton Cave's deepest floor. A hoofprint, larger than any horse's, is pressed into the rock.",
      done = "A hoofprint? Then Cobalion really was there... Thank you!" },
    { key = "wellspring", giver = "Hiker Tod", storage = 44224, aid = 44152, level = 15, label = "Reach the depths of Wellspring Cave",
      start = "Wellspring Cave has a spring at its bottom, so clear it glows. Go see it for yourself!",
      started = "Wellspring Cave is north of Nacrene. Go down to the spring.",
      found = "The spring at the bottom of Wellspring Cave glows a faint blue.",
      done = "Beautiful, isn't it? Few people ever see it." },
}
for _, e in ipairs(EXPLORATIONS) do
    explore(e)
end

-- A story tile was stepped on (activationTile.lua, action ids 44100-44199).
function doPlayerStoryTile(cid, actionId, position)
    local tile = StoryTiles[actionId]
    if (not tile or not isPlayer(cid) or not started(cid, tile.quest)) then
        return true
    end
    local ready = true
    if (type(tile.needs) == "function") then
        ready = tile.needs(cid)
    elseif (tile.needs) then
        ready = finished(cid, tile.needs)
    end
    if (not ready) then
        doPlayerSendCancel(cid, __L(cid, tile.notYet or "Nothing happens."))
        return true
    end
    local missing = tile.item and getPlayerItemCount(cid, tile.item) == 0
    if (finished(cid, tile.storage) and not missing) then
        return true
    end
    if (tile.item and missing) then
        doPlayerAddItem(cid, tile.item, 1)
    end
    doSendMagicEffect(position, CONST_ME_MAGIC_BLUE)
    doPlayerSendTextMessage(cid, MESSAGE_EVENT_ADVANCE, __L(cid, tile.text))
    doCreatureSetStorage(cid, tile.storage, QUEST_STATUS.FINISHED)
    return true
end
