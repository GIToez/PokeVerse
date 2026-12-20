-- Aldabonero: while Christmas runs he stands in the Union Room and on the North Pole, the Grinch
-- invasion's island (051-christmasEvent.lua, ChristmasEvent.NORTH_POLE), and takes players between them.
setCreatureIcon(getNpcId(), CREATURE_ICONS.QUEST)

local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)
local talkState = {}

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local TALKSTATE_SENDING = 1

local function onIsland()
    return ChristmasEvent.isOnNorthPole(getNpcPos())
end

function creatureSayCallback(cid, type, msg)
    if (not npcHandler:isFocused(cid)) then
        return false
    end

    local talkUser = NPCHANDLER_CONVBEHAVIOR == CONVERSATION_DEFAULT and 0 or cid
    msg = string.lower(msg)

    if (msgcontains(msg, 'help') or msgcontains(msg, 'ajuda') or msgcontains(msg, 'north pole') or
            msgcontains(msg, 'back') or msgcontains(msg, 'travel') or msgcontains(msg, 'grinch')) then
        if (onIsland()) then
            selfSay("Had enough snow? I'll take you back to the {Union Room}. Shall we go? {Yes} or {No}", cid)
        else
            selfSay("The Grinch keeps coming to the North Pole for Santa's presents! When he does, grab them before he does and Santa's chair gives everyone an experience bonus. Shall I take you there? {Yes} or {No}", cid)
        end
        talkState[talkUser] = TALKSTATE_SENDING
    elseif ((msgcontains(msg, 'yes') or msgcontains(msg, 'sim')) and talkState[talkUser] == TALKSTATE_SENDING) then
        talkState[talkUser] = nil
        npcHandler:releaseFocus(cid)
        if (onIsland()) then
            selfSay("Merry Christmas!", cid)
            ChristmasEvent.fromNorthPole(cid)
        else
            selfSay("Bundle up, here we go!", cid)
            ChristmasEvent.toNorthPole(cid)
        end
    elseif (msgcontains(msg, 'no') or msgcontains(msg, 'nao')) then
        talkState[talkUser] = nil
        selfSay("Maybe later then. Ho ho ho!", cid)
    else
        selfSay(onIsland() and "Want to go {back}?" or "Want to {help} Santa at the North Pole?", cid)
    end

    return true
end

npcHandler:setCallback(CALLBACK_GREET, function(cid)
    if (not npcHandler:isInRange(cid)) then
        return false
    end
    if (onIsland()) then
        selfSay(string.format("Brrr, %s! Ready to go {back} to the Union Room?", getCreatureName(cid)), cid)
    else
        selfSay(string.format("Hey %s, the Grinch is after Santa's presents! {Help} us at the North Pole!", getCreatureName(cid)), cid)
    end
    npcHandler:addFocus(cid)
    return false
end)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
