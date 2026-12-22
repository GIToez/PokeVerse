if (ChristmasEvent) then
    return
end

ChristmasEvent = {}

local SPECIAL_POKEMON = {
    ["Pikachu"] = "Christmas Pikachu",
    ["Squirtle"] = "Christmas Squirtle",
    ["Charmander"] = "Christmas Charmander",
    ["Bulbasaur"] = "Christmas Bulbasaur",
    ["Abra"] = "Christmas Abra",
    ["Caterpie"] = "Christmas Caterpie",
    ["Diglett"] = "Christmas Diglett",
    ["Ekans"] = "Christmas Ekans",
    ["Gastly"] = "Christmas Gastly",
    ["Geodude"] = "Christmas Geodude",
    ["Grimer"] = "Christmas Grimer",
    ["Machop"] = "Christmas Machop",
    ["Meowth"] = "Christmas Meowth",
    ["Pidgey"] = "Christmas Pidgey",
    ["Rattata"] = "Christmas Rattata",
    ["Sandshrew"] = "Christmas Sandshrew",
    ["Spearow"] = "Christmas Spearow",
    ["Weedle"] = "Christmas Weedle",
    ["Aipom"] = "Christmas Aipom",
    ["Chikorita"] = "Christmas Chikorita",
    ["Clefairy"] = "Christmas Clefairy",
    ["Cubone"] = "Christmas Cubone",
    ["Ditto"] = "Christmas Ditto",
    ["Eevee"] = "Christmas Eevee",
    ["Elekid"] = "Christmas Elekid",
    ["Golbat"] = "Christmas Golbat",
    ["Hitmontop"] = "Christmas Hitmontop",
    ["Jigglypuff"] = "Christmas Jigglypuff",
    ["Jynx"] = "Christmas Jynx",
    ["Ledyba"] = "Christmas Ledyba",
    ["Mantine"] = "Christmas Mantine",
    ["Psyduck"] = "Christmas Psyduck",
    ["Seel"] = "Christmas Seel",
    ["Teddiursa"] = "Christmas Teddiursa",
    ["Togepi"] = "Christmas Togepi",
    ["Totodile"] = "Christmas Totodile",
    ["Wooper"] = "Christmas Wooper",
    ["Blissey"] = "Santa Blissey",
    ["Snorlax"] = "Santa Snorlax",
}
local SPECIAL_POKEMON_CHANCE = 10

ChristmasEvent.DAMAGE_MINIMUM_RATIO = 0.5
ChristmasEvent.DROP_CHANCE = 20000 -- 20%
ChristmasEvent.PRESENT_ITEMIDS = {14639, 14640}

