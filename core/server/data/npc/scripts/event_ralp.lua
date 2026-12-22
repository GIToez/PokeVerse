setCreatureIcon(getNpcId(), CREATURE_ICONS.QUEST)

local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)
local talkState = {}
local lastOption = {}

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg) npcHandler:onCreatureSay(cid, type, msg) end
function onThink() npcHandler:onThink() end

local SHOP = "easter_ralp"
local COLORED_EGGS = { 6541, 6542, 6543, 6544, 6545 }
local GOLDEN_EGG = 24549 -- the shop's token (EventShop easter_ralp)
local EGGS_PER_GOLDEN = 5
local TALK_STATES = {
    NONE = 0,
    DEPOSIT = 1,
    HOW_MUCH_BALLS = 2,
    EXCHANGE_CONFIRM = 3
}
local TALKSTATE_NONE = 0
local TALKSTATE_EXCHANGING = 100


local function openShop(cid)
    if (EventShop.open(cid, SHOP, getNpcId())) then
        selfSay("Take a look at the gifts.", cid)
        return true
    end
    doPlayerPopupFYI(cid, EventShop.fyi(SHOP))
    return false
end

function creatureSayCallback(cid, type, msg)
    if (not npcHandler:isFocused(cid)) then
        return false
    end

    local talkUser = NPCHANDLER_CONVBEHAVIOR == CONVERSATION_DEFAULT and 0 or cid
    msg = string.lower(msg)
    local offer = EventShop.findOffer(SHOP, msg)

    -- colored eggs (from the Easter eggs) for Golden Easter Eggs, EGGS_PER_GOLDEN to one
    if ((msgcontains(msg, 'colored') or msgcontains(msg, 'coloured') or msgcontains(msg, 'colorido')
            or (msgcontains(msg, 'egg') and not msgcontains(msg, 'golden') and not offer))) then
        local have = 0
        for _, id in ipairs(COLORED_EGGS) do
            have = have + getPlayerItemCount(cid, id)
        end
        if (have < EGGS_PER_GOLDEN) then
            selfSay(string.format(__L(cid, "Bring me colored eggs from the Easter eggs and I'll give you a golden easter egg for every %d of them. You have %d."), EGGS_PER_GOLDEN, have), cid)
            talkState[talkUser] = TALK_STATES.NONE
        else
            selfSay(string.format(__L(cid, "You have %d colored eggs: that's %d golden easter eggs. Trade them? {Yes} or {No}"), have, math.floor(have / EGGS_PER_GOLDEN)), cid)
            talkState[talkUser] = TALK_STATES.DEPOSIT
        end
    elseif ((msgcontains(msg, 'yes') or msgcontains(msg, 'sim')) and talkState[talkUser] == TALK_STATES.DEPOSIT) then
        local have = 0
        for _, id in ipairs(COLORED_EGGS) do
            have = have + getPlayerItemCount(cid, id)
        end
        local golden = math.floor(have / EGGS_PER_GOLDEN)
        if (golden < 1) then
            selfSay("You don't have enough colored eggs anymore.", cid)
        else
            local left = golden * EGGS_PER_GOLDEN
            for _, id in ipairs(COLORED_EGGS) do
                local take = math.min(left, getPlayerItemCount(cid, id))
                if (take > 0) then
                    doPlayerRemoveItem(cid, id, take)
                    left = left - take
                end
            end
            doPlayerSafeAddItem(cid, GOLDEN_EGG, golden, true)
            selfSay(string.format(__L(cid, "Here you are: %d golden easter eggs. Happy Easter!"), golden), cid)
        end
        talkState[talkUser] = TALK_STATES.NONE

    elseif (offer) then
        lastOption[talkUser] = offer.id
        talkState[talkUser] = TALKSTATE_EXCHANGING
        selfSay(string.format(__L(cid, "You want to exchange %s golden easter egg for a %s?"), offer.price, offer.name), cid)

    elseif (msgcontains(msg, 'golden easter') or msgcontains(msg, 'easter') or msgcontains(msg, 'trade')) then
        selfSay("Here you can exchange golden easter eggs into gifts, you can see the {options}.", cid)

    elseif (msgcontains(msg, 'option') or msgcontains(msg, 'opcoes')) then
        openShop(cid)

    elseif ((msgcontains(msg, 'yes') or msgcontains(msg, 'sim')) and talkState[talkUser] == TALKSTATE_EXCHANGING and
            lastOption[talkUser]) then
        local ok, text = EventShop.exchange(cid, SHOP, lastOption[talkUser], 1)
        selfSay(text, cid)
        talkState[talkUser] = TALKSTATE_NONE

    elseif (msgcontains(msg, 'no') or msgcontains(msg, 'nao')) then
        selfSay("Ok.", cid)
        talkState[talkUser] = TALKSTATE_NONE

    else
        talkState[talkUser] = TALK_STATES.NONE
        selfSay("Ok...", cid)
    end

    return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
