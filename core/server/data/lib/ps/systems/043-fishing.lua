if (Fishing) then
    return
end

Fishing = {}

-- Constants
local OLD_ROD_ITEMID = 12292
local GOOD_ROD_ITEMID = 12293
local SUPER_ROD_ITEMID = 12294
local CRANE1_ITEMID = 3977
local CRANE2_ITEMID = 3978
local CRANE3_ITEMID = 3979
local CRANE4_ITEMID = 3980

local CRANE_NEXTUSEDATE_ATTR = 2500
local CRANE_USE_DELAY = 20

local RODS = {
    [OLD_ROD_ITEMID] = { delay = 4, requiredSkill = 0, allowMultiple = false, fishingTime = 20 },
    [GOOD_ROD_ITEMID] = { delay = 5, requiredSkill = 30, allowMultiple = false, fishingTime = 30 },
    [SUPER_ROD_ITEMID] = { delay = 5, requiredSkill = 50, allowMultiple = false, fishingTime = 30 },
    [CRANE1_ITEMID] = { delay = 15, requiredSkill = 60, allowMultiple = true, nextUseAttr = CRANE_NEXTUSEDATE_ATTR, nextUseDelay = CRANE_USE_DELAY, anglerOnly = true },
    [CRANE2_ITEMID] = { delay = 15, requiredSkill = 60, allowMultiple = true, nextUseAttr = CRANE_NEXTUSEDATE_ATTR, nextUseDelay = CRANE_USE_DELAY, anglerOnly = true },
    [CRANE3_ITEMID] = { delay = 15, requiredSkill = 60, allowMultiple = true, nextUseAttr = CRANE_NEXTUSEDATE_ATTR, nextUseDelay = CRANE_USE_DELAY, anglerOnly = true },
    [CRANE4_ITEMID] = { delay = 15, requiredSkill = 60, allowMultiple = true, nextUseAttr = CRANE_NEXTUSEDATE_ATTR, nextUseDelay = CRANE_USE_DELAY, anglerOnly = true },
}

--[[
Squirtle, Wartortle, Blastoise
Totodile, Croconaw, Feraligatr
Vaporeon

 ]]

