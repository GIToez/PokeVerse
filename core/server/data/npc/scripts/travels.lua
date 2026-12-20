local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
NpcSystem.parseParameters(npcHandler)
local talkState = {}
local LAST_TRAVEl = {}

local BALLOON_OUTFITS = {}
-- Johto's towns are further apart than Kanto's, so its taxis fly twice as fast
local JOHTO_STEP = 100
local FLY_OUTFITS = {}

for _, out in pairs({1297}) do
    BALLOON_OUTFITS[#BALLOON_OUTFITS + 1] = createConditionObject(CONDITION_OUTFIT, -1, nil, CONDITION_SUBID.OUTFITS.TRAVEL)
    addOutfitCondition(BALLOON_OUTFITS[#BALLOON_OUTFITS], {lookType = out})
end

for _, out in pairs({597, 598, 599, 1145, 1097, 1098, 1099, 1100, 1101}) do
    FLY_OUTFITS[#FLY_OUTFITS + 1] = createConditionObject(CONDITION_OUTFIT, -1, nil, CONDITION_SUBID.OUTFITS.TRAVEL)
    addOutfitCondition(FLY_OUTFITS[#FLY_OUTFITS], {lookType = out})
end
--[[
["Jed Kaden"] = { -- Trem pewter
    {name = "cerulean", destination = {x = 3891, y = 262, z = 9}, price = 300}
},
["Alec Hudson"] = { -- Trem cerulean
    {name = "pewter", destination = {x = 3344, y = 309, z = 9}, price = 300}
},
]]
local TRAVELS = {
    ["Max Layton"] = { -- Balao viridian
        {name = "saffron", destination = {x = 3886, y = 463, z = 7}, price = 300, outfits = BALLOON_OUTFITS}
    },
    ["Claud Evelyn"] = { -- Balao saffron
        {name = "viridian", destination = {x = 3267, y = 600, z = 7}, price = 300, outfits = BALLOON_OUTFITS}
    },
    ["Raynard Casey"] = { -- taxi saffron
        {name = "celadon", destination = {x = 3659, y = 475, z = 7}, price = 100, outfits = FLY_OUTFITS},
        {name = "cerulean", destination = {x = 3935, y = 267, z = 7}, price = 150, outfits = FLY_OUTFITS},
        {name = "lavender", destination = {x = 4136, y = 550, z = 7}, price = 100, outfits = FLY_OUTFITS},
        {name = "vermilion", destination = {x = 4006, y = 641, z = 7}, price = 100, outfits = FLY_OUTFITS},
    },
    ["Kenton Nickolas"] = { -- taxi celadon
        {name = "saffron", destination = {x = 3897, y = 461, z = 7}, price = 100, outfits = FLY_OUTFITS},
        {name = "cerulean", destination = {x = 3935, y = 267, z = 7}, price = 150, outfits = FLY_OUTFITS},
        {name = "lavender", destination = {x = 4136, y = 550, z = 7}, price = 150, outfits = FLY_OUTFITS},
        {name = "vermilion", destination = {x = 4006, y = 641, z = 7}, price = 150, outfits = FLY_OUTFITS},
    },
    ["Michael Kodey"] = { -- taxi cerulean
        {name = "saffron", destination = {x = 3897, y = 461, z = 7}, price = 150, outfits = FLY_OUTFITS},
        {name = "celadon", destination = {x = 3659, y = 475, z = 7}, price = 150, outfits = FLY_OUTFITS},
        {name = "lavender", destination = {x = 4136, y = 550, z = 7}, price = 150, outfits = FLY_OUTFITS},
        {name = "vermilion", destination = {x = 4006, y = 641, z = 7}, price = 150, outfits = FLY_OUTFITS},
    },
    ["Gerard Aaron"] = { -- taxi lavender
        {name = "saffron", destination = {x = 3897, y = 461, z = 7}, price = 100, outfits = FLY_OUTFITS},
        {name = "celadon", destination = {x = 3659, y = 475, z = 7}, price = 150, outfits = FLY_OUTFITS},
        {name = "cerulean", destination = {x = 3935, y = 267, z = 7}, price = 150, outfits = FLY_OUTFITS},
        {name = "vermilion", destination = {x = 4006, y = 641, z = 7}, price = 150, outfits = FLY_OUTFITS},
    },
    ["Zavier Odell"] = { -- taxi vermilion
        {name = "saffron", destination = {x = 3897, y = 461, z = 7}, price = 100, outfits = FLY_OUTFITS},
        {name = "celadon", destination = {x = 3659, y = 475, z = 7}, price = 150, outfits = FLY_OUTFITS},
        {name = "cerulean", destination = {x = 3935, y = 267, z = 7}, price = 150, outfits = FLY_OUTFITS},
        {name = "lavender", destination = {x = 4136, y = 550, z = 7}, price = 150, outfits = FLY_OUTFITS},
    },
    -- Johto: only its five big towns have a taxi, in the bird stand by the Pokemon Center; it waits by the
    -- stalls and lands passengers on the tile beside the next one
    ["Wendell Price"] = { -- taxi violet
        {name = "goldenrod", destination = {x = 2261, y = 719, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "ecruteak", destination = {x = 2261, y = 402, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "olivine", destination = {x = 2126, y = 481, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "mahogany", destination = {x = 2518, y = 384, z = 7}, price = 100, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
    ["Desmond Reyes"] = { -- taxi goldenrod
        {name = "violet", destination = {x = 2547, y = 556, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "ecruteak", destination = {x = 2261, y = 402, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "olivine", destination = {x = 2126, y = 481, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "mahogany", destination = {x = 2518, y = 384, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
    ["Rowan Ashby"] = { -- taxi ecruteak
        {name = "violet", destination = {x = 2547, y = 556, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "goldenrod", destination = {x = 2261, y = 719, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "olivine", destination = {x = 2126, y = 481, z = 7}, price = 100, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "mahogany", destination = {x = 2518, y = 384, z = 7}, price = 100, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
    ["Marlon Kessler"] = { -- taxi olivine
        {name = "violet", destination = {x = 2547, y = 556, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "goldenrod", destination = {x = 2261, y = 719, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "ecruteak", destination = {x = 2261, y = 402, z = 7}, price = 100, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "mahogany", destination = {x = 2518, y = 384, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
    ["Tobias Lindqvist"] = { -- taxi mahogany
        {name = "violet", destination = {x = 2547, y = 556, z = 7}, price = 100, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "goldenrod", destination = {x = 2261, y = 719, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "ecruteak", destination = {x = 2261, y = 402, z = 7}, price = 100, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "olivine", destination = {x = 2126, y = 481, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },    -- Hoenn, Sinnoh and Unova: five big cities each, the stand by the Pokemon Center a copy of
    -- Vermilion's (scripts/mapper/build_region_taxis.py); each taxi flies to its region's others
    ["Callum Reid"] = { -- taxi rustboro
        {name = "mauville", destination = {x = 808, y = 1428, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "fallarbor", destination = {x = 487, y = 1214, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "lilycove", destination = {x = 1305, y = 1314, z = 6}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "mossdeep", destination = {x = 1753, y = 1419, z = 6}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
    ["Imogen Hart"] = { -- taxi mauville
        {name = "rustboro", destination = {x = 299, y = 1471, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "fallarbor", destination = {x = 487, y = 1214, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "lilycove", destination = {x = 1305, y = 1314, z = 6}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "mossdeep", destination = {x = 1753, y = 1419, z = 6}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
    ["Dorian Vale"] = { -- taxi fallarbor
        {name = "rustboro", destination = {x = 299, y = 1471, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "mauville", destination = {x = 808, y = 1428, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "lilycove", destination = {x = 1305, y = 1314, z = 6}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "mossdeep", destination = {x = 1753, y = 1419, z = 6}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
    ["Felicity Marsh"] = { -- taxi lilycove
        {name = "rustboro", destination = {x = 299, y = 1471, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "mauville", destination = {x = 808, y = 1428, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "fallarbor", destination = {x = 487, y = 1214, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "mossdeep", destination = {x = 1753, y = 1419, z = 6}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
    ["Rhett Calloway"] = { -- taxi mossdeep
        {name = "rustboro", destination = {x = 299, y = 1471, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "mauville", destination = {x = 808, y = 1428, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "fallarbor", destination = {x = 487, y = 1214, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "lilycove", destination = {x = 1305, y = 1314, z = 6}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
    ["Wren Sutton"] = { -- taxi jubilife
        {name = "eterna", destination = {x = 1013, y = 2831, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "hearthome", destination = {x = 1298, y = 3013, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "veilstone", destination = {x = 1526, y = 2947, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "sunyshore", destination = {x = 1832, y = 3156, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
    ["Bram Whitlock"] = { -- taxi eterna
        {name = "jubilife", destination = {x = 773, y = 3110, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "hearthome", destination = {x = 1298, y = 3013, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "veilstone", destination = {x = 1526, y = 2947, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "sunyshore", destination = {x = 1832, y = 3156, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
    ["Clara Venn"] = { -- taxi hearthome
        {name = "jubilife", destination = {x = 773, y = 3110, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "eterna", destination = {x = 1013, y = 2831, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "veilstone", destination = {x = 1526, y = 2947, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "sunyshore", destination = {x = 1832, y = 3156, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
    ["Otto Lindgren"] = { -- taxi veilstone
        {name = "jubilife", destination = {x = 773, y = 3110, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "eterna", destination = {x = 1013, y = 2831, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "hearthome", destination = {x = 1298, y = 3013, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "sunyshore", destination = {x = 1832, y = 3156, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
    ["Juniper Shaw"] = { -- taxi sunyshore
        {name = "jubilife", destination = {x = 773, y = 3110, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "eterna", destination = {x = 1013, y = 2831, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "hearthome", destination = {x = 1298, y = 3013, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "veilstone", destination = {x = 1526, y = 2947, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
    ["Theo Blackwell"] = { -- taxi castelia
        {name = "nimbasa", destination = {x = 786, y = 593, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "driftveil", destination = {x = 472, y = 523, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "opelucid", destination = {x = 729, y = 260, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "aspertia", destination = {x = 220, y = 684, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
    ["Ingrid Moss"] = { -- taxi nimbasa
        {name = "castelia", destination = {x = 812, y = 723, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "driftveil", destination = {x = 472, y = 523, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "opelucid", destination = {x = 729, y = 260, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "aspertia", destination = {x = 220, y = 684, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
    ["Felix Rowe"] = { -- taxi driftveil
        {name = "castelia", destination = {x = 812, y = 723, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "nimbasa", destination = {x = 786, y = 593, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "opelucid", destination = {x = 729, y = 260, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "aspertia", destination = {x = 220, y = 684, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
    ["Hazel Quint"] = { -- taxi opelucid
        {name = "castelia", destination = {x = 812, y = 723, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "nimbasa", destination = {x = 786, y = 593, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "driftveil", destination = {x = 472, y = 523, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "aspertia", destination = {x = 220, y = 684, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
    ["Silas Moreno"] = { -- taxi aspertia
        {name = "castelia", destination = {x = 812, y = 723, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "nimbasa", destination = {x = 786, y = 593, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "driftveil", destination = {x = 472, y = 523, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
        {name = "opelucid", destination = {x = 729, y = 260, z = 7}, price = 150, outfits = FLY_OUTFITS, stepDelay = JOHTO_STEP},
    },
}

local DESTINATIONS_MESSAGE = {}
for npc, destinations in pairs(TRAVELS) do
    if (not DESTINATIONS_MESSAGE[npc]) then
        DESTINATIONS_MESSAGE[npc] = {}
    end

    for _, travel in pairs(destinations) do
        DESTINATIONS_MESSAGE[npc][#DESTINATIONS_MESSAGE[npc] +1] = "{"
        DESTINATIONS_MESSAGE[npc][#DESTINATIONS_MESSAGE[npc] +1] = travel.name
        DESTINATIONS_MESSAGE[npc][#DESTINATIONS_MESSAGE[npc] +1] = "}"
        DESTINATIONS_MESSAGE[npc][#DESTINATIONS_MESSAGE[npc] +1] = ", "
    end
end

for npc, messages in pairs(DESTINATIONS_MESSAGE) do
    DESTINATIONS_MESSAGE[npc][#DESTINATIONS_MESSAGE[npc] - 4] = ", "--" and "
    DESTINATIONS_MESSAGE[npc][#DESTINATIONS_MESSAGE[npc]] = "."
    DESTINATIONS_MESSAGE[npc] = table.concat(DESTINATIONS_MESSAGE[npc])
end

local TRAVEL_BY_NAME = {}
for npc, destinations in pairs (TRAVELS) do
    if (not TRAVEL_BY_NAME[npc]) then
        TRAVEL_BY_NAME[npc] = {}
    end

    for _, v in pairs(destinations) do
        TRAVEL_BY_NAME[npc][v.name] = v
    end
end

local function onTravelStart(cid, outfits)
    -- Lock player
    doCreatureSetNoMove(cid, true)
    setPlayerBackPosition(cid, getCreaturePosition(cid))
    setPlayerBlockLogout(cid, true)
    setPlayerTraveling(cid, true)
    doCreatureSetHideHealth(cid, true)

    -- Change Outfit
    doAddCondition(cid, table.random(outfits))

    -- Go to the last floor
    local upPosition = getCreaturePosition(cid)
    upPosition.z = 0
    for i, unsetTilePosition in ipairs(getUnsetTilesArroundPosition(upPosition)) do
        doCreateTileInPosition(VOID_TILE_ID, unsetTilePosition)
    end
    doTeleportThing(cid, upPosition)
end

local function onTravelEnd(cid, destination)
    -- Go to the destination floor
    doTeleportThing(cid, destination)

    -- Update outfit
    doRemoveCondition(cid, CONDITION_OUTFIT, CONDITION_SUBID.OUTFITS.TRAVEL)

    -- Unlock Player
    doCreatureSetHideHealth(cid, false)
    setPlayerTraveling(cid, false)
    setPlayerBlockLogout(cid, false)
    doCreatureSetNoMove(cid, false)
end

local doTravelStep
doTravelStep = function(cid, destination, pos, delay)
    if (not isCreature(cid)) then
        return
    end

    if (pos.x > destination.x) then
        pos.x = pos.x - 1
    elseif (pos.x < destination.x) then
        pos.x = pos.x + 1
    elseif (pos.y > destination.y) then
        pos.y = pos.y - 1
    elseif (pos.y < destination.y) then
        pos.y = pos.y + 1
    else
        onTravelEnd(cid, destination)
        return
    end

    doTeleportThing(cid, pos, true)--doCreatureWalkToPosition(cid, pos)
    addEvent(doTravelStep, delay, cid, destination, pos, delay)
end

local function doPlayerTravel(cid, travel)
    onTravelStart(cid, travel.outfits)
    doTravelStep(cid, travel.destination, getCreaturePosition(cid), travel.stepDelay or 200)
end

function onCreatureAppear(cid) npcHandler:onCreatureAppear(cid) end
function onCreatureDisappear(cid) npcHandler:onCreatureDisappear(cid) end
function onCreatureSay(cid, type, msg)    npcHandler:onCreatureSay(cid, type, msg)      end
function onThink() npcHandler:onThink() end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, function(cid, type, msg)
    if(not npcHandler:isFocused(cid)) then
        return false
    end

    local talkUser = NPCHANDLER_CONVBEHAVIOR == CONVERSATION_DEFAULT and 0 or cid
    msg = string.lower(msg)

    if (msgcontains(msg, 'travel') or msgcontains(msg, 'viajar')) then
        selfSay(string.format(__L(cid, "I can take you to these destinations: %s"), DESTINATIONS_MESSAGE[getNpcName()]), cid)

    elseif (TRAVEL_BY_NAME[getNpcName()][msg]) then
        local travel = TRAVEL_BY_NAME[getNpcName()][msg]
        selfSay(string.format(__L(cid, "Do you really want to go to %s? This will cost you %s dollars. {Yes} or {No}"), travel.name, travel.price), cid)
        LAST_TRAVEl[cid] = travel

    elseif (msgcontains(msg, 'yes') or msgcontains(msg, 'sim')) then
        if (LAST_TRAVEl[cid]) then
            if (getPlayerMoney(cid) < LAST_TRAVEl[cid].price) then
                selfSay(string.format(__L(cid, "You need %s dollars to travel there."), LAST_TRAVEl[cid].price), cid)

            elseif (LAST_TRAVEl[cid].outfits == FLY_OUTFITS and not isPremium(cid)) then
                -- the fly taxis are for premium players; boats sail for everyone
                selfSay("Only premium players can fly by taxi. The boats at the harbours sail for everyone.", cid)

            elseif (getPlayerMounted(cid) or isPokemonOnline(cid)) then
                selfSay("You can't travel while you have a Pokemon out of its ball.", cid)

            else
                doPlayerRemoveMoney(cid, LAST_TRAVEl[cid].price)
                selfSay("Here you go!", cid)
                doPlayerTravel(cid, LAST_TRAVEl[cid])
            end

            LAST_TRAVEl[cid] = nil
        end

    elseif (msgcontains(msg, 'no') or msgcontains(msg, 'nao')) then
        selfSay("Alright.", cid)
        LAST_TRAVEl[cid] = nil

    else
        selfSay("Yep.", cid)
    end
    return true
end)

npcHandler:addModule(FocusModule:new())
