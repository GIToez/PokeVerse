-- Discord giveaways: the PokeVerse-Discord bot runs giveaways (timed draws, first-come drops,
-- holiday and member milestone giveaways) for members with a linked account (061-discordAccounts.lua).
-- Switched by discordBridgeGiveaways; needs discordBridgeAccountLinking too.
--
-- The bot owns the giveaway (its post, the entries and the draw). The game owns who may win and the
-- prizes:
--   giveaway.rules    the default entry rules and prize limits
--   giveaway.prize    checks a prize (Verse Orbs, or an item and count) and names it
--   giveaway.check    whether a Discord user may enter: linked (before the giveaway started), not
--                     staff, a character at the minimum level and enough days played; with keys for
--                     the account and its last IP address, so one account or IP wins once per giveaway
--   giveaway.award    pays a winner, once per giveaway: Verse Orbs go on the account, items to the
--                     main character's PC inbox (or wait for a claim)
--   giveaway.pending  a winner's items still waiting for a claim
--   giveaway.claim    sends the waiting items to one of the winner's characters (/claim in Discord)
--   giveaway.announce tells the trainers in the game: a giveaway started (how to enter, the Discord
--                     invite), ends soon, ended (with its winners) or was cancelled; "sync" sends the
--                     open giveaways without a notice. Trainers logging in hear of the open ones.
-- In game, !claim sends the waiting items of the account to the speaking character.
--
-- The ledger `discord_giveaway_prizes` (schemas/pokeverse-extensions.sql) has one row per giveaway
-- and Discord user, and one per giveaway and account, so a retried or repeated award never pays twice.

DiscordGiveaways = {}

local STAFF_GROUP = 2 -- Tutor and up (groups.xml)
local MAX_STACK = ITEM_STACK_MAX or 100
local DAY = 24 * 60 * 60

local fail = DiscordBridge.fail
local queryRows = DiscordBridge.queryRows
local queryNumber = DiscordBridge.queryNumber

local function config(key, default)
    local value = getConfigValue(key)
    if (value == nil) then
        return default
    end
    return value
end

local function info()
    return getDiscordBridgeInfo and getDiscordBridgeInfo() or {}
end

function DiscordGiveaways.isEnabled()
    return info().accountLinking == true and config("discordBridgeGiveaways", true) == true
end

local function requireEnabled()
    if (not DiscordGiveaways.isEnabled()) then
        fail("disabled", "giveaways are disabled on this server")
    end
end

local function rules()
    return {
        minLevel = tonumber(config("discordBridgeGiveawayMinLevel", 20)) or 20,
        minDays = tonumber(config("discordBridgeGiveawayMinDays", 3)) or 3,
        maxOrbs = tonumber(config("discordBridgeGiveawayMaxOrbs", 500)) or 500,
        maxItems = tonumber(config("discordBridgeGiveawayMaxItems", 100)) or 100,
    }
end
DiscordGiveaways.rules = rules

local function isInteger(value)
    return type(value) == "number" and value == math.floor(value)
end

local function validDiscordUserId(id)
    return type(id) == "string" and id:match("^%d+$") ~= nil and #id >= 17 and #id <= 20
end

local function requireDiscordUserId(params)
    if (not validDiscordUserId(params.discordUserId)) then
        fail("invalid_params", "invalid Discord user id")
    end
    return params.discordUserId
end

local function requireLink(discordUserId)
    local link = DiscordAccounts.getLinkByDiscordUser(discordUserId)
    if (not link) then
        fail("not_linked", "this Discord user is not linked")
    end
    return link
end

local function plural(count, word)
    return count == 1 and string.format("1 %s", word) or string.format("%d %ss", count, word)
end

-- Prizes ----------------------------------------------------------------------------------------

