-- Leaderboards for the PokeVerse-Discord bot's #leaderboards (posts it keeps up to date) and
-- /leaderboard. Switched by discordBridgeLeaderboards.
--
-- All-time boards come from what the game already keeps: level, the Pokedex, shiny catches,
-- duel wins and the Battle Tower highscores. The weekly boards (catches, shinies, quests) count
-- from Monday 00:00 server time in `discord_leaderboard_weekly` (schemas/pokeverse-extensions.sql),
-- and the top 3 of each are paid when the week is over (leaderboard.payout): prizes go through the
-- giveaway ledger (110-discordGiveaways.lua), so each is paid once; Verse Orbs at most once per
-- account per week, whatever it won.
--
-- Staff and trainers who hide their statistics on their Trainer Card are left off every board.
--   leaderboard.get     {board, discordUserId?} -> the top 10 (and the asker's own place)
--   leaderboard.payout  {} -> the last finished week's winners, paid (repeat calls pay nothing new)

DiscordLeaderboards = {}

local fail = DiscordBridge.fail
local queryRows = DiscordBridge.queryRows

local TOP = 10
local SCAN = 500          -- rows read to find the asker's own place
local WEEK = 7 * 24 * 60 * 60
local MIN_DUELS = 10
local RARE_CANDY, ULTRA_BALL = 14463, 12167

-- The weekly prizes by place: Verse Orbs (once per account and week, see above) and items
DiscordLeaderboards.REWARDS = {
    { orbs = 1, items = { { RARE_CANDY, 2 }, { ULTRA_BALL, 10 } } },
    { items = { { RARE_CANDY, 1 }, { ULTRA_BALL, 5 } } },
    { items = { { ULTRA_BALL, 3 } } },
}

DiscordLeaderboards.BOARDS = {
    { key = "trainers", title = "Top Trainers", unit = "Level" },
    { key = "pokedex", title = "Pokedex", unit = "Species" },
    { key = "shiny", title = "Shiny Hunters", unit = "Shinies" },
    { key = "duels", title = "Duelists", unit = "Wins" },
    { key = "tower", title = "Battle Tower", unit = "Best" },
    { key = "week_catches", title = "Catches this week", unit = "Catches", weekly = "catches" },
    { key = "week_shiny", title = "Shinies this week", unit = "Shinies", weekly = "shiny" },
    { key = "week_quests", title = "Quests this week", unit = "Quests", weekly = "quests" },
}
local BOARD = {}
for _, board in ipairs(DiscordLeaderboards.BOARDS) do
    BOARD[board.key] = board
end

local TOWER_NAMES = {
    [HIGHSCORE_IDS.BATTLE_TOWER_TWENTY] = "Battle Tower Twenty",
    [HIGHSCORE_IDS.BATTLE_TOWER_FIFTEEN] = "Battle Tower Fifteen",
    [HIGHSCORE_IDS.BATTLE_TOWER_TEN] = "Battle Tower Ten",
}

function DiscordLeaderboards.isEnabled()
    local value = getConfigValue("discordBridgeLeaderboards")
    return value == nil or value == true
end

local function worldId()
    return tonumber(getConfigValue("worldId")) or 0
end

-- Monday 00:00 (server time) of the week `time` is in
function DiscordLeaderboards.weekStart(time)
    local d = os.date("*t", time or os.time())
    local back = (d.wday + 5) % 7 -- days since Monday (wday 1 is Sunday)
    return os.time({ year = d.year, month = d.month, day = d.day - back, hour = 0, min = 0, sec = 0 })
end

local function nextWeek(start)
    return DiscordLeaderboards.weekStart(start + WEEK + 12 * 60 * 60) -- noon on the next Monday, safe across DST
end

local function previousWeek(start)
    return DiscordLeaderboards.weekStart(start - 12 * 60 * 60)
end

-- Counting --------------------------------------------------------------------------------------

function DiscordLeaderboards.add(cid, counter, amount)
    if (not isPlayer(cid) or not DiscordLeaderboards.isEnabled()) then
        return
    end
    db.executeQuery(string.concat("INSERT INTO `discord_leaderboard_weekly` (`week`, `board`, `player_id`, `value`, `updated_at`) VALUES (",
        DiscordLeaderboards.weekStart(), ", ", db.escapeString(counter), ", ", getPlayerGUID(cid), ", ", amount or 1, ", ", os.time(),
        ") ON DUPLICATE KEY UPDATE `value` = `value` + ", amount or 1, ", `updated_at` = ", os.time(), ";"))
end

-- every confirmed catch (DiscordBridge.onCatch)
function DiscordLeaderboards.onCatch(cid, name)
    DiscordLeaderboards.add(cid, "catches")
    if (DiscordBridge.isShiny(name)) then
        DiscordLeaderboards.add(cid, "shiny")
        doCreatureSetStorage(cid, playersStorages.lastShiny, name)
    end
end

-- onStatisticChange: quests, daily quests and tasks
function DiscordLeaderboards.onStatistic(cid, statisticId)
    if (statisticId == PLAYER_STATISTIC_IDS.COMPLETE_QUEST or statisticId == PLAYER_STATISTIC_IDS.COMPLETE_DAILY_QUEST
            or statisticId == PLAYER_STATISTIC_IDS.COMPLETE_TASK) then
        DiscordLeaderboards.add(cid, "quests")
    end
end

-- Boards ----------------------------------------------------------------------------------------

local staffGroups = nil
local function shownPlayers(alias)
    if (not staffGroups) then
        local ids = {}
        for id = 1, 20 do
            if (getGroupInfo(id) and DiscordBridge.isHiddenGroup(id)) then
                ids[#ids + 1] = id
            end
        end
        staffGroups = #ids > 0 and table.concat(ids, ", ") or "-1"
    end
    return string.concat("`", alias, "`.`deleted` = 0 AND `", alias, "`.`world_id` = ", worldId(), " AND `", alias,
        "`.`group_id` NOT IN (", staffGroups, ") AND NOT EXISTS (SELECT 1 FROM `player_storage` `priv` WHERE `priv`.`player_id` = `",
        alias, "`.`id` AND `priv`.`key` = ", playersStorages.cardPrivacy, " AND (CAST(`priv`.`value` AS SIGNED) & ",
        TrainerCard.PRIVACY.stats, ") <> 0)")
end

local function storageJoin(alias, key)
    return string.concat(" LEFT JOIN `player_storage` `", alias, "` ON `", alias, "`.`player_id` = `p`.`id` AND `", alias,
        "`.`key` = ", key, " ")
end

local VOCATION_NAMES = {}
for _, v in ipairs(Vocations.LIST) do
    VOCATION_NAMES[v.id] = v.name
end

local FIELDS = { id = "number", name = "string", account_id = "number", value = "number", extra = "string", second = "number" }

-- {id, name, account_id, value, extra, second} best first, at most SCAN rows
local function rows(board, week)
    local base = "SELECT `p`.`id`, `p`.`name`, `p`.`account_id`, "
    local order, query
    if (board.weekly) then
        query = string.concat(base, "`w`.`value` AS `value`, '' AS `extra`, 0 AS `second` FROM `discord_leaderboard_weekly` `w` ",
            "JOIN `players` `p` ON `p`.`id` = `w`.`player_id` WHERE `w`.`week` = ", week, " AND `w`.`board` = ",
            db.escapeString(board.weekly), " AND `w`.`value` > 0 AND ", shownPlayers("p"), " ORDER BY `w`.`value` DESC, `w`.`updated_at` ASC")
    elseif (board.key == "trainers") then
        query = string.concat(base, "`p`.`level` AS `value`, IFNULL(`v`.`value`, '') AS `extra`, 0 AS `second` FROM `players` `p`",
            storageJoin("v", playersStorages.vocation), "WHERE ", shownPlayers("p"), " ORDER BY `p`.`level` DESC, `p`.`experience` DESC")
    elseif (board.key == "pokedex") then
        query = string.concat(base, "CAST(`d`.`value` AS SIGNED) AS `value`, '' AS `extra`, 0 AS `second` FROM `players` `p`",
            storageJoin("d", playersStorages.pokemonsDexeds), "WHERE `d`.`value` IS NOT NULL AND CAST(`d`.`value` AS SIGNED) > 0 AND ",
            shownPlayers("p"), " ORDER BY CAST(`d`.`value` AS SIGNED) DESC, `p`.`level` DESC")
    elseif (board.key == "shiny") then
        query = string.concat(base, "`s`.`value` AS `value`, IFNULL(`l`.`value`, '') AS `extra`, 0 AS `second` FROM `players` `p` ",
            "JOIN `player_statistics` `s` ON `s`.`player_id` = `p`.`id` AND `s`.`key` = ", PLAYER_STATISTIC_IDS.CATCH_SHINY_POKEMON,
            storageJoin("l", playersStorages.lastShiny), "WHERE `s`.`value` > 0 AND ", shownPlayers("p"), " ORDER BY `s`.`value` DESC")
    elseif (board.key == "duels") then
        query = string.concat(base, "`w`.`value` AS `value`, '' AS `extra`, IFNULL(`l`.`value`, 0) AS `second` FROM `players` `p` ",
            "JOIN `player_skills` `w` ON `w`.`player_id` = `p`.`id` AND `w`.`skillid` = ", PLAYER_SKILL_DUEL_WIN,
            " LEFT JOIN `player_skills` `l` ON `l`.`player_id` = `p`.`id` AND `l`.`skillid` = ", PLAYER_SKILL_DUEL_LOSS,
            " WHERE `w`.`value` > 0 AND `w`.`value` + IFNULL(`l`.`value`, 0) >= ", MIN_DUELS, " AND ", shownPlayers("p"),
            " ORDER BY `w`.`value` DESC, IFNULL(`l`.`value`, 0) ASC")
    elseif (board.key == "tower") then
        query = string.concat(base, "`h`.`value` AS `value`, '' AS `extra`, `h`.`score_id` AS `second` FROM `player_highscores` `h` ",
            "JOIN `players` `p` ON `p`.`id` = `h`.`player_id` WHERE `h`.`score_id` IN (", HIGHSCORE_IDS.BATTLE_TOWER_TWENTY, ", ",
            HIGHSCORE_IDS.BATTLE_TOWER_FIFTEEN, ", ", HIGHSCORE_IDS.BATTLE_TOWER_TEN, ") AND `h`.`value` > 0 AND ", shownPlayers("p"),
            " ORDER BY `h`.`value` DESC")
    end
    local list, seen = {}, {}
    for _, row in ipairs(queryRows(string.concat(query, " LIMIT ", SCAN * 3, ";"), FIELDS)) do
        if (not seen[row.id] and #list < SCAN) then -- the tower has a row per tower: a trainer's best counts
            seen[row.id] = true
            list[#list + 1] = row
        end
    end
    return list
end

local function extraText(board, row)
    if (board.key == "trainers") then
        return VOCATION_NAMES[tonumber(row.extra) or 0] or "Trainer"
    elseif (board.key == "pokedex") then
        return string.format("%d%% of %d", math.floor(row.value * 100 / math.max(1, POKEMON_SPECIES)), POKEMON_SPECIES)
    elseif (board.key == "shiny") then
        return (row.extra ~= "" and row.extra ~= "-1") and string.concat("last: ", row.extra) or nil
    elseif (board.key == "duels") then
        return string.format("%d%% won", math.floor(row.value * 100 / math.max(1, row.value + row.second) + 0.5))
    elseif (board.key == "tower") then
        return TOWER_NAMES[row.second]
    end
    return nil
end

local function discordUsers()
    local map = {}
    for _, row in ipairs(queryRows("SELECT `account_id`, `discord_user_id` FROM `discord_account_links`;",
            { account_id = "number", discord_user_id = "string" })) do
        map[row.account_id] = row.discord_user_id
    end
    return map
end

local function entry(board, row, rank, users)
    return { rank = rank, name = row.name, value = row.value, extra = extraText(board, row), discordUserId = users[row.account_id] }
end

-- "1 Verse Orb, 2 rare candy, 10 ultra ball" per place
function DiscordLeaderboards.prizeTexts()
    local texts = JSON.array()
    for _, reward in ipairs(DiscordLeaderboards.REWARDS) do
        local parts = {}
        if ((reward.orbs or 0) > 0) then
            parts[#parts + 1] = reward.orbs == 1 and "1 Verse Orb" or string.format("%d Verse Orbs", reward.orbs)
        end
        for _, item in ipairs(reward.items or {}) do
            parts[#parts + 1] = string.format("%d %s", item[2], getItemNameById(item[1]) or "item")
        end
        texts[#texts + 1] = table.concat(parts, ", ")
    end
    return texts
end

local function requireBoard(key)
    local board = BOARD[key]
    if (not board) then
        fail("invalid_params", "unknown board")
    end
    return board
end

local function handleGet(params)
    if (not DiscordLeaderboards.isEnabled()) then
        fail("disabled", "leaderboards are disabled on this server")
    end
    local board = requireBoard(params.board)
    local week = DiscordLeaderboards.weekStart()
    local list = rows(board, week)
    local users = discordUsers()
    local entries = JSON.array()
    for i = 1, math.min(TOP, #list) do
        entries[#entries + 1] = entry(board, list[i], i, users)
    end
    local answer = { board = board.key, title = board.title, unit = board.unit, entries = entries, total = #list }
    if (board.weekly) then
        answer.weekStart, answer.weekEnd = week, nextWeek(week)
        answer.prizes = DiscordLeaderboards.prizeTexts()
    end
    local asker = type(params.discordUserId) == "string" and DiscordAccounts.getLinkByDiscordUser(params.discordUserId)
    if (asker) then
        for i, row in ipairs(list) do
            if (row.account_id == asker.account_id) then
                answer.you = entry(board, row, i, users)
                if (i > 1) then
                    answer.you.gap = list[i - 1].value - row.value
                end
                break
            end
        end
        answer.you = answer.you or { rank = 0, name = "" }
    end
    return answer
end

-- Weekly prizes ---------------------------------------------------------------------------------

-- The top 3 linked accounts of a weekly board in a finished week (an unlinked trainer's place goes
-- to the next linked one; one place per account), fixed in `discord_leaderboard_winners` the first time
local function winners(board, week)
    local stored = queryRows(string.concat("SELECT `place`, `player_id`, `account_id`, `discord_user_id`, `name`, `value` FROM ",
        "`discord_leaderboard_winners` WHERE `week` = ", week, " AND `board` = ", db.escapeString(board.key), " ORDER BY `place`;"),
        { place = "number", player_id = "number", account_id = "number", discord_user_id = "string", name = "string", value = "number" })
    if (#stored > 0) then
        return stored
    end
    local users, places, accounts = discordUsers(), {}, {}
    for _, row in ipairs(rows(board, week)) do
        if (#places >= #DiscordLeaderboards.REWARDS) then
            break
        end
        local user = users[row.account_id]
        if (user and not accounts[row.account_id]) then
            accounts[row.account_id] = true
            places[#places + 1] = { place = #places + 1, player_id = row.id, account_id = row.account_id, discord_user_id = user,
                name = row.name, value = row.value }
        end
    end
    for _, w in ipairs(places) do
        db.executeQuery(string.concat("INSERT IGNORE INTO `discord_leaderboard_winners` (`week`, `board`, `place`, `player_id`, ",
            "`account_id`, `discord_user_id`, `name`, `value`) VALUES (", week, ", ", db.escapeString(board.key), ", ", w.place, ", ",
            w.player_id, ", ", w.account_id, ", ", db.escapeString(w.discord_user_id), ", ", db.escapeString(w.name), ", ", w.value, ");"))
    end
    return places
end

-- One prize through the giveaway ledger; nil when this account already got it (orbs this week)
local function pay(id, discordUserId, prize, title)
    local ok, result = pcall(DiscordGiveaways.award, { giveawayId = id, discordUserId = discordUserId, prize = prize,
        title = title, deliver = "main" })
    if (ok) then
        return result
    end
    if (type(result) == "table" and (result.code == "already_won" or result.code == "not_linked")) then
        return nil
    end
    error(result, 0)
end

local function handlePayout(params)
    if (not DiscordLeaderboards.isEnabled() or not DiscordGiveaways or not DiscordGiveaways.isEnabled()) then
        fail("disabled", "leaderboards or giveaways are disabled on this server")
    end
    local week = previousWeek(DiscordLeaderboards.weekStart())
    local boards = JSON.array()
    local orbsShown = {} -- the week's one orb prize is listed under the first board that paid it
    for _, board in ipairs(DiscordLeaderboards.BOARDS) do
        if (board.weekly) then
            local list = JSON.array()
            for _, w in ipairs(winners(board, week)) do
                local reward = DiscordLeaderboards.REWARDS[w.place] or {}
                local title = string.format("%s, week of %s (#%d)", board.title, os.date("%b %d", week), w.place)
                local prizes = JSON.array()
                local function add(result)
                    if (result) then
                        prizes[#prizes + 1] = { text = result.text, status = result.status, character = result.character }
                    end
                end
                if ((reward.orbs or 0) > 0 and not orbsShown[w.discord_user_id]) then
                    local result = pay(string.format("lb-%d-orbs", week), w.discord_user_id, { kind = "orbs", amount = reward.orbs }, title)
                    if (result and (result.awarded or result.text)) then
                        orbsShown[w.discord_user_id] = true
                        add(result)
                    end
                end
                for _, item in ipairs(reward.items or {}) do
                    add(pay(string.format("lb-%d-%s-%d", week, board.key, item[1]), w.discord_user_id,
                        { kind = "item", item = item[1], amount = item[2] }, title))
                end
                list[#list + 1] = { place = w.place, name = w.name, value = w.value, discordUserId = w.discord_user_id, prizes = prizes }
            end
            boards[#boards + 1] = { board = board.key, title = board.title, unit = board.unit, winners = list }
        end
    end
    return { weekStart = week, weekEnd = nextWeek(week), boards = boards }
end

DiscordBridge.registerHandler("leaderboard.get", handleGet)
DiscordBridge.registerHandler("leaderboard.payout", handlePayout)
