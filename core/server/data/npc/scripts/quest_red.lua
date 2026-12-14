setCreatureIcon(getNpcId(), CREATURE_ICONS.QUEST)

local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end

function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end

function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end

function onThink() npcHandler:onThink() end

function sayStory(...) return npcHandler:sayStory(...) end

local FIRST_POKEMON_STORAGE = 8506
local FIRSTY_CITY_STORAGE = 8507

-- the towns of the region the trainer told Professor Oak about (config/startRegions.lua)
local function townFor(region, msg)
    for _, town in ipairs(region.towns) do
        if (town:lower() == msg) then
            return town
        end
    end
    return nil
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, function(cid, type, msg)
    if (not npcHandler:isFocused(cid)) then
        return false
    end

    local talkUser = NPCHANDLER_CONVBEHAVIOR == CONVERSATION_DEFAULT and 0 or cid

    if (--getCreatureStorage(cid, FIRSTY_CITY_STORAGE) ~= QUEST_STATUS.FINISHED and
            getCreatureStorage(cid, FIRST_POKEMON_STORAGE) == QUEST_STATUS.FINISHED) then
        local region = getPlayerStartRegion(cid)
        msg = string.lower(msg):gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s+town$", ""):gsub("%s+city$", "")
        local town = townFor(region, msg)
        if (town) then
            local townId = getTownId(town)
            doPlayerSetTown(cid, townId)
            if (town == "Pallet") then
                selfSay("Good choice! Here you go! Go see Professor Oak in his lab, he has some missions that will teach you the basics.", cid)
            elseif (town == region.towns[1]) then
                selfSay(string.format(__L(cid, "Good choice! %s is where every trainer from %s starts. Good luck!"), town, region.name), cid)
            elseif (region.name == "Kanto") then
                selfSay("Here you go! Good luck! Remember that Pallet is always open to trainers that want to help!", cid)
            else
                selfSay("Here you go! Good luck!", cid)
            end
            doCreatureSetStorage(cid, FIRSTY_CITY_STORAGE, QUEST_STATUS.FINISHED)
            doTeleportThing(cid, getTownTemplePosition(townId), false)
            doPlayerPopupFYI(cid, string.format(__L(cid, 'You are now in %s! Try to walk around and talk with NPCs to start out quests!\nSimple speak out "Hi" and "Quest".'), town))
            doSendPlayerExtendedOpcode(cid, EXTENDED_IDS.GAMEPLAY_TUTORIAL_IMAGE, "") -- Hide
            doSendPlayerExtendedOpcode(cid, EXTENDED_IDS.GAMEPLAY_TUTORIAL_TEXT, "") -- Hide

        else
            local others = {}
            for i = 2, #region.towns do
                others[#others + 1] = region.towns[i]
            end
            if (region.name == "Kanto") then
                selfSay("Now, which city do you want to start in? If you're new, I recommend {Pallet}: Professor Oak and his assistants have missions there that teach you fishing, Headbutt and more.", cid)
            else
                selfSay(string.format(__L(cid, "Now, which %s town do you want to start in? If you're new, I recommend {%s}, where the region's story begins."),
                    region.name, region.towns[1]), cid)
            end
            selfSay(string.format(__L(cid, "You can also pick %s."), formatStartChoices(others)), cid)
        end
    end

    return true
end)

npcHandler:setCallback(CALLBACK_GREET, function(cid)
    doSendPlayerExtendedOpcode(cid, EXTENDED_IDS.GAMEPLAY_TUTORIAL_TEXT, "") -- Hide
    doSendPlayerExtendedOpcode(cid, EXTENDED_IDS.GAMEPLAY_TUTORIAL_IMAGE, "") -- hide
    return true
end)

npcHandler:addModule(FocusModule:new())