local DROPS = {
    {
        skill = 0,
        minLevel = 1,
        maxLevel = 20,
        rods = {
            OLD_ROD_ITEMID, GOOD_ROD_ITEMID, SUPER_ROD_ITEMID,
            CRANE1_ITEMID, CRANE2_ITEMID, CRANE3_ITEMID, CRANE4_ITEMID
        },
        kantoPokemon = { { name = "Magikarp", maxAmount = 4 } },
        orangeArchipelagoPokemon = { { name = "Marill", maxAmount = 4 } },
        hoennPokemon = { { name = "Lotad", maxAmount = 4 } },
        johtoPokemon = { { name = "Magikarp", maxAmount = 4 } },
        sinnohPokemon = {{ name = "Mantyke", maxAmount = 4 }},
        unovaPokemon = {{ name = "Tympole", maxAmount = 4 }}
    },
    {
        skill = 5,
        minLevel = 5,
        maxLevel = 30,
        rods = {
            OLD_ROD_ITEMID, GOOD_ROD_ITEMID, SUPER_ROD_ITEMID,
            CRANE1_ITEMID, CRANE2_ITEMID, CRANE3_ITEMID, CRANE4_ITEMID
        },
        kantoPokemon = { { name = "Poliwag", maxAmount = 4 } },
        orangeArchipelagoPokemon = { { name = "Wooper", maxAmount = 4 } },
        hoennPokemon = { { name = "Wingull", maxAmount = 4 } },
        johtoPokemon = { { name = "Poliwag", maxAmount = 4 } },
        sinnohPokemon = {{ name = "Wingull", maxAmount = 4 }},
        unovaPokemon = {{ name = "Ducklett", maxAmount = 4 }}
    },
    {
        skill = 10,
        minLevel = 5,
        maxLevel = 30,
        rods = {
            OLD_ROD_ITEMID, GOOD_ROD_ITEMID, SUPER_ROD_ITEMID,
            CRANE1_ITEMID, CRANE2_ITEMID, CRANE3_ITEMID, CRANE4_ITEMID
        },
        kantoPokemon = { { name = "Krabby", maxAmount = 4 } },
        orangeArchipelagoPokemon = { { name = "Chinchou", maxAmount = 4 } },
        hoennPokemon = { { name = "Azurill", maxAmount = 4 } },
        johtoPokemon = { { name = "Krabby", maxAmount = 4 } },
        sinnohPokemon = {{ name = "Barboach", maxAmount = 4 }},
        unovaPokemon = {{ name = "Panpour", maxAmount = 4 }}
    },
    {
        skill = 15,
        minLevel = 5,
        maxLevel = 30,
        rods = {
            OLD_ROD_ITEMID, GOOD_ROD_ITEMID, SUPER_ROD_ITEMID,
            CRANE1_ITEMID, CRANE2_ITEMID, CRANE3_ITEMID, CRANE4_ITEMID
        },
        kantoPokemon = { { name = "Shellder", maxAmount = 4 } },
        orangeArchipelagoPokemon = { { name = "Remoraid", maxAmount = 4 } },
        hoennPokemon = { { name = "Marill", maxAmount = 4 } },
        johtoPokemon = { { name = "Shellder", maxAmount = 4 } },
        sinnohPokemon = {{ name = "Finneon", maxAmount = 4 }},
        unovaPokemon = {{ name = "Tynamo", maxAmount = 4 }}
    },
    {
        skill = 20,
        minLevel = 5,
        maxLevel = 30,
        rods = {
            OLD_ROD_ITEMID, GOOD_ROD_ITEMID, SUPER_ROD_ITEMID,
            CRANE1_ITEMID, CRANE2_ITEMID, CRANE3_ITEMID, CRANE4_ITEMID
        },
        kantoPokemon = { { name = "Horsea", maxAmount = 4 } },
        orangeArchipelagoPokemon = { { name = "Qwilfish", maxAmount = 4 } },
        hoennPokemon = { { name = "Spheal", maxAmount = 4 } },
        johtoPokemon = { { name = "Horsea", maxAmount = 4 } },
        sinnohPokemon = {{ name = "Buizel", maxAmount = 4 }},
        unovaPokemon = {{ name = "Basculin", maxAmount = 4 }}
    },
    {
        skill = 25,
        minLevel = 10,
        maxLevel = 35,
        rods = {
            OLD_ROD_ITEMID, GOOD_ROD_ITEMID, SUPER_ROD_ITEMID,
            CRANE1_ITEMID, CRANE2_ITEMID, CRANE3_ITEMID, CRANE4_ITEMID
        },
        kantoPokemon = { { name = "Goldeen", maxAmount = 4 } },
        orangeArchipelagoPokemon = { { name = "Corsola", maxAmount = 4 } },
        hoennPokemon = { { name = "Barboach", maxAmount = 4 } },
        johtoPokemon = { { name = "Goldeen", maxAmount = 4 } },
        sinnohPokemon = {{ name = "Shellos", maxAmount = 4 }},
        unovaPokemon = {{ name = "Frillish", maxAmount = 4 }}
    },
    {
        skill = 30,
        minLevel = 15,
        maxLevel = 40,
        rods = {
            OLD_ROD_ITEMID, GOOD_ROD_ITEMID, SUPER_ROD_ITEMID,
            CRANE1_ITEMID, CRANE2_ITEMID, CRANE3_ITEMID, CRANE4_ITEMID
        },
        kantoPokemon = { { name = "Tentacool", maxAmount = 4 }, { name = "Psyduck", maxAmount = 4 } },
        orangeArchipelagoPokemon = { { name = "Wooper", maxAmount = 4 } },
        hoennPokemon = { { name = "Surskit", maxAmount = 4 } },
        johtoPokemon = { { name = "Tentacool", maxAmount = 4 }, { name = "Chinchou", maxAmount = 4 } },
        sinnohPokemon = {{ name = "Remoraid", maxAmount = 4 }},
        unovaPokemon = {{ name = "Shellos", maxAmount = 4 }}
    },
    {
        skill = 35,
        minLevel = 15,
        maxLevel = 40,
        rods = {
            OLD_ROD_ITEMID, GOOD_ROD_ITEMID, SUPER_ROD_ITEMID,
            CRANE1_ITEMID, CRANE2_ITEMID, CRANE3_ITEMID, CRANE4_ITEMID
        },
        kantoPokemon = { { name = "Slowpoke", maxAmount = 4 }, { name = "Staryu", maxAmount = 4 }, { name = "Seel", maxAmount = 4 } },
        orangeArchipelagoPokemon = { { name = "Chinchou", maxAmount = 4 } },
        hoennPokemon = { { name = "Carvanha", maxAmount = 4 } },
        johtoPokemon = { { name = "Staryu", maxAmount = 4 }, { name = "Corsola", maxAmount = 4 } },
        sinnohPokemon = {{ name = "Chinchou", maxAmount = 4 }},
        unovaPokemon = {{ name = "Palpitoad", maxAmount = 4 }}
    },
    {
        skill = 40,
        minLevel = 20,
        maxLevel = 45,
        rods = {
            GOOD_ROD_ITEMID, SUPER_ROD_ITEMID,
            CRANE1_ITEMID, CRANE2_ITEMID, CRANE3_ITEMID, CRANE4_ITEMID
        },
        kantoPokemon = { { name = "Poliwhirl", maxAmount = 3 } },
        orangeArchipelagoPokemon = { { name = "Remoraid", maxAmount = 3 }, { name = "Marill", maxAmount = 3 } },
        hoennPokemon = { { name = "Wailmer", maxAmount = 3 }, { name = "Barboach", maxAmount = 3 } },
        johtoPokemon = { { name = "Poliwhirl", maxAmount = 3 }, { name = "Remoraid", maxAmount = 3 } },
        sinnohPokemon = {{ name = "Bibarel", maxAmount = 3 }},
        unovaPokemon = {{ name = "Wailmer", maxAmount = 3 }}
    },
    {
        skill = 45,
        minLevel = 25,
        maxLevel = 50,
        rods = {
            GOOD_ROD_ITEMID, SUPER_ROD_ITEMID,
            CRANE1_ITEMID, CRANE2_ITEMID, CRANE3_ITEMID, CRANE4_ITEMID
        },
        kantoPokemon = { { name = "Seaking", maxAmount = 3 }, { name = "Starmie", maxAmount = 3 } },
        orangeArchipelagoPokemon = { { name = "Corsola", maxAmount = 3 } },
        hoennPokemon = { { name = "Corphish", maxAmount = 3 }, { name = "Clamperl", maxAmount = 3 } },
        johtoPokemon = { { name = "Seaking", maxAmount = 3 }, { name = "Qwilfish", maxAmount = 3 } },
        sinnohPokemon = {{ name = "Lumineon", maxAmount = 3 }},
        unovaPokemon = {{ name = "Jellicent", maxAmount = 3 }}
    },
    {
        skill = 50,
        minLevel = 35,
        maxLevel = 100,
        rods = {
            GOOD_ROD_ITEMID, SUPER_ROD_ITEMID,
            CRANE1_ITEMID, CRANE2_ITEMID, CRANE3_ITEMID, CRANE4_ITEMID
        },
        kantoPokemon = { { name = "Kingler", maxAmount = 2 } },
        orangeArchipelagoPokemon = { { name = "Mantine", maxAmount = 2 }, { name = "Qwilfish", maxAmount = 2 } },
        hoennPokemon = { { name = "Luvdisc", maxAmount = 2 }, { name = "Crawdaunt", maxAmount = 2 }, { name = "Huntail", maxAmount = 2 } },
        johtoPokemon = { { name = "Kingler", maxAmount = 2 }, { name = "Lanturn", maxAmount = 2 } },
        sinnohPokemon = {{ name = "Floatzel", maxAmount = 2 }, { name = "Octillery", maxAmount = 2 }},
        unovaPokemon = {{ name = "Simipour", maxAmount = 2 }, { name = "Eelektrik", maxAmount = 2 }}
    },
    {
        skill = 60,
        minLevel = 45,
        maxLevel = 100,
        rods = {
            GOOD_ROD_ITEMID, SUPER_ROD_ITEMID,
            CRANE1_ITEMID, CRANE2_ITEMID, CRANE3_ITEMID, CRANE4_ITEMID
        },
        kantoPokemon = { { name = "Seadra", maxAmount = 2 } },
        orangeArchipelagoPokemon = { { name = "Lanturn", maxAmount = 2 }, { name = "Quagsire", maxAmount = 2 } },
        hoennPokemon = { { name = "Sharpedo", maxAmount = 2 }, { name = "Whiscash", maxAmount = 2 }, { name = "Feebas", maxAmount = 2 } },
        johtoPokemon = { { name = "Seadra", maxAmount = 2 }, { name = "Dratini", maxAmount = 2 } },
        sinnohPokemon = {{ name = "Gastrodon", maxAmount = 2 }, { name = "Whiscash", maxAmount = 2 }},
        unovaPokemon = {{ name = "Alomomola", maxAmount = 2 }, { name = "Stunfisk", maxAmount = 2 }}
    },
    {
        skill = 70,
        minLevel = 75,
        maxLevel = 100,
        rods = {
            SUPER_ROD_ITEMID,
            CRANE1_ITEMID, CRANE2_ITEMID, CRANE3_ITEMID, CRANE4_ITEMID
        },
        kantoPokemon = { { name = "Cloyster", maxAmount = 1 }, { name = "Dewgong", maxAmount = 2 } },
        orangeArchipelagoPokemon = { { name = "Politoed", maxAmount = 1 } },
        hoennPokemon = { { name = "Gorebyss", maxAmount = 1 }, { name = "Relicanth", maxAmount = 1 } },
        johtoPokemon = { { name = "Tentacruel", maxAmount = 1 } },
        sinnohPokemon = {{ name = "Pelipper", maxAmount = 1 }},
        unovaPokemon = {{ name = "Swanna", maxAmount = 1 }}
    },
    {
        skill = 75,
        minLevel = 75,
        maxLevel = 100,
        rods = {
            SUPER_ROD_ITEMID,
            CRANE1_ITEMID, CRANE2_ITEMID, CRANE3_ITEMID, CRANE4_ITEMID
        },
        kantoPokemon = { { name = "Tentacruel", maxAmount = 1 }, { name = "Lapras", maxAmount = 1 } },
        orangeArchipelagoPokemon = {},
        hoennPokemon = { { name = "Wailord", maxAmount = 1 } },
        johtoPokemon = { { name = "Dragonair", maxAmount = 1 } },
        sinnohPokemon = {{ name = "Mantine", maxAmount = 1 }},
        unovaPokemon = {{ name = "Seismitoad", maxAmount = 1 }}
    },
    {
        skill = 80,
        minLevel = 75,
        maxLevel = 100,
        rods = {
            SUPER_ROD_ITEMID,
            CRANE1_ITEMID, CRANE2_ITEMID, CRANE3_ITEMID, CRANE4_ITEMID
        },
        kantoPokemon = { { name = "Gyarados", maxAmount = 1 } },
        orangeArchipelagoPokemon = { { name = "Octillery", maxAmount = 1 } },
        hoennPokemon = { { name = "Milotic", maxAmount = 1 } },
        johtoPokemon = { { name = "Gyarados", maxAmount = 1 } },
        sinnohPokemon = {},
        unovaPokemon = {{ name = "Eelektross", maxAmount = 1 }}
    },
}

