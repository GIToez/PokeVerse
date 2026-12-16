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

-- A story tile was stepped on (activationTile.lua, action ids 44100-44199).
function doPlayerStoryTile(cid, actionId, position)
    local tile = StoryTiles[actionId]
    if (not tile or not isPlayer(cid) or not started(cid, tile.quest)) then
        return true
    end
    if (tile.needs and not finished(cid, tile.needs)) then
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
