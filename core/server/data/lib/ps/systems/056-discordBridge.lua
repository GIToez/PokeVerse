-- Discord bridge: game-side hooks and read-only request handlers for the
-- PokeVerse-Discord companion bot. Transport, authentication and queuing are in
-- src/discordbridge.cpp; the protocol is documented in docs/discord-bridge.md.
--
-- Rules for this file:
--  * Never let a bridge failure break gameplay: every hook is wrapped in pcall and
--    does nothing when the bridge is disabled.
--  * Request handlers here are read-only. They never modify players, items or the database.
--    Account linking (061-discordAccounts.lua) registers its own handlers and only writes
--    the `discord_account_links` table.

DiscordBridge = {}

local CONFIG = {
    -- Public channel relayed to Discord (data/XML/channels.xml, needs talkEvent="1").
    chatChannelId = 7, -- Global EN
    chatSpeakClass = TALKTYPE_CHANNEL_Y,
    chatAuthorPrefix = "[Discord] ",
    chatAuthorMaxLength = 24,
    chatTextMaxLength = 255, -- Game client limit for a single message.
    -- Staff rooms (same talkEvent). tutors = Counselor (Tutor+), gamemasters = Staff (Gamemaster+).
    staffChannels = {tutors = 4, gamemasters = 2},

    -- The game data has no legendary flag. This list is the audited set of legendary
    -- species defined in data/lib/ps/config/pokemon (plus their boss/quest variants);
    -- "Shiny <name>" variants are matched automatically.
    legendary = {
        "Articuno", "Zapdos", "Moltres", "Mewtwo", "Mew",
        "Raikou", "Entei", "Suicune", "Lugia", "Ho-Oh", "Celebi",
        "Regirock", "Regice", "Registeel", "Latias", "Latios",
        "Kyogre", "Groudon", "Rayquaza", "Jirachi", "Deoxys",
        "Uxie", "Mesprit", "Azelf", "Dialga", "Palkia", "Heatran", "Regigigas", "Giratina", "Cresselia", "Phione", "Manaphy", "Darkrai", "Shaymin", "Arceus",
        "Victini", "Cobalion", "Terrakion", "Virizion", "Tornadus", "Thundurus", "Reshiram", "Zekrom", "Landorus", "Kyurem", "Keldeo", "Meloetta", "Genesect", "Xerneas", "Yveltal", "Zygarde", "Diancie", "Hoopa", "Volcanion", "Type Null", "Silvally", "Tapu Koko", "Tapu Lele", "Tapu Bulu", "Tapu Fini", "Cosmog", "Cosmoem", "Solgaleo", "Lunala", "Necrozma", "Magearna", "Marshadow", "Zeraora", "Meltan", "Melmetal", "Zacian", "Zamazenta", "Eternatus", "Kubfu", "Urshifu", "Regieleki", "Regidrago", "Glastrier", "Spectrier", "Calyrex", "Enamorus", "Chi-Yu", "Koraidon", "Munkidori", "Fezandipiti", "Ogerpon", "Terapagos", "Pecharunt",
        "Boss Articuno", "Frozen Boss Articuno", "Boss Zapdos", "Boss Moltres", "Final Mewtwo",
    },

    -- Script-created legendary/shiny spawns (quest bosses with phases, arenas) are
    -- reported at most once per species within this many seconds.
    scriptSpawnCooldown = 300,

    -- Trainers in a group with access >= this value are staff: /trainer shows them with their staff
    -- group (`staff`) and never says whether they are online; other lookups leave them out.
    hiddenTrainerMinAccess = 1,

    -- A wild Pokemon caught at this level or higher goes to Discord as a rare catch.
    notableCatchLevel = 80,
    trainerAchievementNames = 5,

    -- Highest town id scanned when looking for the nearest town of a spawn.
    maxTownId = 100,

    maxRequestsPerDrain = 50,
    searchLimit = 25,
}

-- CONFIG.legendary plus every wild legendary species. WildLegendaries loads after this file,
-- so the list is built on first use.
local legendaryNames, LEGENDARY