ChristmasEvent.onSpawn = function(cid)
    if (ChristmasEvent.noSwap) then -- set while a test spawns the very Pokemon it means to
        return false
    end
    local special = SPECIAL_POKEMON[getCreatureName(cid)]
    if (special and getRandom(1, SPECIAL_POKEMON_CHANCE) <= 1) then
        if (type(special) == "table") then
            special = special[getRandom(1, #special)]
        end
        local r = doCreateMonster(special, getCreaturePosition(cid), false)
        if (not isBoolean(r)) then
            addEvent(doRemoveCreature, 1000, cid)
            setMonsterSpecialAbility(r, getPokemonRandomSpecialAbility(getCreatureName(r)))
            doSendMagicEffect(getCreaturePosition(r), EFFECT_TELEPORT_DOWN)
            return true
        end
    end

    return false
end

ChristmasEvent.onPlayerKill = function(cid, target, lastHit)
    if (not isPokemonName(getCreatureName(target)) or
            getCreatureDamageRatioByMaster(target, cid) < ChristmasEvent.DAMAGE_MINIMUM_RATIO) then
        return
    end

    if (getRandom(RANDOM_CHANCE_MIN, RANDOM_CHANCE_MAX) <= ChristmasEvent.DROP_CHANCE * (getMonsterLevel(target) / 100)) then
        doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, "You have found a christmas present.")
        doPlayerSafeAddItem(cid, table.random(ChristmasEvent.PRESENT_ITEMIDS), 1, true, true)
    end
end
---------------------------------------------------------------------------------------------------
-- Santa Claus in every town while Christmas runs
---------------------------------------------------------------------------------------------------

-- npc/Santa Claus.xml: Christmas Tokens (from the raids' Rocket Bots, Stantler and Team Rocket) and
-- Token Boxes (from presents and the Grinch invasion) for christmas gifts
ChristmasEvent.NPC = "Santa Claus"
ChristmasEvent.NPC_NEAR = 2 -- tiles from the town's temple spot, at least
ChristmasEvent.NPC_FAR = 10
ChristmasEvent.NPC_DELAY = 100 -- ms between towns, so the search is spread out

local santaSpots = {}

-- A clear tile near the temple, off the decorations, the doorways and the tiles next to them (the same
-- every time, so a restart or the next sync finds the Santa it placed)
function ChristmasEvent.getSantaSpot(zone)
    if (santaSpots[zone.id] ~= nil) then
        return santaSpots[zone.id] or nil
    end
    -- worked out from the map with the town's layout (scripts/build_holidays.py): searching here reads
    -- hundreds of tiles in one call, and a script call slows down with every tile it has read
    local layout = Decorations.getLayout(zone)
    if (layout and layout.santa) then
        santaSpots[zone.id] = layout.santa
        return layout.santa
    end
    local deco = Decorations.busyTiles(zone)
    local center, best = zone.pos, nil
    for distance = ChristmasEvent.NPC_NEAR, ChristmasEvent.NPC_FAR do
        for dx = -distance, distance do
            for dy = -distance, distance do
                if (not best and math.max(math.abs(dx), math.abs(dy)) == distance) then
                    local pos = { x = center.x + dx, y = center.y + dy, z = center.z }
                    local free = true
                    for _, spot in ipairs(deco) do
                        if (math.max(math.abs(spot.x - pos.x), math.abs(spot.y - pos.y)) <= 1) then
                            free = false
                            break
                        end
                    end
                    if (free and Decorations.isSpot(pos, 1)) then
                        best = pos
                    end
                end
            end
        end
        if (best) then
            break
        end
    end
    santaSpots[zone.id] = best or false
    return best
end

local santaShown = nil
local santaPlaced = {}

function ChristmasEvent.syncNpcs()
    local active = EventCalendar.isActive("christmas") ~= nil
    if (santaShown == active) then
        return
    end
    santaShown = active
    for i, zone in ipairs(Weather.getZones()) do
        addEvent(function()
            if (santaShown ~= active) then
                return
            end
            local placed = santaPlaced[zone.id]
            if (placed and not (isCreature(placed) and getCreatureName(placed) == ChristmasEvent.NPC)) then
                placed = nil
            end
            if (not active) then
                local pos = santaSpots[zone.id]
                local npc = placed or (pos and getNpcAtPosition(pos, ChristmasEvent.NPC))
                if (npc) then
                    doRemoveCreature(npc)
                end
                santaPlaced[zone.id] = nil
            elseif (not zone.none) then
                local pos = ChristmasEvent.getSantaSpot(zone)
                if (pos) then
                    local npc = placed or getNpcAtPosition(pos, ChristmasEvent.NPC)
                    if (not npc) then
                        local cid = doCreateNpc(ChristmasEvent.NPC, pos, false, 1)
                        npc = type(cid) == "number" and cid or nil
                    end
                    santaPlaced[zone.id] = npc
                end
            end
        end, i * ChristmasEvent.NPC_DELAY)
    end
end

---------------------------------------------------------------------------------------------------
-- The North Pole: the Grinch invasion's island (off the edge of the map, no road leads there)
---------------------------------------------------------------------------------------------------

-- While Christmas runs Aldabonero stands in the Union Room (every Pokemon Center leads there) and
-- sends players to the island; his twin on the island sends them back. When Christmas ends both go
-- and anyone left on the island is sent back to the Union Room.
ChristmasEvent.NORTH_POLE = {
    npc = "Aldabonero",
    union = { x = 4726, y = 137, z = 7 },     -- in the Union Room hall, by the east snowman
    island = { x = 5418, y = 388, z = 7 },    -- by Santa's tree
    arrival = { x = 5421, y = 392, z = 7 },   -- where the Grinch drops the presents (raids/scripts/christmasGrinchInvasion.lua)
    back = { x = 4721, y = 138, z = 7 },      -- the Union Room emblem
    area = { center = { x = 5420, y = 390, z = 7 }, rangeX = 40, rangeY = 40 },
}

function ChristmasEvent.isOnNorthPole(pos)
    local area = ChristmasEvent.NORTH_POLE.area
    return pos.z == area.center.z and math.abs(pos.x - area.center.x) <= area.rangeX
        and math.abs(pos.y - area.center.y) <= area.rangeY
end

local function sendTo(cid, pos, text)
    doTeleportThing(cid, pos, false)
    doSendMagicEffect(pos, EFFECT_TELEPORT)
    if (text) then
        doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, text)
    end
end

-- Aldabonero's travel (npc/scripts/event_aldabonero.lua)
function ChristmasEvent.toNorthPole(cid)
    sendTo(cid, ChristmasEvent.NORTH_POLE.arrival, "Welcome to the North Pole! When the Grinch comes for the presents, grab them before he does. Talk to Aldabonero to go back.")
end

function ChristmasEvent.fromNorthPole(cid)
    sendTo(cid, ChristmasEvent.NORTH_POLE.back)
end

-- The Christmas quests' NPCs, out only while Christmas runs: Detective Jenny at the North Pole and
-- caught in the trap in the Grinch's hideout under Cerulean, Rundolph (Santa's Stantler, who takes
-- trainers to the Kanto cities to deliver presents) by Santa's sleigh, and the Grinch in the
-- second copy of his hideout, where trainers bring him Martha May's presents after beating him.
ChristmasEvent.QUEST_NPCS = {
    { name = "Detective Jenny", pos = { x = 5423, y = 383, z = 7 } },
    { name = "Detective Jenny", pos = { x = 3898, y = 329, z = 10 } },
    { name = "Rundolph", pos = { x = 5433, y = 388, z = 7 } },
    { name = "Grinch", pos = { x = 3927, y = 385, z = 10 } },
}
-- where reading the Grinch's letter brings him out (grinchLetter.lua): he goes when Christmas ends
ChristmasEvent.LETTER_GRINCH = { x = 3930, y = 327, z = 10 }
-- every NPC that is only out at Christmas (the quest log puts their quests under Events)
ChristmasEvent.NPCS = { "Santa Claus", "Aldabonero", "Detective Jenny", "Rundolph", "Grinch" }

