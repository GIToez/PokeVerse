-- The Johto gyms' pits and hidden paths (actionid 46020) and ice (46030): lib/ps/systems/109-gymPuzzles.lua
function onStepIn(cid, item, position, lastPosition, fromPosition, toPosition, actor)
    if (not isPlayer(cid) or isPlayerGhost(cid, true)) then
        return true
    end
    if (item.actionid == 46020) then
        GymPuzzles.fall(cid, item, position)
    elseif (item.actionid == 46030) then
        GymPuzzles.slide(cid, position, fromPosition)
    end
    return true
end
