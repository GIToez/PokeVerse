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

-- Token Boxes (presents, the Grinch invasion) or Christmas Tokens (the Christmas raids); the player
-- picks one by naming it, Token Boxes until then
local SHOP_BOXES = "christmas_grinch"
local SHOP_TOKENS = "christmas_santa"
local shopOf = {}
local TALKSTATE_NONE = 0
local TALKSTATE_EXCHANGING = 10

local function openShop(cid, SHOP)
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
    if (msgcontains(msg, 'christmas token') or msgcontains(msg, 'tokens')) then
        shopOf[talkUser] = SHOP_TOKENS
        selfSay("Christmas Tokens it is! You can see the {options}.", cid)
        return true
    elseif (msgcontains(msg, 'token box') or msgcontains(msg, 'boxes')) then
        shopOf[talkUser] = SHOP_BOXES
        selfSay("Token Boxes it is! You can see the {options}.", cid)
        return true
    end
    local SHOP = shopOf[talkUser] or SHOP_BOXES
    local offer = EventShop.findOffer(SHOP, msg)

    if (offer) then
        lastOption[talkUser] = offer.id
        talkState[talkUser] = TALKSTATE_EXCHANGING
        selfSay(string.format(__L(cid, "You want to exchange %s %s for a %s?"), offer.price,
            SHOP == SHOP_TOKENS and "christmas tokens" or "token boxes", offer.name), cid)

    elseif (msgcontains(msg, 'christmas') or msgcontains(msg, 'gift') or msgcontains(msg, 'presente') or
            msgcontains(msg, 'natal') or msgcontains(msg, 'trade')) then
        selfSay("Here you can exchange {Christmas Tokens} or {Token Boxes} for christmas gifts, you can see the {options}.", cid)

    elseif (msgcontains(msg, 'option') or msgcontains(msg, 'opcoes')) then
        openShop(cid, SHOP)

    elseif ((msgcontains(msg, 'yes') or msgcontains(msg, 'sim')) and talkState[talkUser] == TALKSTATE_EXCHANGING and
            lastOption[talkUser]) then
        local ok, text = EventShop.exchange(cid, SHOP, lastOption[talkUser], 1)
        selfSay(text, cid)
        talkState[talkUser] = TALKSTATE_NONE

    elseif (msgcontains(msg, 'no') or msgcontains(msg, 'nao')) then
        selfSay("Ho ho ho!", cid)
        talkState[talkUser] = TALKSTATE_NONE

    else
        npcHandler.talkState[talkUser] = doQuestTalk(cid, "Santa Claus", msg, npcHandler.talkState[talkUser])
    end

    return true
end

npcHandler:setCallback(CALLBACK_GREET, function(cid)
    if (not npcHandler:isInRange(cid)) then
        return false
    end

    if (getCreatureStorage(cid, 8639) == QUEST_STATUS.STARTED or getCreatureStorage(cid, 8572) == QUEST_STATUS.FINISHED) then
        selfSay("Ho Ho Ho! I can exchange {Christmas Tokens} and {Token Boxes} for {christmas gifts}. Shhh! ... How is the {mission}?", cid)
        npcHandler:addFocus(cid)
        return false
    end

    return true
end)

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new())