-- A prize from the bot: {kind = "orbs", amount = n} or {kind = "item", item = name or id, amount = n}.
-- Returns {kind, amount, itemId, name, text}, or fails with invalid_prize.
local function checkPrize(prize)
    if (type(prize) ~= "table") then
        fail("invalid_prize", "the prize is missing")
    end
    local limits = rules()
    local amount = prize.amount
    if (prize.kind == "orbs") then
        if (not isInteger(amount) or amount < 1 or amount > limits.maxOrbs) then
            fail("invalid_prize", string.format("Verse Orbs must be a whole number from 1 to %d", limits.maxOrbs))
        end
        return {kind = "orbs", amount = amount, itemId = 0, name = "Verse Orb", text = plural(amount, "Verse Orb")}
    elseif (prize.kind == "item") then
        if (not isInteger(amount) or amount < 1 or amount > limits.maxItems) then
            fail("invalid_prize", string.format("the item count must be a whole number from 1 to %d", limits.maxItems))
        end
        local itemId = prize.item
        if (type(itemId) == "string") then
            local text = DiscordBridge.sanitizeText(itemId, 60) or ""
            itemId = tonumber(text) or (text ~= "" and getItemIdByName(text, false)) or nil
        end
        local item = isInteger(itemId) and itemId > 0 and getItemInfo(itemId) or nil
        if (not item or not item.pickupable or not item.movable) then
            fail("invalid_prize", "there is no item by that name or id that players can carry")
        end
        local name = getItemNameById(itemId)
        if (type(name) ~= "string" or name == "") then
            fail("invalid_prize", "that item has no name")
        end
        return {kind = "item", amount = amount, itemId = itemId, name = name, stackable = item.stackable,
            text = string.format("%dx %s", amount, name)}
    end
    fail("invalid_prize", "the prize kind must be orbs or item")
end

local function prizeReply(prize)
    return {kind = prize.kind, amount = prize.amount, itemId = prize.itemId, name = prize.name, text = prize.text}
end

-- Entry checks ----------------------------------------------------------------------------------

local function liveGroup(character)
    local cid = getPlayerByGUID(character.id)
    if (cid and isPlayer(cid)) then
        return getPlayerGroupId(cid), getPlayerLevel(cid)
    end
    return character.group_id, character.level
end

-- Days with at least one login on any of the account's characters.
local function daysPlayed(accountId)
    return queryNumber(string.concat("SELECT COUNT(DISTINCT FLOOR(l.`date` / ", DAY, ")) AS `days` ",
        "FROM `datalog_logins` l JOIN `players` p ON p.`id` = l.`player_id` WHERE p.`account_id` = ",
        tonumber(accountId) or 0, ";"), "days") or 0
end

local function key(kind, value)
    return std.sha1(string.concat(config("discordBridgeSecret", ""), ":giveaway:", kind, ":", value)):sub(1, 16)
end

-- The IP address the account last played from, as a key (never the address itself).
local function ipKey(accountId)
    local row = queryRows(string.concat("SELECT `lastip` FROM `players` WHERE `account_id` = ", tonumber(accountId) or 0,
        " AND `lastip` <> 0 ORDER BY `lastlogin` DESC LIMIT 1;"), {lastip = "long"})[1]
    return row and key("ip", row.lastip) or ""
end

-- Returns a table for the bot: eligible, reason (when not), and what was checked.
function DiscordGiveaways.check(discordUserId, entryRules)
    local link = DiscordAccounts.getLinkByDiscordUser(discordUserId)
    if (not link) then
        return {eligible = false, reason = "not_linked"}
    end
    local answer = {eligible = false, accountKey = key("account", link.account_id), ipKey = ipKey(link.account_id),
        linkedAt = link.linked_at}
    if (entryRules.linkedBefore and link.linked_at > entryRules.linkedBefore) then
        answer.reason = "linked_late"
        return answer
    end

    local level = 0
    for _, character in ipairs(DiscordAccounts.getCharacters(link.account_id)) do
        local group, characterLevel = liveGroup(character)
        if ((tonumber(group) or 1) >= STAFF_GROUP) then
            answer.reason = "staff"
            return answer
        end
        level = math.max(level, tonumber(characterLevel) or 0)
    end
    answer.level = level
    answer.days = daysPlayed(link.account_id)
    if (level < entryRules.minLevel) then
        answer.reason = "level"
    elseif (answer.days < entryRules.minDays) then
        answer.reason = "days"
    else
        answer.eligible = true
    end
    return answer
