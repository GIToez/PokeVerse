-- The route and cave trainers of Johto, Hoenn, Sinnoh and Unova (scripts/mapper/build_region_trainers.py):
-- each one's team, level and storages are in lib/ps/config/regionTrainers.lua, by the NPC's name. Like
-- Kanto's route trainers: a battle again after six hours, experience and respect for winning.
local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler, CONVERSATION_DEFAULT)
NpcSystem.parseParameters(npcHandler)
local talkState = {}

local trainer = RegionTrainers and RegionTrainers[getNpcName()]
local npcBattle
if (trainer) then
    npcBattle = NpcBattle:new(getNpcName(), trainer.storage, trainer.storage + 1, npcHandler)
    npcBattle:setPokemons(trainer.team)
    npcBattle:setDifficulty(trainer.level)
    npcBattle:setRewardBaseExp(math.max(20, math.floor(trainer.level * 3.5)))
    npcBattle:setBaseBet(27)
    npcBattle:setRewardRespect(1)
    npcBattle:setRequiredRespect(0)
    npcBattle:setPokemonDefeatExperienced(true)
else
    log(LOG_TYPES.ERROR, "npcbattle_region.lua: no RegionTrainers entry", getNpcName())
end

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

function creatureSayCallback(cid, type, msg)
    if (not npcHandler:isFocused(cid) or not npcBattle) then
        return false
    end

    local talkUser = NPCHANDLER_CONVBEHAVIOR == CONVERSATION_DEFAULT and 0 or cid

    if (msgcontains(msg, 'battle') or msgcontains(msg, 'fight') or msgcontains(msg, 'duel') or msgcontains(msg, 'batalha') or msgcontains(msg, 'duelar')) then
        talkState[talkUser] = npcBattle:doTalkStart(getNpcId(), cid)

    elseif (msgcontains(msg, 'yes') or msgcontains(msg, 'sim')) then
        talkState[talkUser] = npcBattle:doTalkEnd(getNpcId(), cid, talkState[talkUser])

    else
        selfSay("Ok..", cid)
    end
    return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
