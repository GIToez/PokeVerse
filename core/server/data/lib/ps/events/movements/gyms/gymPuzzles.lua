-- The gyms' pits and hidden paths (actionid 46020), ice (46030), barriers (46050, 46051), arrows
-- (46060-46063) and thin ice (46070, its way off 46071): lib/ps/systems/109-gymPuzzles.lua
function onStepIn(cid, item, position, lastPosition, fromPosition, toPosition, actor)
    if (not isPlayer(cid) or isPlayerGhost(cid, true)) then
        return true
    end
    if (item.actionid == 46020) then
        GymPuzzles.fall(cid, item, position)
    elseif (item.actionid == 46030) then
        GymPuzzles.slide(cid, position, fromPosition)
    elseif (item.actionid == 46050) then
        GymPuzzles.gate(cid, position, fromPosition)
    elseif (item.actionid == 46051) then
        GymPuzzles.barrier(cid, position, fromPosition)
    elseif (item.actionid >= 46060 and item.actionid <= 46063) then
        GymPuzzles.arrow(cid, position, item.actionid)
    elseif (item.actionid == 46070) then
        GymPuzzles.thinIce(cid, position, fromPosition)
    elseif (item.actionid == 46071) then
        GymPuzzles.thinGate(cid, position, fromPosition)
    end
    return true
end