end

-- Delivery --------------------------------------------------------------------------------------

local PRIZE_FIELDS = {id = "number", giveaway_id = "string", account_id = "number", title = "string", kind = "string",
    itemtype = "number", amount = "number", status = "string", player_id = "number"}

local function prizeQuery(where)
    return string.concat("SELECT `id`, `giveaway_id`, `account_id`, `title`, `kind`, `itemtype`, `amount`, `status`, ",
        "IFNULL(`player_id`, 0) AS `player_id` FROM `discord_giveaway_prizes` WHERE ", where, " ORDER BY `id` ASC;")
end

local function rowText(row)
    if (row.kind == "orbs") then
        return plural(row.amount, "Verse Orb")
    end
    return string.format("%dx %s", row.amount, getItemNameById(row.itemtype) or "item")
end

local function characterName(playerId)
    return playerId > 0 and getPlayerNameByGUID(playerId) or nil
end

local function notifyAccount(accountId, text)
    for _, cid in ipairs(getPlayersOnline()) do
        if (getPlayerAccountId(cid) == accountId) then
            doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, text)
        end
    end
end

-- Sends a waiting item prize to a character's PC inbox (the depot for trainers without the PC).
-- What could not be sent stays waiting. Returns true when all of it arrived.
local function deliver(row, playerId, name)
    local info = getItemInfo(row.itemtype)
    local left = row.amount
    while (left > 0) do
        local count = (info and info.stackable) and math.min(left, MAX_STACK) or 1
        local item = doCreateItemEx(row.itemtype, count)
        if (not item or not doPlayerAddDepotItemByName(name, item)) then
            if (item) then
                doRemoveItem(item)
            end
            log(LOG_TYPES.ERROR, "DiscordGiveaways - could not deliver", row.id, name, row.itemtype, left)
            break
        end
        left = left - count
    end
    if (left == 0) then
        db.executeQuery(string.concat("UPDATE `discord_giveaway_prizes` SET `status` = 'delivered', `player_id` = ", playerId,
            ", `delivered_at` = ", os.time(), " WHERE `id` = ", row.id, ";"))
        local cid = getPlayerByGUID(playerId)
        if (cid and isPlayer(cid)) then
            local place = (PC and PC.enabled(cid)) and "your PC inbox" or "your depot"
            doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE,
                string.concat("Discord giveaway: ", rowText(row), " arrived in ", place, ". Enjoy!"))
        end
        return true
    end
    if (left < row.amount) then
        db.executeQuery(string.concat("UPDATE `discord_giveaway_prizes` SET `amount` = ", left, " WHERE `id` = ", row.id, ";"))
    end
    return false
end

local function waitingRows(accountId)
    return queryRows(prizeQuery(string.concat("`account_id` = ", tonumber(accountId) or 0,
        " AND `kind` = 'item' AND `status` = 'pending'")), PRIZE_FIELDS)
end

-- At login: the prizes waiting for this character (its account's main when they were won)
function DiscordGiveaways.onLogin(cid)
    if (not DiscordGiveaways.isEnabled()) then
        return
    end
    local guid = getPlayerGUID(cid)
    local name = getCreatureName(cid)
    local sent = 0
    for _, row in ipairs(queryRows(prizeQuery(string.concat("`player_id` = ", guid, " AND `kind` = 'item' AND `status` = 'pending'")),
            PRIZE_FIELDS)) do
        if (deliver(row, guid, name)) then
            sent = sent + 1
        end
    end
    local waiting = DiscordGiveaways.waitingCount(getPlayerAccountId(cid))
    if (waiting > 0) then
        doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, string.format(
            "You have %d Discord prize%s waiting: type !claim to get %s on this character.", waiting, waiting == 1 and "" or "s",
            waiting == 1 and "it" or "them"))
    end
    DiscordGiveaways.noticeAtLogin(cid)
