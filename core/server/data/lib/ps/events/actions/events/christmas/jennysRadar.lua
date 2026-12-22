-- Jenny's radar (Detective Jenny's Christmas quests): used on the false wall in the sewers under
-- Cerulean it takes a trainer into the Grinch's hideout (the second copy once he is beaten, where
-- he waits for Martha May's presents); used anywhere in the hideout it takes them back out.
local USE_POSITION = {x = 3893, y = 325, z = 8}
local OUT = {x = 3892, y = 325, z = 8}
local HIDEOUT = {fromX = 3860, fromY = 295, toX = 3960, toY = 410, fromZ = 9, toZ = 10}

local function inHideout(pos)
	return pos.x >= HIDEOUT.fromX and pos.x <= HIDEOUT.toX and pos.y >= HIDEOUT.fromY and pos.y <= HIDEOUT.toY
		and pos.z >= HIDEOUT.fromZ and pos.z <= HIDEOUT.toZ
end

local function move(cid, destination)
	doSendMagicEffect(getCreaturePosition(cid), EFFECT_TELEPORT_UP)
	doTeleportThing(cid, destination)
	doSendMagicEffect(destination, EFFECT_TELEPORT_DOWN)
end

function onUse(cid, item, fromPosition, itemEx, toPosition)
	doSendDistanceShoot(getCreaturePosition(cid), toPosition, PROJECTILE_GRAVEL)
	doSendMagicEffect(toPosition, EFFECT_JENNYS_RADAR)

	if (getSamePosition(toPosition, USE_POSITION)) then
		move(cid, getPlayerDefeatedNPC(cid, 9706) and {x = 3891, y = 390, z = 10} or {x = 3894, y = 329, z = 9})
	elseif (inHideout(getCreaturePosition(cid))) then
		move(cid, OUT)
		doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, "The radar led you back out to the Cerulean sewers.")
	end
	return true
end