local SHINY_CHANCE = getConfigValue("shinyAppearChance") * 10
local FISHING_FLOAT_ID = 13181

local POKEMON_NUMBER_TO_ACTIVATE_MAX_LEVEL = 7
local MAX_AMOUNT_LEVEL_DIVIDER = 25 -- Prevent a Pokemon with low level summoning more pokemon that he can beat, eg bulba 25 summoning 4 spearows 20

-- Vars

-- Local
local function getPlayerFishinablePokemons(cid, pokemon, rodItemId)
    local r = {}

    local skill = getPlayerSkill(cid, PLAYER_SKILL_FISHING)
    local regionPool = WILD_REGION_POOLS[getPlayerWildRegion(cid)]
    local level = isCreature(pokemon) and getMonsterLevel(pokemon) or 1

    for _, v in pairs(DROPS) do
        if (v.skill <= skill and level >= v.minLevel and table.find(v.rods, rodItemId)) then
            r[#r + 1] = { maxLevel = v.maxLevel, pokemon = v.kantoPokemon }
            if (regionPool) then
                r[#r + 1] = { maxLevel = v.maxLevel, pokemon = v[regionPool] }
            end
        end
    end

    if (#r >= POKEMON_NUMBER_TO_ACTIVATE_MAX_LEVEL) then
        for i = 1, #r - (POKEMON_NUMBER_TO_ACTIVATE_MAX_LEVEL - 1) do
            if (level > r[i].maxLevel) then
                r[i] = nil
            end
        end
    end

    local ret = {}
    for k, v in pairs(r) do
        ret = table_concat(ret, v.pokemon)
    end
    return ret
end

--[[
local function getPlayerFishablePokemons(cid, rodId)
    local playerFishingSkill = getPlayerSkill(cid, SKILL_FISHING)
    local pokemon_by_skill = getPlayerInsideOrangeArchipelago(cid) and POKEMON_BY_SKILL_ORANGE_ARCHIPELAGO
            or POKEMON_BY_SKILL_KANTO
    for i = #pokemon_by_skill, 1, -1 do
        if (RODS[rodId].maxSkill >= pokemon_by_skill[i].skill and
                pokemon_by_skill[i].skill <= playerFishingSkill) then
            return pokemon_by_skill[i].pokemons
        end
    end
end
]]

local function getPlayerFishingFormula(cid, rodId)
    local luck = Vocations.perk(cid, "angler", "fastBiteRank") and Vocations.PERKS.angler.fastBiteLuck or 0
    return (getPlayerSkill(cid, SKILL_FISHING) / 200 + 0.85 * math.random() + luck) * EventCalendar.multiplier("fishing")
end

-- Fishing skill tries for a hooked Pokemon: 1, plus the Angler's bonus as a chance of more
Fishing.getSkillTries = function(cid)
    local bonus = Vocations.perk(cid, "angler", "fishingExp") or 0
    local tries = 1 + math.floor(bonus)
    if (math.random() < bonus - math.floor(bonus)) then
        tries = tries + 1
    end
    return tries
end

local function uniqueNames(list)
    local names, seen = {}, {}
    for _, pokemon in ipairs(list) do
        if (not seen[pokemon.name]) then
            seen[pokemon.name] = true
            names[#names + 1] = pokemon.name
        end
    end
    return names
end

local function doFishing(cid, fromPosition, toPosition, rod, tries, ticksToStart, remaingFishingTicks)
    if (not remaingFishingTicks) then
        remaingFishingTicks = 0
    end

    local removed = false
    if (isPlayer(cid)) then
        local currentPosition = getCreaturePosition(cid)
        if (getDistanceBetween(currentPosition, fromPosition) > 1) then
            doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, "You left your fishing spot and stopped to fish.")
            removed = true

        elseif (ticksToStart <= 0 and (getPlayerFishingFormula(cid, rod) > 1.0 or tries >= 3)) then
            local fishablePokemons = getPlayerFishinablePokemons(cid, getPlayerPokemon(cid), rod)
            local randomFishablePokemon = table.random(fishablePokemons)
            if (EventCalendar.hasFlag("luvdisc") and getRandom(1, 4) == 1) then
                randomFishablePokemon = { name = "Luvdisc", maxAmount = 2 }
            end
            local fishName = randomFishablePokemon.name

            local maxAmount = RODS[rod].allowMultiple and randomFishablePokemon.maxAmount or 1
            if (maxAmount > 1) then
                local pokemon = getPlayerPokemon(cid)
                maxAmount = math.ceil((isCreature(pokemon) and getMonsterLevel(pokemon) or 1) / MAX_AMOUNT_LEVEL_DIVIDER)
            end

            local mastery = getPlayerSkillMastery(cid, PLAYER_SKILL_FISHING)
            local partner = getPlayerPokemon(cid)
            local amount = getSkillMasteryAmount(getRandom(1, maxAmount), mastery,
                isCreature(partner) and getMonsterLevel(partner) or 1, MAX_AMOUNT_LEVEL_DIVIDER)
            local shinyChance = SHINY_CHANCE / getSkillMasteryShinyMultiplier(mastery)
            for i = 1, amount do
                if (getRandom(0, ShinyEvent.chance(shinyChance)) == 0) then
                    local tmp = getMonsterInfo(fishName).shiny
                    if (tmp and isString(tmp) and tmp ~= "") then
                        log(LOG_TYPES.WARNING, "Hooked Shiny", getCreatureName(cid), tmp, SHINY_CHANCE)
                        fishName = tmp
                    end
                    if (isShinyName(fishName)) then
                        log(LOG_TYPES.WARNING, "Hooked Shiny [2]", getCreatureName(cid), tmp, SHINY_CHANCE)
                    end
                end

                local pokemonFished = doSummonCreature(fishName, fromPosition)
                local pos = getClosestFreeTile(pokemonFished, fromPosition)
                if (pos) then
                    doTeleportThing(pokemonFished, pos)
                    doSendMagicEffect(pos, EFFECT_SPLASH)
                    DiscordBridge.onSpawn(pokemonFished, "fishing")
                    doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, string.format(__L(cid, "You hooked %s!"), getMonsterInfo(fishName).description))
                    doSendMagicEffect(currentPosition, EFFECT_EMOTION_EXCLAMATION)
                    addEvent(doRemoveCreature, 3 * 60 * 1000, pokemonFished, true, false) -- remove creature after 3 min, force remove and don't show error
                    setMonsterUniqueTarget(pokemonFished, cid)

                    doPlayerAddStatistic(cid, PLAYER_STATISTIC_IDS.HOOKED_FISH, 1)
                    Vocations.addTrial(cid, "angler", "hook", fishName)
                    doPlayerAddSkillTry(cid, PLAYER_SKILL_FISHING, Fishing.getSkillTries(cid))


                else
                    doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, "There is no free space next to you, please move to a different spot!")
                    doRemoveCreature(pokemonFished)
                end
            end

            if (remaingFishingTicks <= 0) then
                removed = true
            else
                ticksToStart = RODS[rod].delay
                tries = 0
            end
        end

        if (not removed) then
            doSendMagicEffect(currentPosition, EFFECT_EMOTION_THREE_POINTS)
            doCreatureSetLookDirection(cid, getDirectionTo(fromPosition, toPosition, true))
            addEvent(doFishing, 2000, cid, fromPosition, toPosition, rod, tries + 1, ticksToStart - 2, remaingFishingTicks - 2)
        end

    else
        removed = true
    end

    if (removed) then
        local item = getTileItemById(toPosition, FISHING_FLOAT_ID)
        if (isItem(item)) then
            doRemoveItem(item.uid)
            doSendMagicEffect(toPosition, EFFECT_WATER_PULSE)
        end
        if (isCreature(cid)) then
            setFishingStatus(cid, false)
            doRemoveCondition(cid, CONDITION_OUTFIT, CONDITION_SUBID.OUTFITS.FISHING)
            doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, "You stopped fishing.")
        end
    end
