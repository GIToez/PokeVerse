-- The Johto gyms' levers (actionid 46010, 46011) and boulders (46040): lib/ps/systems/109-gymPuzzles.lua
function onUse(cid, item, fromPosition, itemEx, toPosition)
    if (item.actionid == GymPuzzles.BOULDER_AID) then
        GymPuzzles.pushBoulder(cid, item, fromPosition)
    else
        GymPuzzles.pullLever(cid, item, fromPosition)
    end
    return true
end
