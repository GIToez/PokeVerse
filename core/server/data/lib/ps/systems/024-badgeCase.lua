local BADGE_CASES = {}
-- Use badges in inverse order, because it will reverse when added on the case container
BADGE_CASES[BADGE_CASE_IDS.KANTO] = {itemId = 12280, upgrade = BADGE_CASE_IDS.ORANGE_ARCHIPELAGO,
    badges = {BADGES.EARTH, BADGES.VOLCANO, BADGES.MARSH, BADGES.SOUL, BADGES.RAINBOW, BADGES.THUNDER,
        BADGES.CASCADE, BADGES.BOULDER}}

BADGE_CASES[BADGE_CASE_IDS.ORANGE_ARCHIPELAGO] = {itemId = 18623, badges = {BADGES.JADE_STAR,
    BADGES.SPIKE_SHELL, BADGES.SEA_RUBY, BADGES.CORAL_EYE}}

-- Regions with no case of their own (Johto, Hoenn, Sinnoh, Unova): their grey slots go into whichever case the trainer has,
-- after its own badges (a case's size is its region's badges and these), and each badge takes its
-- slot's place (NpcBattle:doPlayerGiveBadge). Listed in reverse, as above.
local EXTRA_BADGES = {BADGES.WAVE, BADGES.LEGEND, BADGES.FREEZE, BADGES.JET, BADGES.QUAKE, BADGES.BOLT, BADGES.INSECT,
    BADGES.LORE, BADGES.TOXIC, BADGES.TRIO, BADGES.BASIC, BADGES.BEACON, BADGES.ICICLE, BADGES.MINE,
    BADGES.RELIC, BADGES.FEN, BADGES.COBBLE, BADGES.FOREST, BADGES.COAL, BADGES.RAIN, BADGES.MIND,
    BADGES.FEATHER, BADGES.BALANCE, BADGES.HEAT, BADGES.DYNAMO, BADGES.KNUCKLE, BADGES.STONE,
    BADGES.RISING, BADGES.GLACIER, BADGES.MINERAL, BADGES.STORM, BADGES.FOG, BADGES.PLAIN, BADGES.HIVE,
    BADGES.ZEPHYR}

local BADGE_CASE_BY_ITEMID = {}
for k, v in pairs(BADGE_CASES) do
    BADGE_CASE_BY_ITEMID[v.itemId] = k
end

-- Adds the slots of the badges in EXTRA_BADGES that the trainer has neither earned nor a slot for
function doPlayerAddExtraBadgeSlots(cid)
    local case = getPlayerSlotItem(cid, PLAYER_SLOT_BADGES)
    if (not case or case.uid == 0 or not BADGE_CASE_BY_ITEMID[case.itemid]) then
        return
    end
    for _, badge in ipairs(EXTRA_BADGES) do
        if (getPlayerItemCount(cid, badge.newItemId) == 0 and getPlayerItemCount(cid, badge.oldItemId) == 0) then
            doAddContainerItem(case.uid, badge.oldItemId, 1)
        end
    end
end

function doPlayerUpgradeBadgeCase(cid, oldCase)
    local item = getPlayerSlotItem(cid, PLAYER_SLOT_BADGES)
    if (not isItem(item)) then
        return
    end

    if (not BADGE_CASES[oldCase].upgrade) then
        return
    end


    local earned = {}
    for _, badge in ipairs(EXTRA_BADGES) do
        earned[badge] = getPlayerItemCount(cid, badge.newItemId) > 0
    end

    if (doPlayerRemoveItem(cid, BADGE_CASES[oldCase].itemId, 1)) then
        local case = doPlayerAddItem(cid, BADGE_CASES[BADGE_CASES[oldCase].upgrade].itemId, 1, false)
        if (not case) then
            return
        end

        -- TODO: When the 3rd case got added, this need to be reworked cuz now it will fix only old and new cases
        for _, badge in pairs(BADGE_CASES[oldCase].badges) do
            doAddContainerItem(case, badge.newItemId, 1)
        end

        for _, badge in pairs(BADGE_CASES[BADGE_CASES[oldCase].upgrade].badges) do
            doAddContainerItem(case, badge.oldItemId, 1)
        end

        for _, badge in ipairs(EXTRA_BADGES) do
            doAddContainerItem(case, earned[badge] and badge.newItemId or badge.oldItemId, 1)
        end

        doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, "Your badge case has been upgraded!")
    end
end