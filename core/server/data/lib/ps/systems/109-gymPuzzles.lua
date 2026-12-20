-- The Johto gyms' puzzles (scripts/mapper/build_gyms.py builds the halls; Gyms in
-- lib/ps/config/gyms.lua has where each hall and its puzzle's tiles are):
--   actionid 46010  a lever that swaps the gym's two sets of plank bridges over its pits
--   actionid 46011  a lever that puts the gym's boulders back and empties the lava they filled
--   actionid 46020  a pit, or the edge of the hidden path: a step onto it drops you back at the entrance
--   actionid 46030  ice: you slide on until something stops you
--   actionid 46040  a boulder: Use it from the tile beside it to push it one tile away from you
--   actionid 46041  lava a boulder pushed into fills, so you can walk across
--   actionid 46050  a barrier (an energy field) that lets you through once the trainer it names is
--                   beaten (Gyms[...].gates)
--   actionid 46051  a barrier the lever (46010) switches: barriersA are up at first, barriersB down; each
--                   pull swaps them, with the bridges (Gyms[...].barrier: the item, an electric wall,
--                   a hedge or a bookshelf)
--   actionid 46060-46063  an arrow (north, east, south, west): it carries you on a tile that way, and
--                   on while there are arrows (spinners, conveyors, rails, ledges)
--   actionid 46070  thin ice: each tile takes one step; a second one cracks it and you drop back to the
--                   entrance. Stepping onto it from solid floor starts a new try.
--   actionid 46071  the way off a field of thin ice: open once every tile of it is cracked
--                   (Gyms[...].thinGates: the gate and how many tiles its field has)
-- A gym's bridges and pits can be its own (Gyms[...].bridge, .pit: water under Fortree's walkways), and
-- so can what its boulders fill (Gyms[...].sink, .filled: Rustboro's crevices).
-- The bridges and boulders are the same for everyone in the gym; the boulders go back by themselves
-- a while after the last push.

GymPuzzles = {
    LEVER = 1945, LEVER_PULLED = 1946,
    PLANK = 9224, PIT = 20032,
    BOULDER = 23443, BOULDER_AID = 46040,
    LAVA = 598, LAVA_AID = 46041, FILLED = 3154,
    BARRIER = 1497, BARRIER_AID = 46051,
    ARROW_AID = 46060, THIN_AID = 46070, THIN_GATE_AID = 46071,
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
    local plank, pit = gym.bridge or GymPuzzles.PLANK, gym.pit or GymPuzzles.PIT
    s.bridgesB = not s.bridgesB
    local up = s.bridgesB and gym.bridgesB or gym.bridgesA
    local down = s.bridgesB and gym.bridgesA or gym.bridgesB
    for _, pos in ipairs(down or {}) do
        local g = ground(pos)
        if (g.uid > 0 and g.itemid ~= pit) then
            doTransformItem(g.uid, pit)
            doSendMagicEffect(pos, EFFECT_POFF)
            clearTile(pos, gym, "The bridge swung away under you!")
        end
    end
    for _, pos in ipairs(up or {}) do
        local g = ground(pos)
        if (g.uid > 0 and g.itemid ~= plank) then
            doTransformItem(g.uid, plank)
            doSendMagicEffect(pos, EFFECT_POFF)
        end
    end
    local barrier = gym.barrier or GymPuzzles.BARRIER
    local raise = s.bridgesB and gym.barriersB or gym.barriersA
    local lower = s.bridgesB and gym.barriersA or gym.barriersB
    for _, pos in ipairs(lower or {}) do
        local b = getTileItemById(pos, barrier)
        if (b.uid > 0) then
            doRemoveItem(b.uid)
            doSendMagicEffect(pos, EFFECT_POFF)
        end
    end
    for _, pos in ipairs(raise or {}) do
        if (getTileItemById(pos, barrier).uid <= 0) then
            clearTile(pos, gym, "The barrier came up where you stood!")
            doCreateItem(barrier, 1, pos)
            doSendMagicEffect(pos, EFFECT_TELEPORT)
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
        if (gym.bridgesA or gym.bridgesB) then
            doPlayerSendCancel(cid, __L(cid, "Clunk! The bridges swing round."))
        else
            doPlayerSendCancel(cid, __L(cid, "Clunk! The barriers switch over."))
        end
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
            doTransformItem(g.uid, gym.sink or GymPuzzles.LAVA)
            doSendMagicEffect(pos, gym.sink and EFFECT_POFF or EFFECT_FIRE)
        end
        clearTile(pos, gym, gym.sink and "The ground gives way again!" or "The lava flows back!")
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
    if (g.uid > 0 and g.actionid == GymPuzzles.LAVA_AID) then
        doRemoveItem(item.uid)
        doTransformItem(g.uid, gym.filled or GymPuzzles.FILLED)
        doSendMagicEffect(to, EFFECT_POFF)
        entry.sunk = true
        s.filled[key(to)] = to
        doPlayerSendCancel(cid, __L(cid, gym.sink and "The boulder drops into the crevice. You can cross here now!"
            or "The boulder sinks into the lava. You can cross here now!"))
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
    local _, gym = GymPuzzles.at(pos)
    if (item.itemid == GymPuzzles.PLANK or (gym and gym.bridge and item.itemid == gym.bridge)) then
        return
    end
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

-- A step onto a barrier: through if its trainer is beaten, else back where you came from
function GymPuzzles.gate(cid, pos, from)
    local _, gym = GymPuzzles.at(pos)
    if (not gym) then
        return
    end
    for _, g in ipairs(gym.gates or {}) do
        if (g.x == pos.x and g.y == pos.y and g.z == pos.z) then
            local trainer = GymTrainers[g.trainer]
            if (trainer and getCreatureStorage(cid, trainer.storage + 1) <= 1) then
                doTeleportThing(cid, from, true)
                doPlayerSendCancel(cid, string.format(__L(cid, "The barrier won't let you through until you beat %s."), g.trainer))
            end
            return
        end
    end
end

-- A step onto a switched barrier: back where you came from while it is up
function GymPuzzles.barrier(cid, pos, from)
    local _, gym = GymPuzzles.at(pos)
    if (gym and getTileItemById(pos, gym.barrier or GymPuzzles.BARRIER).uid > 0) then
        doTeleportThing(cid, from, true)
        doPlayerSendCancel(cid, __L(cid, "The way is shut. Find the switch."))
    end
end

local ARROWS = { [0] = { 0, -1 }, [1] = { 1, 0 }, [2] = { 0, 1 }, [3] = { -1, 0 } }

-- A step onto an arrow: on a tile its way after a moment (the next arrow takes it from there)
function GymPuzzles.arrow(cid, pos, aid)
    local d = ARROWS[aid - GymPuzzles.ARROW_AID]
    if (not d) then
        return
    end
    local at = { x = pos.x, y = pos.y, z = pos.z }
    local to = { x = pos.x + d[1], y = pos.y + d[2], z = pos.z }
    addEvent(function()
        if (not isPlayer(cid) or not same(getCreaturePosition(cid), at)) then
            return
        end
        if (isWalkable(cid, to)) then
            doTeleportThing(cid, to, true)
        end
    end, GymPuzzles.SLIDE_MS)
end

-- Thin ice: the tiles each trainer has cracked on this try, by gym
local thin = {}

function GymPuzzles.thinIce(cid, pos, from)
    local name, gym = GymPuzzles.at(pos)
    if (not name) then
        return
    end
    local t = thin[cid]
    local onIce = ground(from).actionid == GymPuzzles.THIN_AID
    if (not t or t.gym ~= name or not onIce) then
        t = { gym = name, cracked = {}, n = 0 }
        thin[cid] = t
    end
    local k = key(pos)
    if (t.cracked[k]) then
        thin[cid] = nil
        doSendMagicEffect(pos, EFFECT_POFF)
        GymPuzzles.toStart(cid, gym, "The ice cracked under you! Back to the entrance...")
        return
    end
    t.cracked[k] = true
    t.n = t.n + 1
    doSendMagicEffect(pos, EFFECT_ICE)
end

function GymPuzzles.thinGate(cid, pos, from)
    local name, gym = GymPuzzles.at(pos)
    if (not name) then
        return
    end
    for _, g in ipairs(gym.thinGates or {}) do
        if (same(g, pos)) then
            local t = thin[cid]
            local n = (t and t.gym == name) and t.n or 0
            if (n < g.tiles) then
                doTeleportThing(cid, from, true)
                doPlayerSendCancel(cid, string.format(__L(cid, "Crack every tile of the thin ice first (%d of %d)."), n, g.tiles))
            else
                thin[cid] = nil
            end
            return
        end
    end
end