end

-- Sends every waiting item prize of an account to one character. Returns the texts sent and how
-- many are still waiting.
function DiscordGiveaways.claimAll(accountId, playerId, name)
    local sent, waiting = JSON.array(), 0
    for _, row in ipairs(waitingRows(accountId)) do
        if (deliver(row, playerId, name)) then
            sent[#sent + 1] = rowText(row)
        else
            waiting = waiting + 1
        end
    end
    return sent, waiting
end

function DiscordGiveaways.waitingCount(accountId)
    return #waitingRows(accountId)
end

-- Handlers --------------------------------------------------------------------------------------

local function handleRules()
    requireEnabled()
    local limits = rules()
    return {minLevel = limits.minLevel, minDays = limits.minDays, maxOrbs = limits.maxOrbs, maxItems = limits.maxItems,
        currency = "Verse Orbs"}
end

local function handlePrize(params)
    requireEnabled()
    return prizeReply(checkPrize(params))
end

local function entryRules(params)
    local defaults = rules()
    local function optional(value, default, name, max)
        if (value == nil) then
            return default
        end
        if (not isInteger(value) or value < 0 or value > max) then
            fail("invalid_params", string.format("%s must be a whole number from 0 to %d", name, max))
        end
        return value
    end
    local linkedBefore = params.linkedBefore
    if (linkedBefore ~= nil and (not isInteger(linkedBefore) or linkedBefore <= 0)) then
        fail("invalid_params", "linkedBefore must be a unix time in seconds")
    end
    return {minLevel = optional(params.minLevel, defaults.minLevel, "minLevel", 1000),
        minDays = optional(params.minDays, defaults.minDays, "minDays", 3650), linkedBefore = linkedBefore}
end

local function handleCheck(params)
    requireEnabled()
    local discordUserId = requireDiscordUserId(params)
    return DiscordGiveaways.check(discordUserId, entryRules(params))
end

local function validGiveawayId(id)
    return type(id) == "string" and #id >= 1 and #id <= 64 and id:match("^[%w%-_:]+$") ~= nil
end

local function storedAward(giveawayId, discordUserId)
    return queryRows(prizeQuery(string.concat("`giveaway_id` = ", db.escapeString(giveawayId), " AND `discord_user_id` = ",
        db.escapeString(discordUserId))), PRIZE_FIELDS)[1]
end

local function awardReply(row, awarded)
    return {awarded = awarded, status = row.status, character = characterName(row.player_id), text = rowText(row)}
end

local function handleAward(params)
    requireEnabled()
    local discordUserId = requireDiscordUserId(params)
    local giveawayId = params.giveawayId
    if (not validGiveawayId(giveawayId)) then
        fail("invalid_params", "giveawayId must be 1-64 letters, digits, -, _ or :")
    end
    local stored = storedAward(giveawayId, discordUserId)
    if (stored) then
        return awardReply(stored, false)
    end
    local prize = checkPrize(params.prize)
    local link = requireLink(discordUserId)
    local title = DiscordBridge.sanitizeText(params.title or "", 100) or ""
    local deliverToMain = params.deliver ~= "hold"

    db.executeQuery(string.concat("INSERT IGNORE INTO `discord_giveaway_prizes` (`giveaway_id`, `discord_user_id`, ",
        "`account_id`, `title`, `kind`, `itemtype`, `amount`, `status`, `created_at`) VALUES (",
        db.escapeString(giveawayId), ", ", db.escapeString(discordUserId), ", ", link.account_id, ", ", db.escapeString(title),
        ", ", db.escapeString(prize.kind), ", ", prize.itemId, ", ", prize.amount, ", 'pending', ", os.time(), ");"))
    local row = storedAward(giveawayId, discordUserId)
    if (not row) then
        -- the unique key on (giveaway, account): this account already won through another Discord user
        fail("already_won", "this game account already won this giveaway")
    end
    if (row.status ~= "pending" or row.kind ~= prize.kind) then
        return awardReply(row, false)
    end

    local giveaway = title ~= "" and string.concat(" (", title, ")") or ""
    if (prize.kind == "orbs") then
        if (not Store.addBalance(link.account_id, prize.amount)) then
            log(LOG_TYPES.ERROR, "DiscordGiveaways - could not add Verse Orbs", row.id, link.account_id, prize.amount)
            fail("internal", "the Verse Orbs could not be deposited")
        end
        db.executeQuery(string.concat("UPDATE `discord_giveaway_prizes` SET `status` = 'paid', `delivered_at` = ", os.time(),
            " WHERE `id` = ", row.id, ";"))
        row.status = "paid"
        notifyAccount(link.account_id, string.concat("You won a Discord giveaway", giveaway, "! ", prize.text,
            prize.amount == 1 and " was" or " were", " added to your Verse Orb balance (spend them in the Store)."))
        return awardReply(row, true)
    end

    if (deliverToMain) then
        local characters = DiscordAccounts.getCharacters(link.account_id)
        local main = characters[1]
        for _, character in ipairs(characters) do
            if (character.id == link.main_player_id) then
                main = character
            end
        end
        -- only to a character in the game: an offline one gets it at login (DiscordGiveaways.onLogin);
        -- writing into an offline trainer's depot from here is not safe
        local online = main and getPlayerByGUID(main.id)
        if (online and isPlayer(online) and deliver(row, main.id, main.name)) then
            return awardReply(storedAward(giveawayId, discordUserId), true)
        end
        if (main) then
            db.executeQuery(string.concat("UPDATE `discord_giveaway_prizes` SET `player_id` = ", main.id, " WHERE `id` = ", row.id, ";"))
            return awardReply(storedAward(giveawayId, discordUserId), true)
        end
    end
    row = storedAward(giveawayId, discordUserId)
    notifyAccount(link.account_id, string.concat("You won a Discord giveaway", giveaway, "! ", rowText(row),
        " is waiting for you: type !claim on the character that should get it."))
    return awardReply(row, true)
end

local function pendingList(accountId)
    local prizes = JSON.array()
    for _, row in ipairs(waitingRows(accountId)) do
        prizes[#prizes + 1] = {id = row.id, giveawayId = row.giveaway_id, title = row.title, text = rowText(row)}
    end
    return prizes
end

local function handlePending(params)
    requireEnabled()
    local link = requireLink(requireDiscordUserId(params))
    return {prizes = pendingList(link.account_id)}
end

local function handleClaim(params)
    requireEnabled()
    local link = requireLink(requireDiscordUserId(params))
    local name = DiscordBridge.sanitizeText(params.character, 30)
    local character
    for _, candidate in ipairs(DiscordAccounts.getCharacters(link.account_id)) do
        if (name and candidate.name:lower() == name:lower()) then
            character = candidate
        end
    end
    if (not character) then
        fail("not_found", "no character by that name on the linked account")
    end
    local online = getPlayerByGUID(character.id)
    if (not (online and isPlayer(online))) then
        -- an offline trainer gets them at login (DiscordGiveaways.onLogin)
        local rows = waitingRows(link.account_id)
        for _, row in ipairs(rows) do
            db.executeQuery(string.concat("UPDATE `discord_giveaway_prizes` SET `player_id` = ", character.id, " WHERE `id` = ", row.id, ";"))
        end
        local texts = JSON.array()
        for _, row in ipairs(rows) do
            texts[#texts + 1] = rowText(row)
        end
        return {character = character.name, delivered = JSON.array(), waiting = 0, atLogin = texts}
    end
    local sent, waiting = DiscordGiveaways.claimAll(link.account_id, character.id, character.name)
    return {character = character.name, delivered = sent, waiting = waiting}
end

-- In-game notices ---------------------------------------------------------------------------

-- The bot's open giveaways: { id, title, prize, kind, endsAt, minLevel }. In a global storage, as the
-- bridge and the login script run in different Lua states. The table keeps only 255 characters of it
-- across a restart (a cut list reads as none), but the bot sends them again ("sync") each time it
-- connects, which a restart makes it do.
local function openGiveaways()
    local raw = getGlobalStorageValue(GLOBAL_STORAGES.DISCORD_GIVEAWAYS)
    local list = type(raw) == "string" and raw:sub(1, 2) == "j;" and JSON.decode(raw:sub(3)) or nil
    local open = {}
    for _, g in ipairs(type(list) == "table" and list or {}) do
        if (type(g) == "table" and type(g.id) == "string" and (tonumber(g.endsAt) or 0) > os.time()) then
            open[#open + 1] = g
        end
    end
    return open
end

local function saveOpen(open)
    local list = JSON.array()
    for _, g in ipairs(open) do
        list[#list + 1] = g
    end
    setGlobalStorageValue(GLOBAL_STORAGES.DISCORD_GIVEAWAYS, "j;" .. JSON.encode(list))
end

local function setOpen(g, isOpen)
    local open = {}
    for _, other in ipairs(openGiveaways()) do
        if (other.id ~= g.id) then
            open[#open + 1] = other
        end
    end
    if (isOpen) then
        open[#open + 1] = g
    end
    saveOpen(open)
end

local function noticesOn()
    return DiscordGiveaways.isEnabled() and config("discordBridgeGiveawayNotices", true) == true
end

local function inviteUrl()
    local url = tostring(config("discordInviteUrl", "https://discord.gg/P88WNBB56E") or "")
    return url ~= "" and url or nil
end

local function timeLeft(seconds)
    seconds = math.max(60, seconds)
    if (seconds >= 2 * DAY) then
        return plural(math.floor(seconds / DAY + 0.5), "day")
    elseif (seconds >= 2 * 3600) then
        return plural(math.floor(seconds / 3600 + 0.5), "hour")
    end
    return plural(math.floor(seconds / 60 + 0.5), "minute")
end

local function readGiveaway(value)
    if (type(value) ~= "table" or not validGiveawayId(value.id)) then
        fail("invalid_params", "giveaway needs an id")
    end
    return {
        id = value.id,
        title = DiscordBridge.sanitizeText(value.title or "", 100) or "",
        prize = DiscordBridge.sanitizeText(value.prize or "", 100) or "a prize",
        kind = value.kind == "drop" and "drop" or "timed",
        endsAt = tonumber(value.endsAt) or os.time(),
        minLevel = tonumber(value.minLevel) or 0,
    }
end

-- What a trainer is told about an open giveaway: what it is, then how to enter, which depends on
-- whether the account is linked (a link made now is too late for this one: the bot only takes
-- accounts linked before a giveaway started).
local function openLines(cid, g, reminder)
    g.endsAt, g.minLevel = tonumber(g.endsAt) or os.time(), tonumber(g.minLevel) or 0
    local left = timeLeft(g.endsAt - os.time())
    local what = g.kind == "drop" and "first come, first served" or ("ends in " .. left)
    local head = reminder
        and string.format("Discord giveaway ending soon: %s (%s), %s left!", g.prize, g.title, left)
        or string.format("Discord giveaway: %s (%s), %s!", g.prize, g.title, what)
    local how
    if (DiscordAccounts.getLinkByAccount(getPlayerAccountId(cid))) then
        how = string.format("Your account is linked: enter in #giveaways on the PokeVerse Discord%s.",
            g.minLevel > 0 and string.format(" (trainers level %d and up)", g.minLevel) or "")
    else
        local url = inviteUrl()
        how = string.concat("Link your account to enter Discord giveaways: ", url and ("join " .. url .. " and ") or "join our Discord and ",
            "type !discord link here.")
    end
    return head, how
end

local function tell(cid, head, how)
    doPlayerSendTextMessage(cid, MESSAGE_EVENT_ADVANCE, head)
    doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, string.concat(head, " ", how or ""))
end

local function tellAll(g, reminder)
    local told = 0
    for _, cid in ipairs(getPlayersOnline()) do
        if (isPlayer(cid)) then
            tell(cid, openLines(cid, g, reminder))
            told = told + 1
        end
    end
    return told
end

-- The winners' trainer names, from the ledger: the character that got the prize, else the main.
local function winnerNames(giveawayId)
    local names = {}
    for _, row in ipairs(queryRows(prizeQuery(string.concat("`giveaway_id` = ", db.escapeString(giveawayId))), PRIZE_FIELDS)) do
        local name = characterName(row.player_id)
        if (not name) then
            local link = DiscordAccounts.getLinkByAccount(row.account_id)
            local characters = DiscordAccounts.getCharacters(row.account_id)
            for _, character in ipairs(characters) do
                if (link and character.id == link.main_player_id) then
                    name = character.name
                end
            end
            name = name or (characters[1] and characters[1].name)
        end
        if (name) then
            names[#names + 1] = name
        end
    end
    return names
end

local function joinNames(names)
    if (#names <= 1) then
        return names[1] or ""
    end
    return table.concat(names, ", ", 1, #names - 1) .. " and " .. names[#names]
end

local function handleAnnounce(params)
    requireEnabled()
    local event = params.event
    if (event == "sync") then
        local open = {}
        for _, value in ipairs(type(params.open) == "table" and params.open or {}) do
            open[#open + 1] = readGiveaway(value)
        end
        saveOpen(open)
        return {told = 0}
    end
    if (event ~= "start" and event ~= "reminder" and event ~= "end" and event ~= "cancel") then
        fail("invalid_params", "event must be start, reminder, end, cancel or sync")
    end
    local g = readGiveaway(params.giveaway)
    if (event == "start" or event == "reminder") then
        setOpen(g, true)
        return {told = noticesOn() and tellAll(g, event == "reminder") or 0}
    end
    setOpen(g, false)
    if (event == "cancel" or not noticesOn()) then
        return {told = 0}
    end
    local names = winnerNames(g.id)
    if (#names == 0) then
        return {told = 0}
    end
    local text = string.format("Congratulations to %s, who won %s in the Discord giveaway (%s)!", joinNames(names), g.prize, g.title)
    local url = inviteUrl()
    local how = string.concat(" Link your account with !discord link", url and (" and join " .. url) or "", " for the next one.")
    local told = 0
    for _, cid in ipairs(getPlayersOnline()) do
        if (isPlayer(cid)) then
            doPlayerSendTextMessage(cid, MESSAGE_EVENT_ADVANCE, text)
            doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE,
                DiscordAccounts.getLinkByAccount(getPlayerAccountId(cid)) and text or (text .. how))
            told = told + 1
        end
    end
    return {told = told, winners = #names}
end

-- At login: the giveaways still open
function DiscordGiveaways.noticeAtLogin(cid)
    if (not noticesOn()) then
        return
    end
    for _, g in ipairs(openGiveaways()) do
        local head, how = openLines(cid, g, false)
        doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, string.concat(head, " ", how))
    end
end

DiscordBridge.registerHandler("giveaway.announce", handleAnnounce)
DiscordBridge.registerHandler("giveaway.rules", handleRules)
DiscordBridge.registerHandler("giveaway.prize", handlePrize)
DiscordBridge.registerHandler("giveaway.check", handleCheck)
DiscordBridge.registerHandler("giveaway.award", handleAward)
-- for other prizes paid through the ledger (111-discordLeaderboards.lua); raises the same errors
DiscordGiveaways.award = handleAward
DiscordBridge.registerHandler("giveaway.pending", handlePending)
DiscordBridge.registerHandler("giveaway.claim", handleClaim)