local northPoleShown = nil

function ChristmasEvent.syncNorthPole()
    local active = EventCalendar.isActive("christmas") ~= nil
    if (northPoleShown == active) then
        return
    end
    northPoleShown = active
    local pole = ChristmasEvent.NORTH_POLE
    local list = { { name = pole.npc, pos = pole.union }, { name = pole.npc, pos = pole.island } }
    for _, entry in ipairs(ChristmasEvent.QUEST_NPCS) do
        list[#list + 1] = entry
    end
    for _, entry in ipairs(list) do
        local npc = getNpcAtPosition(entry.pos, entry.name)
        if (active and not npc) then
            doCreateNpc(entry.name, entry.pos, false, 1)
        elseif (not active and npc) then
            doRemoveCreature(npc)
        end
    end
    if (not active) then
        -- the Grinch that reading his letter brings out in the first hideout (grinchLetter.lua)
        local grinch = getNpcAtPosition(ChristmasEvent.LETTER_GRINCH, "Grinch")
        if (grinch) then
            doRemoveCreature(grinch)
        end
        local area = pole.area
        for _, creature in ipairs(getSpectators(area.center, area.rangeX, area.rangeY) or {}) do
            if (isPlayer(creature)) then
                sendTo(creature, pole.back, "Christmas is over: the North Pole is closed until next year.")
            end
        end
    end
end
