-- local SKILL_NAME = "Rocket Snowball"
-- The Christmas raids' snowball (Rocket Bots, Team Rocket): a trainer it hits only turns into a
-- snowman (an outfit); a Pokemon falls asleep now and then, and isn't put to sleep again for a while
-- after, so a pack of bots can't keep it (or a trainer) asleep for good.

local SLEEP_CHANCE = 20      -- percent, on a Pokemon
local SLEEP_RESPITE = 14     -- seconds from one snowball sleep to the next (4 asleep, 10 awake)

local OUTFIT = createConditionObject(CONDITION_OUTFIT, -1, nil, CONDITION_SUBID.OUTFITS.CHRISTMAS)
addOutfitCondition(OUTFIT, {lookType = 1222})

local lastSleep, remembered = {}, 0

function onTargetCreature_RocketSnowball(cid, target)
    if (isPlayer(target)) then
        if (not getPlayerMounted(target) and not isBiking(target)) then
            if (getCreatureCondition(target, CONDITION_OUTFIT, CONDITION_SUBID.OUTFITS.CHRISTMAS)) then
                doRemoveCondition(target, CONDITION_OUTFIT, CONDITION_SUBID.OUTFITS.CHRISTMAS)
            end
            doAddCondition(target, OUTFIT)
        end
        return
    end
    local now = os.time()
    if ((lastSleep[target] or 0) + SLEEP_RESPITE <= now and getRandom(1, 100) <= SLEEP_CHANCE) then
        if (remembered > 2000) then -- creature ids aren't reused soon: start over now and then
            lastSleep, remembered = {}, 0
        end
        lastSleep[target] = now
        remembered = remembered + 1
        doCreatureAddStatus(target, CREATURE_STATUS_SLEEP, nil, cid)
    end
end

local combat = createCombatObject() setCombatCallback(combat, CALLBACK_PARAM_TARGETCREATURE, "onTargetCreature_RocketSnowball")
setCombatParam(combat, COMBAT_PARAM_EFFECT, EFFECT_FREEZE)
setCombatParam(combat, COMBAT_PARAM_DISTANCEEFFECT, PROJECTILE_ICE_BALL)
function onCastSpell(cid, var)
	return doCombat(cid, combat, var)
end
