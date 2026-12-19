-- The Johto gyms' puzzles (scripts/mapper/build_gyms.py builds the halls; Gyms in
-- lib/ps/config/gyms.lua has where each hall and its puzzle's tiles are):
--   actionid 46010  a lever that swaps the gym's two sets of plank bridges over its pits
--   actionid 46011  a lever that puts the gym's boulders back and empties the lava they filled
--   actionid 46020  a pit, or the edge of the hidden path: a step onto it drops you back at the entrance
--   actionid 46030  ice: you slide on until something stops you
--   actionid 46040  a boulder: Use it from the tile beside it to push it one tile away from you
--   actionid 46041  lava a boulder pushed into fills, so you can walk across
-- The bridges and boulders are the same for everyone in the gym; the boulders go back by themselves
-- a while after the last push.

GymPuzzles = {
    LEVER = 1945, LEVER_PULLED = 1946,
    PLANK = 9224, PIT = 20032,
    BOULDER = 23443, BOULDER_AID = 46040,
    LAVA = 598, LAVA_AID = 46041, FILLED = 3154,
    RESET_AFTER = 10 * 60 * 1000,
    SLIDE_MS = 140,
    LEVER_EXHAUST = 2,    -- seconds
}

local state = {}

local function key(pos)
    return pos.x .. ":" .. pos.y .. ":" .. pos.z
end

local function same(a, b)
    return a.x == b.x and a.y == b.y and a.z == b.z
end

-- The gym whose hall holds pos: its name and its entry in Gyms
function GymPuzzles.at(pos)
    for name, gym in pairs(Gyms or {}) do
        local b = gym.box
        if (pos.x >= b.x0 and pos.x <= b.x1 and pos.y >= b.y0 and pos.y <= b.y1 and pos.z >= b.z0 and pos.z <= b.z1) then
            return name, gym
        end
    end
    return nil
end