end

-- Global

-- The Angler's fishing map (rank 4): what bites in each region, by fishing skill, marked when the
-- trainer's skill already reaches it
local REGIONS = { { key = "kantoPokemon", name = "Kanto" }, { key = "orangeArchipelagoPokemon", name = "Orange Islands" },
                  { key = "hoennPokemon", name = "Hoenn" }, { key = "johtoPokemon", name = "Johto" },
                  { key = "sinnohPokemon", name = "Sinnoh" }, { key = "unovaPokemon", name = "Unova" } }

Fishing.sendGuide = function(cid)
    if (not Vocations.perk(cid, "angler", "mapRank")) then
        doPlayerSendCancel(cid, string.format(__L(cid, "The fishing map is for Anglers from rank %d."),
            Vocations.PERKS.angler.mapRank))
        return false
    end
    local skill = getPlayerSkill(cid, PLAYER_SKILL_FISHING)
    doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, string.format(__L(cid, "Fishing map (your fishing skill: %d, * = you can hook it now):"), skill))
    for _, region in ipairs(REGIONS) do
        local parts = {}
        for _, drop in ipairs(DROPS) do
            local names = {}
            for _, pokemon in ipairs(drop[region.key]) do
                names[#names + 1] = pokemon.name
            end
            if (#names > 0) then
                parts[#parts + 1] = string.format("%s%d: %s", drop.skill <= skill and "*" or "", drop.skill, table.concat(names, ", "))
            end
        end
        doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, region.name .. ": " .. table.concat(parts, "; ") .. ".")
    end
    return true
end

-- The Angler's Fishing Guide window (client game_fishing) on EXTENDED_IDS.FISHING:
--   server -> client  {type = "status", enabled, rank, guideRank}
--                     {type = "guide", rank, title, skill, progress, region, regions = {{key, name}, ...},
--                      tiers = {{skill, minLevel, maxLevel, rods, pools = {region key = {names}}}, ...},
--                      pokemon = {name = {number, types, caught, defeated}}, rods = {{name, client, skill, anglerOnly}, ...}}
--   client -> server  {action = "hello"}, {action = "open"}
-- The Kanto pool bites everywhere; the Orange Archipelago and Hoenn pools bite on top of it there.
-- A tier's levels are the trainer's own Pokemon's: from minLevel, and past maxLevel the low tiers
-- drop out once POKEMON_NUMBER_TO_ACTIVATE_MAX_LEVEL tiers are open.
local REGION_KEYS = { kantoPokemon = "kanto", orangeArchipelagoPokemon = "orange", hoennPokemon = "hoenn",
                      johtoPokemon = "johto", sinnohPokemon = "sinnoh", unovaPokemon = "unova" }
local ROD_NAMES = { [OLD_ROD_ITEMID] = "Old Rod", [GOOD_ROD_ITEMID] = "Good Rod", [SUPER_ROD_ITEMID] = "Super Rod",
                    [CRANE1_ITEMID] = "Cranes", [CRANE2_ITEMID] = "Cranes", [CRANE3_ITEMID] = "Cranes", [CRANE4_ITEMID] = "Cranes" }
local ROD_ORDER = { OLD_ROD_ITEMID, GOOD_ROD_ITEMID, SUPER_ROD_ITEMID, CRANE1_ITEMID }

local function sendFishing(cid, data)
    doSendPlayerExtendedOpcode(cid, EXTENDED_IDS.FISHING, JSON.encode(data))
end

local function currentRegion(cid)
    return getPlayerWildRegion(cid)
end

local function skillProgress(cid, skill)
    local needed = getPlayerRequiredSkillTries(cid, PLAYER_SKILL_FISHING, skill + 1)
    local tries = getPlayerSkillTries(cid, PLAYER_SKILL_FISHING)
    if (not needed or not tries or needed <= 0) then
        return 0
    end
    return math.max(0, math.min(1, tries / needed))
end

local function pokemonInfo(cid, name)
    local types = {}
    for _, id in ipairs(getPokemonTypes(nil, name) or {}) do
        if (ELEMENT_NAMES[id]) then
            types[#types + 1] = ELEMENT_NAMES[id]:lower()
        end
    end
    local knowledge = Pokepedia.getKnowledge(cid, name)
    return { number = getPokemonNumberByName(name) or 0, types = JSON.array(types),
             caught = knowledge and knowledge.catches or 0, defeated = knowledge and knowledge.kills or 0 }
end

Fishing.guideState = function(cid)
    local rank = Vocations.is(cid, "angler") and Vocations.getRank(cid) or 0
    return { type = "status", enabled = rank > 0, rank = rank, guideRank = Vocations.PERKS.angler.mapRank }
end

Fishing.sendStatus = function(cid)
    if (isPlayer(cid)) then
        sendFishing(cid, Fishing.guideState(cid))
    end
end

Fishing.guideData = function(cid)
    local skill = getPlayerSkill(cid, PLAYER_SKILL_FISHING)
    local tiers, pokemon = {}, {}
    for _, drop in ipairs(DROPS) do
        local rods, seen = {}, {}
        for _, rod in ipairs(drop.rods) do
            local name = ROD_NAMES[rod]
            if (name and not seen[name]) then
                seen[name] = true
                rods[#rods + 1] = name
            end
        end
        local pools = {}
        for field, key in pairs(REGION_KEYS) do
            local names = uniqueNames(drop[field])
            for _, name in ipairs(names) do
                pokemon[name] = pokemon[name] or pokemonInfo(cid, name)
            end
            pools[key] = JSON.array(names)
        end
        tiers[#tiers + 1] = { skill = drop.skill, minLevel = drop.minLevel, maxLevel = drop.maxLevel,
                              rods = JSON.array(rods), pools = pools }
    end
    local rods = {}
    for _, id in ipairs(ROD_ORDER) do
        local info = getItemInfo(id)
        rods[#rods + 1] = { name = ROD_NAMES[id], client = info and info.clientId or 0, skill = RODS[id].requiredSkill,
                            anglerOnly = RODS[id].anglerOnly or nil }
    end
    local regions = {}
    for _, region in ipairs(REGIONS) do
        regions[#regions + 1] = { key = REGION_KEYS[region.key], name = __L(cid, region.name) }
    end
    local rank = Vocations.getRank(cid)
    return { type = "guide", rank = rank, title = __L(cid, Vocations.getTitle(cid) or ""), skill = skill,
             progress = skillProgress(cid, skill), region = currentRegion(cid), regions = regions,
             tiers = JSON.array(tiers), pokemon = pokemon, rods = rods, cranesRank = Vocations.PERKS.angler.cranesRank,
             top = POKEMON_NUMBER_TO_ACTIVATE_MAX_LEVEL }
end

-- The guide window in the PokeVerse client, the text map in other clients
Fishing.openGuide = function(cid)
    if (not Vocations.perk(cid, "angler", "mapRank")) then
        local text = string.format(__L(cid, "The fishing guide is for Anglers from rank %d."), Vocations.PERKS.angler.mapRank)
        doPlayerSendCancel(cid, text)
        return false
    end
    if (not getPlayerUsingOtClient(cid)) then
        return Fishing.sendGuide(cid)
    end
    sendFishing(cid, Fishing.guideData(cid))
    return true
end

Fishing.onClientMessage = function(cid, buffer)
    local ok, data = pcall(JSON.decode, buffer)
    if (not ok or type(data) ~= "table") then
        return
    end
    local action = tostring(data.action or "")
    if (action == "open") then
        Fishing.openGuide(cid)
    elseif (action == "hello") then
        Fishing.sendStatus(cid)
    end
end

Fishing.onFishing = function(cid, item, fromPosition, itemEx, toPosition)
    if (not isInArray(WATER_IDS, itemEx.itemid) or getSafariZone(cid) or getPlayerMounted(cid) or
            isBiking(cid) or getPlayerFrontierIsland(cid) or getPlayerPvpArena(cid) or
            getTileInfo(toPosition).things > 1) then
        doPlayerSendDefaultCancel(cid, RETURNVALUE_NOTPOSSIBLE)

    elseif (isFishing(cid)) then
        doPlayerSendCancel(cid, "You're already fishing.")

    elseif (getTilePzInfo(getCreaturePosition(cid))) then
        doPlayerSendCancel(cid, "You can't fish while you're in a protection zone.")

    elseif (RODS[item.itemid].anglerOnly and not Vocations.perk(cid, "angler", "cranesRank")) then
        doPlayerSendCancel(cid, string.format(__L(cid, "Only Anglers from rank %d can use cranes."), Vocations.PERKS.angler.cranesRank))

    elseif (getPlayerSkill(cid, SKILL_FISHING) < RODS[item.itemid].requiredSkill) then
        doPlayerSendCancel(cid, string.format(__L(cid, "You need at least skill %s to use this fishing rod."), RODS[item.itemid].requiredSkill))

    elseif (getCreatureCondition(cid, CONDITION_EXHAUST, CONDITION_SUBID.EXHAUST.FISHING)) then
        doPlayerSendCancel(cid, "Your fishing is blocked, please try again in a few seconds.")

    else
        if (RODS[item.itemid].nextUseAttr) then
            local next = getItemAttribute(item.uid, RODS[item.itemid].nextUseAttr)
            if (next and next > getCurrentTimeInSeconds()) then
                doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE,
                    string.format(__L(cid, "This rod will be able to use again in %s."), table.concat(string.timediff((next - getCurrentTimeInSeconds()), cid))))
                return true
            end
        end

        local pokemon = getPlayerPokemon(cid)
        if (isCreature(pokemon) and getTilePzInfo(getCreaturePosition(pokemon))) then
            doPlayerSendCancel(cid, "You can't fish while your pokemon is inside a protection zone.")
            return true
        end

        local playerPosition = getCreaturePosition(cid)
        if (getDistanceBetween(playerPosition, toPosition) > 4) then
            doPlayerSendDefaultCancel(cid, RETURNVALUE_TOOFARAWAY)

        else
            doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, "You are fishing now.")
            if (Vocations.perk(cid, "angler", "spotInfoRank")) then
                local names = uniqueNames(getPlayerFishinablePokemons(cid, getPlayerPokemon(cid), item.itemid))
                doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, string.format(__L(cid, "Angler: can bite here: %s."),
                    #names > 0 and table.concat(names, ", ") or __L(cid, "nothing")))
            end
            local delay = RODS[item.itemid].delay
            if (Vocations.perk(cid, "angler", "fastBiteRank")) then
                delay = math.ceil(delay * Vocations.PERKS.angler.fastBiteDelay)
            end
            setFishingStatus(cid, true)
            doCreateItem(FISHING_FLOAT_ID, 1, toPosition)
            doSendDistanceShoot(playerPosition, toPosition, PROJECTILE_GRAVEL)
            doSendMagicEffect(toPosition, EFFECT_WATER_PULSE)
            Sounds.around(toPosition, { { "fishing_plop", 250 } })
            addEvent(doFishing, 1000, cid, playerPosition, toPosition, item.itemid, 0, delay - 1, RODS[item.itemid].fishingTime)

            local outfit = getCreatureOutfit(cid)
            outfit.lookType = getPlayerSex(cid) == PLAYERSEX_FEMALE and 1227 or 1228
            doSetCreatureOutfit(cid, outfit, -1, CONDITION_SUBID.OUTFITS.FISHING)
            doCreatureSetLookDirection(cid, getDirectionTo(playerPosition, toPosition, true))

            if (RODS[item.itemid].nextUseAttr) then
                doItemSetAttribute(item.uid, RODS[item.itemid].nextUseAttr, getCurrentTimeInSeconds() + RODS[item.itemid].nextUseDelay)
            end
        end
    end
    return true
end