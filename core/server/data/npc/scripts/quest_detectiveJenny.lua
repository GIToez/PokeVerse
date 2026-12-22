-- Officer Jenny on Christmas duty (ChristmasEvent.NPCS): at the North Pole she sends trainers after
-- the present thief, in the Grinch's hideout under Cerulean she is caught in his trap. Her quests are
-- QUESTS["Detective Jenny"] (003-quest.lua); her radar gets into the hideout (jennysRadar.lua).
setCreatureIcon(getNpcId(), CREATURE_ICONS.QUEST)

local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler, CONVERSATION_DEFAULT)
NpcSystem.parseParameters(npcHandler)

local RADAR = 25246
local FIRST_QUEST = 8563

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, function(cid, type, msg)
    if (not npcHandler:isFocused(cid)) then
        return false
    end
    local talkUser = NPCHANDLER_CONVBEHAVIOR == CONVERSATION_DEFAULT and 0 or cid

    -- a lost radar: the hideout can't be reached without one, and Santa asks for it at the end
    if (msgcontains(msg, 'radar') and getCreatureStorage(cid, FIRST_QUEST) ~= QUEST_STATUS.UNSTARTED
            and getCreatureStorage(cid, 8639) ~= QUEST_STATUS.FINISHED) then
        if (getPlayerItemCount(cid, RADAR) > 0) then
            selfSay("You already have my radar. Use it on the sewer wall under Cerulean City.", cid)
        else
            doPlayerAddUniqueItem(cid, RADAR, 1, true)
            selfSay("Lost it? Here's another radar. Don't lose this one!", cid)
        end
        return true
    end

    npcHandler.talkState[talkUser] = doQuestTalk(cid, "Detective Jenny", msg, npcHandler.talkState[talkUser])
    return true
end)
npcHandler:addModule(FocusModule:new())
