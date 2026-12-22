-- The NPCs of Easter and the Summer Festival, out only while their holiday runs, in the Union Room
-- hall (every Pokemon Center leads there) with the other holidays' NPCs (Aldabonero at Christmas,
-- Timothy Kelvin, Murray Aaron and Logan at the Anniversary). Their old spots were on the old map.
--
-- Easter also brings back the Easter Rabbit Shadows the Easter Rabbit's quests ask for, deep in
-- Mt. Moon. HolidayNpcs.onThink() runs every second (EventCalendar.onThink).

if (HolidayNpcs) then
    return
end

HolidayNpcs = {}

HolidayNpcs.LIST = {
    easter = {
        { name = "Snap", pos = { x = 4714, y = 147, z = 7 } },          -- starts the Easter quests
        { name = "Easter Rabbit", pos = { x = 4716, y = 147, z = 7 } },
        { name = "Ralp", pos = { x = 4718, y = 147, z = 7 } },          -- Golden Easter Egg shop, colored eggs
    },
    summer = {
        { name = "Walter John", pos = { x = 4726, y = 147, z = 7 } },   -- Fragments of The Chosen One
    },
}

-- every NPC above (the quest log puts their quests under Events)
HolidayNpcs.NPCS = {}
for _, list in pairs(HolidayNpcs.LIST) do
    for _, entry in ipairs(list) do
        HolidayNpcs.NPCS[#HolidayNpcs.NPCS + 1] = entry.name
    end
end

HolidayNpcs.SHADOW = {
    name = "Easter Rabbit Shadow",
    alive = 5,         -- kept out at once while Easter runs
    every = 60,        -- seconds between checks
    spots = {          -- Mt. Moon's deepest floor, with the Rhydons and Golems
        { x = 3537, y = 211, z = 11 }, { x = 3546, y = 215, z = 11 }, { x = 3571, y = 221, z = 11 },
        { x = 3550, y = 223, z = 11 }, { x = 3564, y = 227, z = 11 }, { x = 3555, y = 229, z = 11 },
        { x = 3539, y = 235, z = 11 }, { x = 3554, y = 245, z = 11 }, { x = 3544, y = 250, z = 11 },
    },
}

local shown = {}
local shadows = {}
local nextShadowCheck = 0

local function isActive(id)
    return EventCalendar.isActive(id) ~= nil
end

function HolidayNpcs.sync(force)
    for id, list in pairs(HolidayNpcs.LIST) do
        local active = isActive(id)
        if (force or shown[id] ~= active) then
            shown[id] = active
            for _, entry in ipairs(list) do
                local npc = getNpcAtPosition(entry.pos, entry.name)
                if (active and not npc) then
                    doCreateNpc(entry.name, entry.pos, false, 1)
                elseif (not active and npc) then
                    doRemoveCreature(npc)
                end
            end
        end
    end
end

-- Keeps SHADOW.alive shadows in Mt. Moon while Easter runs, and takes them away when it ends
function HolidayNpcs.syncShadows(now)
    local config = HolidayNpcs.SHADOW
    local alive = {}
    for _, cid in ipairs(shadows) do
        if (isCreature(cid)) then
            alive[#alive + 1] = cid
        end
    end
    shadows = alive
    if (not isActive("easter")) then
        for _, cid in ipairs(shadows) do
            doRemoveCreature(cid)
        end
        shadows = {}
        return 0
    end
    local tries = #config.spots
    while (#shadows < config.alive and tries > 0) do
        tries = tries - 1
        local spot = config.spots[math.random(1, #config.spots)]
        local cid = doCreateMonster(config.name, spot, false)
        if (cid and not isBoolean(cid)) then
            shadows[#shadows + 1] = cid
        end
    end
    return #shadows
end

function HolidayNpcs.onThink(now)
    now = now or os.time()
    HolidayNpcs.sync()
    if (now >= nextShadowCheck) then
        nextShadowCheck = now + HolidayNpcs.SHADOW.every
        HolidayNpcs.syncShadows(now)
    end
end