local function stateOf(name)
    local s = state[name]
    if (not s) then
        s = { bridgesB = false, boulders = {}, filled = {}, lever = 0 }
        for _, pos in ipairs(Gyms[name].boulders or {}) do
            s.boulders[#s.boulders + 1] = { orig = pos, cur = pos, sunk = false }
        end
        state[name] = s
    end
    return s
end

local function ground(pos)
    return getTileThingByPos({ x = pos.x, y = pos.y, z = pos.z, stackpos = 0 })
end

-- Sends a trainer (and anything else on the tile, its Pokemon) back to the gym's entrance
function GymPuzzles.toStart(cid, gym, text)
    local from = getCreaturePosition(cid)
    doSendMagicEffect(from, EFFECT_POFF)
    doTeleportThing(cid, gym.start, false)
    doSendMagicEffect(gym.start, EFFECT_TELEPORT)
    if (text and isPlayer(cid)) then
        doPlayerSendCancel(cid, __L(cid, text))
    end
end

local function clearTile(pos, gym, text)
    local creature = getTopCreature(pos).uid
    if (isCreature(creature)) then
        GymPuzzles.toStart(creature, gym, text)
    end
end

function GymPuzzles.swapBridges(name)
    local gym, s = Gyms[name], stateOf(name)
    s.bridgesB = not s.bridgesB
    local up = s.bridgesB and gym.bridgesB or gym.bridgesA
    local down = s.bridgesB and gym.bridgesA or gym.bridgesB
    for _, pos in ipairs(down or {}) do
        local g = ground(pos)
        if (g.uid > 0 and g.itemid ~= GymPuzzles.PIT) then
            doTransformItem(g.uid, GymPuzzles.PIT)
            doSendMagicEffect(pos, EFFECT_POFF)
            clearTile(pos, gym, "The bridge swung away under you!")
        end
    end
    for _, pos in ipairs(up or {}) do
        local g = ground(pos)
        if (g.uid > 0 and g.itemid ~= GymPuzzles.PLANK) then
            doTransformItem(g.uid, GymPuzzles.PLANK)
            doSendMagicEffect(pos, EFFECT_POFF)
        end
    end
end

function GymPuzzles.pullLever(cid, item, pos)
    local name, gym = GymPuzzles.at(pos)
    if (not name) then
        return false
    end
    local s = stateOf(name)
    local now = os.time()
    if (now - s.lever < GymPuzzles.LEVER_EXHAUST) then
        doPlayerSendCancel(cid, __L(cid, "The lever is still moving."))
        return true
    end
    s.lever = now
    doTransformItem(item.uid, item.itemid == GymPuzzles.LEVER and GymPuzzles.LEVER_PULLED or GymPuzzles.LEVER)
    if (item.actionid == 46011) then
        GymPuzzles.resetBoulders(name)
        doPlayerSendCancel(cid, __L(cid, "The boulders roll back to where they were."))
    else
        GymPuzzles.swapBridges(name)
        doPlayerSendCancel(cid, __L(cid, "Clunk! The bridges swing round."))
    end
    return true
end

function GymPuzzles.resetBoulders(name)
    local gym, s = Gyms[name], stateOf(name)
    if (s.resetEvent) then
        stopEvent(s.resetEvent)
        s.resetEvent = nil
    end
    for k, pos in pairs(s.filled) do
        local g = ground(pos)
        if (g.uid > 0) then
            doTransformItem(g.uid, GymPuzzles.LAVA)
            doSendMagicEffect(pos, EFFECT_FIRE)
        end
        clearTile(pos, gym, "The lava flows back!")
        s.filled[k] = nil
    end
    for _, b in ipairs(s.boulders) do
        if (b.sunk or not same(b.cur, b.orig)) then
            if (not b.sunk) then
                local boulder = getTileItemById(b.cur, GymPuzzles.BOULDER)
                if (boulder.uid > 0) then
                    doRemoveItem(boulder.uid)
                    doSendMagicEffect(b.cur, EFFECT_POFF)
                end
            end
            clearTile(b.orig, gym)
            local uid = doCreateItem(GymPuzzles.BOULDER, 1, b.orig)
            if (uid and uid > 0) then
                doItemSetAttribute(uid, "aid", GymPuzzles.BOULDER_AID)
            end
            b.cur, b.sunk = b.orig, false
        end
    end
end

local function scheduleReset(name)
    local s = stateOf(name)
    if (s.resetEvent) then
        stopEvent(s.resetEvent)
    end
    s.resetEvent = addEvent(function()
        s.resetEvent = nil
        GymPuzzles.resetBoulders(name)
    end, GymPuzzles.RESET_AFTER)
end

function GymPuzzles.pushBoulder(cid, item, pos)
    local name, gym = GymPuzzles.at(pos)
    if (not name) then
        return false
    end
    local p = getCreaturePosition(cid)
    local dx, dy = pos.x - p.x, pos.y - p.y
    if (p.z ~= pos.z or math.abs(dx) + math.abs(dy) ~= 1) then
        doPlayerSendCancel(cid, __L(cid, "Stand right beside the boulder, on the side you want to push it from."))
        return "far"
    end
    local s = stateOf(name)
    local entry
    for _, b in ipairs(s.boulders) do
        if (not b.sunk and same(b.cur, pos)) then
            entry = b
        end
    end
    if (not entry) then
        entry = { orig = { x = pos.x, y = pos.y, z = pos.z }, cur = pos, sunk = false }
        s.boulders[#s.boulders + 1] = entry
    end

    local to = { x = pos.x + dx, y = pos.y + dy, z = pos.z }
    local g = ground(to)
    if (g.uid > 0 and g.itemid == GymPuzzles.LAVA and g.actionid == GymPuzzles.LAVA_AID) then
        doRemoveItem(item.uid)
        doTransformItem(g.uid, GymPuzzles.FILLED)
        doSendMagicEffect(to, EFFECT_POFF)
        entry.sunk = true
        s.filled[key(to)] = to
        doPlayerSendCancel(cid, __L(cid, "The boulder sinks into the lava. You can cross here now!"))
        scheduleReset(name)
        return "sunk"
    end
    if (g.uid <= 0 or doTileQueryAdd(cid, to, 0, false) ~= 1 or getTileItemById(to, GymPuzzles.BOULDER).uid > 0) then
        doPlayerSendCancel(cid, __L(cid, "It won't budge."))
        return "blocked " .. tostring(g.uid > 0 and doTileQueryAdd(cid, to, 0, false))
    end
    -- (boulders can't be moved by hand, so not by doTeleportThing either: it goes and comes back)
    doRemoveItem(item.uid)
    local uid = doCreateItem(GymPuzzles.BOULDER, 1, to)
    if (uid and uid > 0) then
        doItemSetAttribute(uid, "aid", GymPuzzles.BOULDER_AID)
    end
    doSendMagicEffect(pos, EFFECT_POFF)
    entry.cur = to
    scheduleReset(name)
    return "moved"
end

-- A step onto a pit or off the hidden path (a bridge's plank is safe)
function GymPuzzles.fall(cid, item, pos)
    if (item.itemid == GymPuzzles.PLANK) then
        return
    end
    local _, gym = GymPuzzles.at(pos)
    if (gym) then
        GymPuzzles.toStart(cid, gym, "You fell! Back to the entrance...")
    end
end

-- A step onto ice: on to the next tile the same way, unless something is in the way
function GymPuzzles.slide(cid, pos, from)
    local dx, dy = pos.x - from.x, pos.y - from.y
    if (from.z ~= pos.z or math.abs(dx) + math.abs(dy) ~= 1) then
        return
    end
    local at = { x = pos.x, y = pos.y, z = pos.z }
    local to = { x = pos.x + dx, y = pos.y + dy, z = pos.z }
    addEvent(function()
        if (not isPlayer(cid) or not same(getCreaturePosition(cid), at)) then
            return
        end
        if (isWalkable(cid, to)) then
            doTeleportThing(cid, to, true)
        end
    end, GymPuzzles.SLIDE_MS)
end
