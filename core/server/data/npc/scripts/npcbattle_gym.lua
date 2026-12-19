-- The Johto gyms' trainers and leaders (scripts/mapper/build_gyms.py): each one's team, level and
-- storages are in lib/ps/config/gyms.lua, by the NPC's name (GymTrainers, GymLeaderBattles). Like
-- Kanto's gyms: a trainer is beaten once; the leader battles only once all the gym's trainers are
-- beaten, and gives the gym's badge.
local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler, CONVERSATION_DEFAULT)
NpcSystem.parseParameters(npcHandler)
local talkState = {}

local name = getNpcName()
local trainer = GymTrainers and GymTrainers[name]
local leader = GymLeaderBattles and GymLeaderBattles[name]
local npcBattle
if (leader) then
    npcBattle = NpcBattle:new(name, leader.storage, leader.storage + 1, npcHandler)
    npcBattle:setPokemons(leader.team)
    npcBattle:setRewardBaseExp(5000)
    npcBattle:setRewardBadge(BADGES[leader.badge])
    npcBattle:setRewardRespect(2)
    npcBattle:setPayRespect(3)
    npcBattle:setOneWin(true)
    npcBattle:setDifficulty(leader.level)
    npcBattle:setRequiredTrainers(leader.trainers)
    npcBattle:setPokemonDefeatExperienced(true)
elseif (trainer) then
    npcBattle = NpcBattle:new(name, trainer.storage, trainer.storage + 1, npcHandler)
    npcBattle:setPokemons(trainer.team)
    npcBattle:setRewardBaseExp(trainer.level * 20)
    npcBattle:setOneWin(true)
    npcBattle:setDifficulty(trainer.level)
    npcBattle:setPokemonDefeatExperienced(true)
else
    log(LOG_TYPES.ERROR, "npcbattle_gym.lua: no GymTrainers or GymLeaderBattles entry", name)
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
