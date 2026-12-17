-- The trainers of the regions' main stories (lib/ps/config/storyQuests.lua, StoryTrainers by name):
-- beaten once, when the quest they belong to is under way. Before that they only talk.
local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)

local name = getNpcName()
local trainer = StoryTrainers and StoryTrainers[name]
local npcBattle
if (trainer) then
    npcBattle = NpcBattle:new(name, trainer.storage - 1, trainer.storage, npcHandler)
    npcBattle:setPokemons(trainer.team)
    npcBattle:setDifficulty(trainer.level)
    npcBattle:setRewardBaseExp(math.max(40, math.floor(trainer.level * 6)))
    npcBattle:setRewardRespect(2)
    npcBattle:setRequiredRespect(0)
    npcBattle:setOneWin(true)
    npcBattle:setRequired(trainer.required)
    if (trainer.requiredMessage) then
        npcBattle.requiredMessage = trainer.requiredMessage
    end
    if (trainer.onWin) then
        npcBattle:setOnWin(trainer.onWin)
    end
else
    log(LOG_TYPES.ERROR, "npcbattle_story.lua: no StoryTrainers entry", name)
end

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

-- what the trainer says to this player now
local function line(cid)
    if (getPlayerDefeatedNPC(cid, trainer.storage)) then
        return trainer.after
    elseif (trainer.required(cid)) then
        return trainer.intro
    end
    return trainer.idle
end

npcHandler:setCallback(CALLBACK_GREET, function(cid)
    if (not npcHandler:isInRange(cid) or not trainer) then
        return false
    end
    selfSay(__L(cid, line(cid)), cid)
    npcHandler:addFocus(cid)
    return false
end)

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, function(cid, type, msg)
    if (not npcHandler:isFocused(cid) or not npcBattle) then
        return false
    end

    local talkUser = NPCHANDLER_CONVBEHAVIOR == CONVERSATION_DEFAULT and 0 or cid

    if (msgcontains(msg, 'battle') or msgcontains(msg, 'fight') or msgcontains(msg, 'duel') or msgcontains(msg, 'batalha') or msgcontains(msg, 'duelar')) then
        npcHandler.talkState[talkUser] = npcBattle:doTalkStart(getNpcId(), cid)

    elseif (msgcontains(msg, 'yes') or msgcontains(msg, 'sim')) then
        npcHandler.talkState[talkUser] = npcBattle:doTalkEnd(getNpcId(), cid, npcHandler.talkState[talkUser])

    else
        selfSay(__L(cid, line(cid)), cid)
    end
    return true
end)

npcHandler:addModule(FocusModule:new())
