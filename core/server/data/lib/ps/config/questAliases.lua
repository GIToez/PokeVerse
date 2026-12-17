-- Professor Oak's missions in every starting town. Each region's professor gives Oak's missions,
-- and each region's Mart clerk, lab assistant and seal teacher give Patton's, Jofrey's and Doroty's:
-- the same quests (the same storages), so a mission done with Oak is done with Elm too and the
-- other way round. The labs are Pallet's, copied by scripts/mapper/build_labs.py.
--
-- QUEST_ALIASES[npc] = { of = the Kanto NPC whose quests it gives, hub = its region }
-- QUEST_HUBS[region]: where that region's lessons send the trainer (map marks) and the words that
-- change in the Kanto NPCs' lines when this region's NPCs say them.
-- Positions: build/labs.json (the labs), the map (the Marts, nest trees and water near the labs).

QUEST_ALIASES = {
    ["Professor Elm"] = { of = "Professor Oak", hub = "johto" },
    ["Clerk Hollis"] = { of = "Patton", hub = "johto" },
    ["Assistant Corwin"] = { of = "Assistant Jofrey", hub = "johto" },
    ["Mabel"] = { of = "Doroty", hub = "johto" },

    ["Professor Birch"] = { of = "Professor Oak", hub = "hoenn" },
    ["Clerk Dara"] = { of = "Patton", hub = "hoenn" },
    ["Assistant Tobin"] = { of = "Assistant Jofrey", hub = "hoenn" },
    ["Lucette"] = { of = "Doroty", hub = "hoenn" },

    ["Professor Rowan"] = { of = "Professor Oak", hub = "sinnoh" },
    ["Clerk Ostin"] = { of = "Patton", hub = "sinnoh" },
    ["Assistant Pell"] = { of = "Assistant Jofrey", hub = "sinnoh" },
    ["Nadine"] = { of = "Doroty", hub = "sinnoh" },

    ["Professor Juniper"] = { of = "Professor Oak", hub = "unova" },
    ["Clerk Wilda"] = { of = "Patton", hub = "unova" },
    ["Assistant Fenn"] = { of = "Assistant Jofrey", hub = "unova" },
    ["Coralie"] = { of = "Doroty", hub = "unova" },

    -- Kanto's outfit addon givers have a stand-in in each region (Goldenrod, Lilycove, Hearthome,
    -- Castelia): the same quests, so the addons carry over (no hub: they teach no lessons)
    ["Sachiko"] = { of = "Stiller" }, ["Marisol"] = { of = "Stiller" }, ["Odette"] = { of = "Stiller" }, ["Vivienne"] = { of = "Stiller" },
    ["Kenji"] = { of = "Roman" }, ["Dario"] = { of = "Roman" }, ["Viggo"] = { of = "Roman" }, ["Rex"] = { of = "Roman" },
    ["Haru"] = { of = "Julia" }, ["Talia"] = { of = "Julia" }, ["Linnea"] = { of = "Julia" }, ["Marlowe"] = { of = "Julia" },
    ["Aiko"] = { of = "Abi" }, ["Nerissa"] = { of = "Abi" }, ["Ingrid"] = { of = "Abi" }, ["Zara"] = { of = "Abi" },
}

-- the Kanto NPCs themselves start a trainer's lessons in Kanto
QUEST_HUB_OF = { ["Professor Oak"] = "kanto", ["Patton"] = "kanto", ["Assistant Jofrey"] = "kanto", ["Doroty"] = "kanto" }
for npc, alias in pairs(QUEST_ALIASES) do
    QUEST_HUB_OF[npc] = alias.hub
end

QUEST_HUBS = {
    kanto = {
        marks = {
            order = { { pos = { x = 3286, y = 804, z = 7 }, text = "Pallet PokeMart" },
                      { pos = { x = 3324, y = 822, z = 6 }, text = "Stairs to Pallet" } },
            assistant = { { pos = { x = 3349, y = 814, z = 6 }, text = "Assistant Jofrey" } },
            nest = { { pos = { x = 3358, y = 813, z = 6 }, text = "Nest Tree" }, { pos = { x = 3349, y = 807, z = 6 }, text = "Nest Tree" },
                     { pos = { x = 3345, y = 805, z = 6 }, text = "Nest Tree" }, { pos = { x = 3343, y = 800, z = 6 }, text = "Nest Tree" },
                     { pos = { x = 3364, y = 804, z = 6 }, text = "Nest Tree" } },
        },
        words = {},
    },
}

-- QUEST_HUBS for the other regions are filled in below (positions from the map)
dofile(PS_LIB_CONFIG_DIR .. "questHubs.lua")

QuestAliases = {}

-- the Kanto NPC whose quests this NPC gives (itself if it is no alias)
function QuestAliases.of(npcName)
    local alias = QUEST_ALIASES[npcName]
    return alias and alias.of or npcName
end

-- every NPC that gives the quests of `npcName` (the Kanto one first)
function QuestAliases.all(npcName)
    local list = { npcName }
    for name, alias in pairs(QUEST_ALIASES) do
        if (alias.of == npcName) then
            list[#list + 1] = name
        end
    end
    return list
end

-- the region whose lessons the trainer is doing (where they last started one of these quests)
function QuestAliases.hub(cid)
    local hub = getPlayerStorageValue(cid, playersStorages.questHub)
    return (type(hub) == "string" and QUEST_HUBS[hub]) and hub or "kanto"
end

function QuestAliases.setHub(cid, npcName)
    local hub = QUEST_HUB_OF[npcName]
    if (hub) then
        setPlayerStorageValue(cid, playersStorages.questHub, hub)
    end
end

-- the map marks of a lesson step ("order", "assistant", "nest") in the trainer's region
function QuestAliases.marks(cid, kind)
    local hub = QUEST_HUBS[QuestAliases.hub(cid)] or QUEST_HUBS.kanto
    for _, mark in ipairs((hub.marks or {})[kind] or QUEST_HUBS.kanto.marks[kind] or {}) do
        doPlayerAddMapMark(cid, mark.pos, MAPMARK_EXCLAMATION, mark.text)
    end
end

-- a Kanto NPC's line as this region's NPC says it (its places and people)
local function swap(text, words)
    for _, pair in ipairs(words) do
        text = text:gsub(pair[1]:gsub("%p", "%%%0"), (pair[2]:gsub("%%", "%%%%")))
    end
    return text
end

function QuestAliases.localize(msg, npcName)
    local alias = npcName and QUEST_ALIASES[npcName]
    local hub = alias and QUEST_HUBS[alias.hub]
    if (not hub or not hub.words or #hub.words == 0) then
        return msg
    end
    if (type(msg) == "string") then
        return swap(msg, hub.words)
    elseif (type(msg) == "table") then
        local out = {}
        for i, part in ipairs(msg) do
            out[i] = type(part) == "string" and swap(part, hub.words) or part
        end
        return out
    end
    return msg
end
