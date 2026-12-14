-- Where a new trainer can start: Professor Oak (npc/scripts/quest_professorOak.lua) asks which region
-- they come from and offers its starters; Red (npc/scripts/quest_red.lua) then offers its towns.
-- The first town is the games' starting town, recommended to new players. The towns are the ones a
-- trainer can walk to from it with no Surf, Fly or other move (islands are left out, like Cinnabar),
-- and each has low-level wild Pokemon around it (docs/sinnoh-unova-towns.md, "Where new trainers start").
START_REGIONS = {
    {
        name = "Kanto",
        starters = { "Bulbasaur", "Charmander", "Squirtle" },
        towns = { "Pallet", "Viridian", "Pewter", "Cerulean", "Saffron", "Celadon", "Vermilion", "Fuchsia" },
    },
    {
        name = "Johto",
        starters = { "Chikorita", "Cyndaquil", "Totodile" },
        towns = { "New Bark", "Cherrygrove", "Violet", "Azalea", "Goldenrod", "Ecruteak", "Olivine", "Mahogany",
            "Blackthorn" },
    },
    {
        name = "Hoenn",
        starters = { "Treecko", "Torchic", "Mudkip" },
        towns = { "Littleroot", "Oldale", "Petalburg", "Rustboro", "Slateport", "Mauville", "Verdanturf",
            "Fallarbor", "Lavaridge", "Fortree", "Lilycove" },
    },
    {
        name = "Sinnoh",
        starters = { "Turtwig", "Chimchar", "Piplup" },
        towns = { "Twinleaf", "Sandgem", "Jubilife", "Canalave", "Oreburgh", "Floaroma", "Eterna", "Hearthome",
            "Solaceon", "Veilstone", "Pastoria", "Celestic", "Snowpoint", "Sunyshore", "Valor Lakefront" },
    },
    {
        name = "Unova",
        starters = { "Snivy", "Tepig", "Oshawott" },
        towns = { "Nuvema", "Accumula", "Striaton", "Nacrene", "Castelia", "Nimbasa", "Driftveil", "Mistralton",
            "Icirrus", "Opelucid", "Lacunosa", "Undella", "Black", "Aspertia", "Floccesy", "Virbank", "Humilau",
            "Lentimas" },
    },
}

-- The region a name or message is ("kanto", "I'm from Johto"), or nil
function getStartRegion(msg)
    msg = string.lower(msg or "")
    for _, region in ipairs(START_REGIONS) do
        if (msg:find(region.name:lower(), 1, true)) then
            return region
        end
    end
    return nil
end

-- The region the trainer told Oak about; Kanto for trainers from before he asked
function getPlayerStartRegion(cid)
    return getStartRegion(getPlayerStorageValue(cid, playersStorages.startRegion)) or START_REGIONS[1]
end

-- "{Kanto}, {Johto}, ... or {Unova}"
function formatStartChoices(list)
    local out = {}
    for i, name in ipairs(list) do
        out[i] = "{" .. name .. "}"
    end
    if (#out < 2) then
        return out[1] or ""
    end
    return table.concat(out, ", ", 1, #out - 1) .. " or " .. out[#out]
end

function getStartRegionNames()
    local names = {}
    for i, region in ipairs(START_REGIONS) do
        names[i] = region.name
    end
    return names
end