local function legendaryList()
    if (legendaryNames and WildLegendaries) then
        return legendaryNames
    end
    local names, seen = {}, {}
    local function add(name)
        local key = string.lower(name)
        if (not seen[key]) then
            seen[key] = true
            names[#names + 1] = name
        end
    end
    for _, name in ipairs(CONFIG.legendary) do
        add(name)
    end
    for _, species in ipairs(WildLegendaries and WildLegendaries.SPECIES or {}) do
        add(species.name)
    end
    legendaryNames, LEGENDARY = names, seen
    return names
end

local SHINY_PREFIX = "shiny "

local function stripShiny(name)
    if (string.lower(string.sub(name, 1, #SHINY_PREFIX)) == SHINY_PREFIX) then
        return string.sub(name, #SHINY_PREFIX + 1)
    end
    return name
end

function DiscordBridge.isLegendary(name)
    legendaryList()
    return name ~= nil and LEGENDARY[string.lower(stripShiny(name))] == true
end

function DiscordBridge.isShiny(name)
    return name ~= nil and isShinyName(name) ~= nil
end

function DiscordBridge.getConfig()
    return CONFIG
end

function DiscordBridge.isEnabled()
    local info = getDiscordBridgeInfo and getDiscordBridgeInfo()
    return info ~= nil and info.enabled == true
end

-- Queues an event for the bot. Returns false when the bridge is disabled.
function DiscordBridge.emit(event)
    if (not DiscordBridge.isEnabled()) then
        return false
    end

    local ok, payload = pcall(JSON.encode, event)
    if (not ok) then
        log(LOG_TYPES.ERROR, "DiscordBridge.emit - can't encode event", event.kind, payload)
        return false
    end
    return doDiscordBridgeEmit(payload)
end

local function safeCall(name, fn, ...)
    local ok, err = pcall(fn, ...)
    if (not ok) then
        log(LOG_TYPES.ERROR, "DiscordBridge." .. name .. " failed", err)
    end
end

-- Towns -----------------------------------------------------------------------

local towns = nil

local function getTowns()
    if (not towns) then
        towns = {}
        for id = 1, CONFIG.maxTownId do
            local name = getTownName(id)
            if (name) then
                local pos = getTownTemplePosition(id)
                if (pos) then
                    towns[#towns + 1] = {id = id, name = name, pos = pos}
                end
            end
        end
    end
    return towns
end

-- Nearest town temple on the same floor, by tile distance; nil if none.
local function getNearestTown(pos)
    local best, bestDistance = nil, nil
    for _, town in ipairs(getTowns()) do
        if (town.pos.z == pos.z or (pos.z <= 7 and town.pos.z <= 7)) then
            local distance = math.max(math.abs(town.pos.x - pos.x), math.abs(town.pos.y - pos.y))
            if (not bestDistance or distance < bestDistance) then
                best, bestDistance = town, distance
            end
        end
    end
    return best, bestDistance
end

-- Chat: game -> Discord ---------------------------------------------------------

local function staffChatEnabled()
    local info = getDiscordBridgeInfo and getDiscordBridgeInfo()
    return info ~= nil and info.staffChat == true
end

local function staffRoomOf(channelId)
    for room, id in pairs(CONFIG.staffChannels) do
        if (id == channelId) then
            return room
        end
    end
    return nil
end

local function onChat(cid, channelId, message)
    if (not isPlayer(cid)) then
        return
    end

    local room = staffRoomOf(channelId)
    if (room) then
        if (staffChatEnabled()) then
            DiscordBridge.emit({
                kind = "staff_chat",
                scope = "admin",
                room = room,
                channelId = channelId,
                author = getCreatureName(cid),
                level = getPlayerLevel(cid),
                text = message,
            })
        end
        return
    end

    if (channelId ~= CONFIG.chatChannelId) then
        return
    end

    DiscordBridge.emit({
        kind = "chat",
        channelId = channelId,
        author = getCreatureName(cid),
        level = getPlayerLevel(cid),
        text = message,
    })
end

function DiscordBridge.onTalkChannel(cid, channelId, message)
    safeCall("onTalkChannel", onChat, cid, channelId, message)
end

-- Catches ---------------------------------------------------------------------

-- Called only after a catch is confirmed: the ball was created and the caught
-- Pokemon was registered for the player.
-- info = {name, level, sex, ball, ballUid, extraPoints, safari}
-- Only notable catches go to Discord, whatever catch mode the bot is set to: shiny and legendary
-- ones, and the rare ones (`rare`, with the `reason`): named Pokemon (Surfing Pikachu, the TMNT
-- Blastoise, Christmas Pikachu, Santa Blissey, ...), starters, pseudo-legendaries, fossils and wild Pokemon at level
-- CONFIG.notableCatchLevel and up. The bot's rare_only mode posts them all, shiny_legendary_only
-- only the first two.
local function lineSet(text)
    local set = {}
    for name in text:gmatch("[^,]+") do
        set[name:gsub("^%s+", ""):gsub("%s+$", ""):lower()] = true
    end
    return set
end

DiscordBridge.NOTABLE_SPECIES = {
    starter = lineSet([[Bulbasaur, Ivysaur, Venusaur, Charmander, Charmeleon, Charizard, Squirtle, Wartortle,
        Blastoise, Chikorita, Bayleef, Meganium, Cyndaquil, Quilava, Typhlosion, Totodile, Croconaw, Feraligatr,
        Treecko, Grovyle, Sceptile, Torchic, Combusken, Blaziken, Mudkip, Marshtomp, Swampert, Turtwig, Grotle,
        Torterra, Chimchar, Monferno, Infernape, Piplup, Prinplup, Empoleon, Snivy, Servine, Serperior, Tepig,
        Pignite, Emboar, Oshawott, Dewott, Samurott, Chespin, Quilladin, Chesnaught, Fennekin, Braixen, Delphox,
        Froakie, Frogadier, Greninja, Rowlet, Dartrix, Decidueye, Litten, Torracat, Incineroar, Popplio, Brionne,
        Primarina, Grookey, Thwackey, Rillaboom, Scorbunny, Raboot, Cinderace, Sobble, Drizzile, Inteleon]]),
    pseudo = lineSet([[Dratini, Dragonair, Dragonite, Larvitar, Pupitar, Tyranitar, Bagon, Shelgon, Salamence,
        Beldum, Metang, Metagross, Gible, Gabite, Garchomp, Deino, Zweilous, Hydreigon, Goomy, Sliggoo, Goodra,
        Jangmo-o, Hakamo-o, Kommo-o, Dreepy, Drakloak, Dragapult]]),
    fossil = lineSet([[Omanyte, Omastar, Kabuto, Kabutops, Aerodactyl, Lileep, Cradily, Anorith, Armaldo, Cranidos,
        Rampardos, Shieldon, Bastiodon, Tirtouga, Carracosta, Archen, Archeops, Tyrunt, Tyrantrum, Amaura, Aurorus,
        Dracozolt, Arctozolt, Dracovish, Arctovish]]),
}

local speciesSet = nil

-- A named Pokemon: a species with a name of its own in front (Surfing Pikachu, Leonardo Blastoise,
-- Christmas Pikachu, Santa Blissey, Easter Bulbasaur), not a species whose name has two words
-- (Mr. Mime, Tapu Koko, Iron Moth)
function DiscordBridge.isNamedPokemon(base)
    if (not speciesSet) then
        speciesSet = {}
        for _, species in ipairs(pokemonNamesWithoutShiny or {}) do
            speciesSet[species] = true
        end
    end
    local first, last = base:match("^(.+) (%S+)$")
    return first ~= nil and speciesSet[last] == true
end

-- Why a catch is rare ("named", "starter", "pseudo", "fossil", "level"), or nil
function DiscordBridge.rareCatchReason(name, level)
    local base = stripShiny(name)
    if (DiscordBridge.isNamedPokemon(base)) then
        return "named"
    end
    for _, reason in ipairs({ "starter", "pseudo", "fossil" }) do
        if (DiscordBridge.NOTABLE_SPECIES[reason][base:lower()]) then
            return reason
        end
    end
    if ((tonumber(level) or 0) >= CONFIG.notableCatchLevel) then
        return "level"
    end
    return nil
end

function DiscordBridge.announcesCatch(name, level)
    return DiscordBridge.isShiny(name) or DiscordBridge.isLegendary(name) or
        DiscordBridge.rareCatchReason(name, level) ~= nil
end

local function onCatch(cid, info)
    if (not isPlayer(cid) or not info.ballUid or not DiscordBridge.announcesCatch(info.name, info.level)) then
        return
    end
    local reason = DiscordBridge.rareCatchReason(info.name, info.level)

    DiscordBridge.emit({
        kind = "catch",
        trainer = getCreatureName(cid),
        species = info.name,
        baseSpecies = stripShiny(info.name),
        dexNumber = getPokemonNumberByName(stripShiny(info.name)),
        level = info.level,
        sex = info.sex,
        shiny = DiscordBridge.isShiny(info.name),
        legendary = DiscordBridge.isLegendary(info.name),
        rare = reason ~= nil,
        reason = reason,
        extraPoints = tonumber(info.extraPoints) or 0,
        ball = info.ball,
        safari = info.safari == true,
    })
end

function DiscordBridge.onCatch(cid, info)
    if (DiscordLeaderboards) then
        safeCall("leaderboards onCatch", DiscordLeaderboards.onCatch, cid, info.name)
    end
    if (DiscordBridge.isEnabled()) then
        safeCall("onCatch", onCatch, cid, info)
    end
end

-- Spawns ----------------------------------------------------------------------

local lastScriptSpawn = {}

local function onSpawn(cid, source)
    if (not isMonster(cid) or (WildLegendaries and WildLegendaries.creating)) then
        return -- wild legendaries send their own "legendary" events
    end

    local master = getCreatureMaster(cid)
    if (master and master ~= cid and master ~= 0) then
        return -- Not wild (summon/player Pokemon).
    end

    local name = getCreatureName(cid)
    local shiny = DiscordBridge.isShiny(name)
    local legendary = DiscordBridge.isLegendary(name)
    if (not shiny and not legendary) then
        return
    end

    local base = stripShiny(name)
    if (source ~= "spawn") then
        local now = os.time()
        local key = string.lower(name)
        if (lastScriptSpawn[key] and now - lastScriptSpawn[key] < CONFIG.scriptSpawnCooldown) then
            return
        end
        lastScriptSpawn[key] = now
    end

    local pos = getCreaturePosition(cid)
    local town = getNearestTown(pos)
    local state = getGameState()

    DiscordBridge.emit({
        kind = "spawn",
        species = name,
        baseSpecies = base,
        dexNumber = getPokemonNumberByName(base),
        level = getMonsterLevel and getMonsterLevel(cid) or nil,
        shiny = shiny,
        legendary = legendary,
        source = source,
        startup = (state == GAMESTATE_STARTUP or state == GAMESTATE_INIT),
        creatureId = cid,
        position = {x = pos.x, y = pos.y, z = pos.z},
        nearestTown = town and town.name or nil,
    })
end

-- source: "spawn" (map spawn system/raids), "script", "fishing", "headbutt".
function DiscordBridge.onSpawn(cid, source)
    if (DiscordBridge.isEnabled()) then
        safeCall("onSpawn", onSpawn, cid, source or "script")
    end
end

-- Wild legendaries (078-wildLegendaries.lua): one encounterId per encounter, so the bot can keep
-- one thread per encounter. event = "spawn", "sighting", "flee", "end" (reason "defeated",
-- "fled", "staff", "restart", "vanished"), "caught", "woke" and "revealed"; "set" (members, one
-- encounter each), "clash" and "calm" (encounterId and otherEncounterId); "sign" and "reward" have
-- no encounter. docs/discord-bridge.md has the fields.
local function onLegendary(event)
    event.kind = "legendary"
    if (event.species) then
        event.dexNumber = event.dexNumber or getPokemonNumberByName(event.species)
    end
    for _, member in ipairs(event.members or {}) do
        member.dexNumber = member.dexNumber or getPokemonNumberByName(member.species)
        if (member.position) then
            member.position = {x = member.position.x, y = member.position.y, z = member.position.z}
        end
    end
    if (event.position) then
        local town = getNearestTown(event.position)
        event.position = {x = event.position.x, y = event.position.y, z = event.position.z}
        event.nearestTown = town and town.name or nil
    end
    DiscordBridge.emit(event)
end

function DiscordBridge.emitLegendary(event)
    if (DiscordBridge.isEnabled()) then
        safeCall("emitLegendary", onLegendary, event)
    end
end

-- Announcements ---------------------------------------------------------------

function DiscordBridge.onBroadcast(source, author, text)
    safeCall("onBroadcast", DiscordBridge.emit, {kind = "broadcast", source = source, author = author, text = text})
end

-- Every server-wide announcement but the tips (Announcements.toDiscord).
function DiscordBridge.onAnnouncement(a)
    safeCall("onAnnouncement", DiscordBridge.emit, {kind = "announcement", category = a.category, title = a.title,
        text = a.text, full = a.full, source = a.source, author = a.author, ping = a.ping, calendar = a.calendar})
end

function DiscordBridge.onRestartWarning(reason, minutes, shutdown)
    safeCall("onRestartWarning", DiscordBridge.emit,
        {kind = "restart_warning", reason = reason, minutes = minutes, shutdown = shutdown == true})
end

-- Requests (bot -> game) --------------------------------------------------------

local RequestError = {}

local function fail(code, message)
    error(setmetatable({code = code, message = message}, RequestError), 0)
end

local function sanitizeText(text, maxLength)
    if (type(text) ~= "string") then
        return ""
    end
    text = text:gsub("[%c]", " "):gsub("%s+", " ")
    text = text:gsub("^%s+", ""):gsub("%s+$", "")
    if (#text > maxLength) then
        text = text:sub(1, maxLength)
    end
    return text
end

local function handleChatSend(params)
    local author = sanitizeText(params.author, CONFIG.chatAuthorMaxLength)
    local text = sanitizeText(params.text, CONFIG.chatTextMaxLength)
    if (author == "" or text == "") then
        fail("invalid_params", "author and text are required")
    end

    local delivered = 0
    local users = getChannelUsers(CONFIG.chatChannelId)
    if (type(users) == "table") then
        for _, uid in ipairs(users) do
            if (isPlayer(uid) and doPlayerSendChannelMessage(uid, CONFIG.chatAuthorPrefix .. author, text,
                    CONFIG.chatSpeakClass, CONFIG.chatChannelId)) then
                delivered = delivered + 1
            end
        end
    end
    return {delivered = delivered, text = text}
end

local function handleChatStaff(params)
    if (not staffChatEnabled()) then
        fail("unsupported", "staff chat is disabled on this server")
    end

    -- Room name only; never accept a channel id from the bot.
    local channelId = type(params.room) == "string" and CONFIG.staffChannels[params.room] or nil
    if (not channelId) then
        fail("invalid_params", "invalid staff room")
    end

    local author = sanitizeText(params.author, CONFIG.chatAuthorMaxLength)
    local text = sanitizeText(params.text, CONFIG.chatTextMaxLength)
    if (author == "" or text == "") then
        fail("invalid_params", "author and text are required")
    end

    local delivered = 0
    local users = getChannelUsers(channelId)
    if (type(users) == "table") then
        for _, uid in ipairs(users) do
            if (isPlayer(uid) and doPlayerSendChannelMessage(uid, CONFIG.chatAuthorPrefix .. author, text,
                    CONFIG.chatSpeakClass, channelId)) then
                delivered = delivered + 1
            end
        end
    end
    return {delivered = delivered, text = text}
end

local function validPlayerName(name)
    return type(name) == "string" and #name >= 2 and #name <= 30 and name:match("^[%a][%a '%-]*$") ~= nil
end

-- db.storeQuery gives nothing both for no rows and for a database that is down. Before
-- answering "nothing found" (a Discord user not linked, a trainer not found...), check the
-- database answers at all, so an outage is an error the bot retries, never a "not linked".
local function requireDatabase()
    local resultId = db.storeQuery("SELECT 1 AS `ok`;")
    if (not resultId) then
        fail("database_unavailable", "the game database is not answering")
    end
    result.free(resultId)
end

local function queryNumber(query, field)
    local resultId = db.storeQuery(query)
    if (not resultId) then
        requireDatabase()
        return nil
    end
    local value = result.getDataInt(resultId, field)
    result.free(resultId)
    return value
end

local function queryRows(query, fields)
    local rows = {}
    local resultId = db.storeQuery(query)
    if (not resultId) then
        requireDatabase()
        return rows
    end
    repeat
        local row = {}
        for field, kind in pairs(fields) do
            if (kind == "string") then
                row[field] = result.getDataString(resultId, field)
            elseif (kind == "long") then
                row[field] = result.getDataLong(resultId, field)
            else
                row[field] = result.getDataInt(resultId, field)
            end
        end
        rows[#rows + 1] = row
    until not result.next(resultId)
    result.free(resultId)
    return rows
end

-- Duel results are stored as skill levels: the skill starts at level 0 and each win/loss
-- advances the matching skill by exactly one level (src/partyduel.cpp).
local function duelCount(skillLevel)
    return math.max(0, tonumber(skillLevel) or 0)
end

local function isHiddenGroup(groupId)
    local group = getGroupInfo(groupId)
    return group and tonumber(group.access) and tonumber(group.access) >= CONFIG.hiddenTrainerMinAccess
end

local function handleTrainerLookup(params)
    local name = sanitizeText(params.name, 30)
    if (not validPlayerName(name)) then
        fail("invalid_params", "invalid trainer name")
    end

    local rows = queryRows(string.concat(
        "SELECT `p`.`id`, `p`.`name`, `p`.`level`, `p`.`vocation`, `p`.`group_id`, `p`.`lastlogin`, ",
        "IFNULL(`g`.`name`, '') AS `guild` FROM `players` `p` ",
        "LEFT JOIN `guild_ranks` `r` ON `r`.`id` = `p`.`rank_id` ",
        "LEFT JOIN `guilds` `g` ON `g`.`id` = `r`.`guild_id` ",
        "WHERE `p`.`name` = ", db.escapeString(name), " AND `p`.`deleted` = 0 AND `p`.`world_id` = ",
        tonumber(getConfigValue("worldId")) or 0, " LIMIT 1;"),
        {id = "number", name = "string", level = "number", vocation = "number", group_id = "number",
            lastlogin = "number", guild = "string"})

    local row = rows[1]
    if (not row) then
        return {found = false}
    end
    local staff = isHiddenGroup(row.group_id)

    local guid = row.id
    local trainer = {
        found = true,
        name = row.name,
        level = row.level,
        vocation = getVocationInfo(row.vocation) and getVocationInfo(row.vocation).name or nil,
        guild = row.guild ~= "" and row.guild or nil,
        online = false,
    }

    local cid = getPlayerByName(row.name)
    local function statistic(key)
        return queryNumber(string.concat("SELECT `value` FROM `player_statistics` WHERE `player_id` = ", guid,
            " AND `key` = ", key, " LIMIT 1;"), "value") or 0
    end

    if (staff) then
        local group = getGroupInfo(row.group_id)
        -- "God", "Gamemaster" (the engine may give the name in lower case)
        trainer.staff = (group and group.name or "staff"):gsub("(%a)([%w']*)", function(a, b) return a:upper() .. b end)
    end
    if (cid and isPlayer(cid)) then
        trainer.online = not staff -- staff may be on duty unseen
        trainer.level = getPlayerLevel(cid)
        trainer.vocation = getVocationInfo(getPlayerVocation(cid)).name
        local guild = getPlayerGuildName(cid)
        trainer.guild = (guild and guild ~= "") and guild or nil
        trainer.caught = getPlayerCaughts(cid)
        trainer.uniqueCaught = math.max(0, tonumber(getCreatureStorage(cid, playersStorages.individualCaughts)) or 0)
        trainer.duelWins = duelCount(getPlayerSkillLevel(cid, PLAYER_SKILL_DUEL_WIN))
        trainer.duelLosses = duelCount(getPlayerSkillLevel(cid, PLAYER_SKILL_DUEL_LOSS))
    else
        local function storage(key)
            local resultId = db.storeQuery(string.concat("SELECT `value` FROM `player_storage` WHERE `player_id` = ",
                guid, " AND `key` = ", key, " LIMIT 1;"))
            if (not resultId) then
                return 0
            end
            local value = tonumber(result.getDataString(resultId, "value")) or 0
            result.free(resultId)
            return math.max(0, value)
        end
        local function skill(skillId)
            return queryNumber(string.concat("SELECT `value` FROM `player_skills` WHERE `player_id` = ", guid,
                " AND `skillid` = ", skillId, " LIMIT 1;"), "value") or 0
        end
        trainer.caught = storage(playersStorages.caughts)
        trainer.uniqueCaught = storage(playersStorages.individualCaughts)
        trainer.duelWins = duelCount(skill(PLAYER_SKILL_DUEL_WIN))
        trainer.duelLosses = duelCount(skill(PLAYER_SKILL_DUEL_LOSS))
    end

    trainer.shinyCaught = statistic(PLAYER_STATISTIC_IDS.CATCH_SHINY_POKEMON)
    trainer.playersDefeated = statistic(PLAYER_STATISTIC_IDS.DEFEAT_PLAYER)
    trainer.tournamentsWon = statistic(PLAYER_STATISTIC_IDS.WIN_TOURNAMENT)

    local achievements = queryRows(string.concat("SELECT `key` FROM `player_achievements` WHERE `player_id` = ", guid,
        " ORDER BY `key` DESC;"), {key = "number"})
    local totalAchievements = 0
    for _ in pairs(ACHIEVEMENT_IDS) do
        totalAchievements = totalAchievements + 1
    end
    local names = JSON.array()
    for _, a in ipairs(achievements) do
        if (#names >= CONFIG.trainerAchievementNames) then
            break
        end
        local achievementName = getAchievementBaseName(a.key)
        if (achievementName and not getAchievementSecret(a.key)) then
            names[#names + 1] = achievementName
        end
    end
    trainer.achievements = {earned = #achievements, total = totalAchievements, recent = names}

    -- players.vocation is the engine's ("Trainer" or a mastery); the vocation trainers choose is the card's
    local card = TrainerCard.lookup(guid, trainer.online and cid or nil)
    if (trainer.vocation and trainer.vocation ~= "Trainer") then
        trainer.mastery = trainer.vocation
    end
    trainer.vocation = card.vocation and card.vocation.name or "Trainer"
    trainer.card = card
    return trainer
end

local function elementNames(types)
    local out = JSON.array()
    for _, element in ipairs(types or {}) do
        if (ELEMENT_NAMES[element]) then
            out[#out + 1] = ELEMENT_NAMES[element]
        end
    end
    return out
end

local POKEMON_NAME_INDEX = nil

local function getPokemonNameIndex()
    if (not POKEMON_NAME_INDEX) then
        POKEMON_NAME_INDEX = {}
        for _, name in ipairs(pokemonsNames) do
            POKEMON_NAME_INDEX[string.lower(name)] = name
        end
    end
    return POKEMON_NAME_INDEX
end

local function evolutionChain(name)
    local root, guard = name, 0
    while (getPokemonPreEvolution(root) and guard < 10) do
        root = getPokemonPreEvolution(root)
        guard = guard + 1
    end

    local chain = JSON.array()
    local function walk(current, depth)
        if (depth > 10) then
            return
        end
        local definition = getPokemonDefinition(current)
        for _, evolution in ipairs(definition and definition.evolutions or {}) do
            chain[#chain + 1] = {from = current, to = evolution.name, level = evolution.requiredLevel,
                items = (evolution.requiredItems and #evolution.requiredItems > 0) and true or nil}
            walk(evolution.name, depth + 1)
        end
    end
    walk(root, 0)
    return chain
end

local function handlePokemonLookup(params)
    if (type(params.name) ~= "string" or #params.name > 40) then
        fail("invalid_params", "invalid pokemon name")
    end

    local name = getPokemonNameIndex()[string.lower(sanitizeText(params.name, 40))]
    local definition = name and getPokemonDefinition(name)
    if (not definition) then
        return {found = false}
    end

    local base = stripShiny(name)
    local info = getMonsterInfo(name, false)

    local moves = JSON.array()
    local skills = definition.skills or {}
    for i = 1, #skills, 2 do
        moves[#moves + 1] = {name = skills[i], level = skills[i + 1]}
    end

    local special = JSON.array()
    for _, ability in ipairs(definition.specialAbilities or {}) do
        local abilityName = getPokemonSpecialAbilityName(ability)
        if (abilityName and abilityName ~= "") then
            special[#special + 1] = abilityName
        end
    end

    local abilities = JSON.array()
    for _, ability in ipairs(definition.abilities or {}) do
        abilities[#abilities + 1] = ability
    end

    return {
        found = true,
        name = name,
        baseSpecies = base,
        dexNumber = getPokemonNumberByName(base),
        generation = getPokemonGenerationByName(name),
        types = elementNames(definition.pTypes),
        stats = {attack = definition.atk, defense = definition.def, specialAttack = definition.spAtk,
            specialDefense = definition.spDef, health = info and info.healthMax or nil, energy = definition.energy},
        description = definition.description,
        evolutions = evolutionChain(name),
        moves = moves,
        abilities = abilities,
        specialAbilities = special,
        shiny = DiscordBridge.isShiny(name),
        legendary = DiscordBridge.isLegendary(name),
        catchable = info and info.catchable or false,
        shinyVariant = info and info.shiny ~= "" and info.shiny or nil,
    }
end

local function handlePokemonSearch(params)
    local query = string.lower(sanitizeText(params.query, 40))
    local limit = math.min(tonumber(params.limit) or CONFIG.searchLimit, CONFIG.searchLimit)
    local prefix, contains = JSON.array(), JSON.array()
    for _, name in ipairs(pokemonsNames) do
        local lower = string.lower(name)
        if (query == "" or lower:sub(1, #query) == query) then
            prefix[#prefix + 1] = name
        elseif (lower:find(query, 1, true)) then
            contains[#contains + 1] = name
        end
    end

    local out = JSON.array()
    for _, list in ipairs({prefix, contains}) do
        for _, name in ipairs(list) do
            if (#out >= limit) then
                return {names = out}
            end
            out[#out + 1] = name
        end
    end
    return {names = out}
end

local GAME_STATE_NAMES = {
    [GAMESTATE_STARTUP] = "startup", [GAMESTATE_INIT] = "init", [GAMESTATE_NORMAL] = "normal",
    [GAMESTATE_MAINTAIN] = "maintain", [GAMESTATE_CLOSED] = "closed", [GAMESTATE_CLOSING] = "closing",
    [GAMESTATE_SHUTDOWN] = "shutdown",
}

function DiscordBridge.serverStatus()
    local info = getDiscordBridgeInfo()
    local status = {
        serverName = getConfigValue("serverName"),
        state = GAME_STATE_NAMES[getGameState()] or "unknown",
        playersOnline = #getPlayersOnline(),
        maxPlayers = tonumber(getConfigValue("maxPlayers")),
        uptime = getWorldUpTime(),
        bootId = info.bootId,
    }
    local at, reason = ServerRestart.next()
    if (at) then
        status.restart = { at = at, reason = reason }
    end
    return status
end

local function handleServerStatus()
    return DiscordBridge.serverStatus()
end

local function handleBridgeConfig()
    local legendary = JSON.array()
    for _, name in ipairs(legendaryList()) do
        legendary[#legendary + 1] = name
    end
    return {
        chatChannelId = CONFIG.chatChannelId,
        chatAuthorPrefix = CONFIG.chatAuthorPrefix,
        chatTextMaxLength = CONFIG.chatTextMaxLength,
        chatAuthorMaxLength = CONFIG.chatAuthorMaxLength,
        legendary = legendary,
    }
end

local HANDLERS = {
    ["chat.send"] = handleChatSend,
    ["chat.staff"] = handleChatStaff,
    ["trainer.lookup"] = handleTrainerLookup,
    ["pokemon.lookup"] = handlePokemonLookup,
    ["pokemon.search"] = handlePokemonSearch,
    ["server.status"] = handleServerStatus,
    ["bridge.config"] = handleBridgeConfig,
}

-- For other bridge modules (061-discordAccounts.lua).
function DiscordBridge.registerHandler(method, handler)
    HANDLERS[method] = handler
end

DiscordBridge.fail = fail
DiscordBridge.sanitizeText = sanitizeText
DiscordBridge.queryRows = queryRows
DiscordBridge.queryNumber = queryNumber
DiscordBridge.isHiddenGroup = isHiddenGroup
DiscordBridge.safeCall = safeCall

local function respond(requestId, ok, payload)
    local message = {type = "response", requestId = requestId, ok = ok}
    if (ok) then
        message.result = payload
    else
        message.error = payload
    end

    local encoded, json = pcall(JSON.encode, message)
    if (not encoded) then
        json = JSON.encode({type = "response", requestId = requestId, ok = false,
            error = {code = "internal", message = "can't encode response"}})
    end
    doDiscordBridgeSend(json)
end

function DiscordBridge.handleMessage(raw)
    local message, err = JSON.decode(raw)
    if (type(message) ~= "table" or message.type ~= "request") then
        log(LOG_TYPES.WARNING, "DiscordBridge - ignored message", err or (type(message) == "table" and message.type))
        return
    end

    local requestId = message.requestId
    if (type(requestId) ~= "string" or #requestId == 0 or #requestId > 64) then
        return
    end

    local handler = HANDLERS[message.method]
    if (not handler) then
        respond(requestId, false, {code = "unknown_method", message = "unknown method"})
        return
    end

    local params = type(message.params) == "table" and message.params or {}
    local ok, resultOrError = pcall(handler, params)
    if (ok) then
        respond(requestId, true, resultOrError)
    elseif (getmetatable(resultOrError) == RequestError) then
        respond(requestId, false, {code = resultOrError.code, message = resultOrError.message})
    else
        log(LOG_TYPES.ERROR, "DiscordBridge - request failed", message.method, resultOrError)
        respond(requestId, false, {code = "internal", message = "internal error"})
    end
end

-- Called from the "discordbridge" globalevent whenever messages arrive.
function DiscordBridge.processIncoming()
    for _, raw in ipairs(getDiscordBridgeMessages(CONFIG.maxRequestsPerDrain)) do
        safeCall("handleMessage", DiscordBridge.handleMessage, raw)
    end
end
