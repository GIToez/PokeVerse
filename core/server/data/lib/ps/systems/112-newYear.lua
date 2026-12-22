-- New Year fireworks: at midnight server time on January 1 every town lights up with fireworks for
-- a few minutes, and so does the sky around every trainer who is out on a route or in a cave. A
-- warning goes out five minutes and one minute before, then a countdown from ten.
--
-- NewYear.onThink() runs every second (EventCalendar.onThink). The daily restart must not be at
-- midnight (LIVE_DAILY_RESTART_TIME, /restart daily) or it would cut the show.
-- Staff: /fireworks [seconds] starts a show now (talkactions/scripts/fireworks.lua).

if (NewYear) then
    return
end

NewYear = {}

NewYear.CONFIG = {
    duration = 5 * 60,  -- seconds of fireworks
    tick = 600,         -- ms between bursts
    townRadius = 12,    -- tiles around a town's temple
    townBursts = 3,     -- bursts a town each tick
    playerRadius = 7,   -- tiles around a trainer outside the towns
    townRange = 40,     -- a trainer closer than this to a temple already sees the town's show
}

local EFFECTS = { EFFECT_FIREWORK_RED, EFFECT_FIREWORK_BLUE, EFFECT_FIREWORK_YELLOW }

local showUntil = 0
local lastSaid = nil -- the last warning or countdown number said, so a second isn't said twice

local function burst(center, radius)
    local pos = { x = center.x + math.random(-radius, radius), y = center.y + math.random(-radius, radius), z = center.z }
    doSendMagicEffect(pos, EFFECTS[math.random(1, #EFFECTS)])
end

local function nearTown(pos, zones)
    for _, zone in ipairs(zones) do
        if (zone.pos.z == pos.z and math.max(math.abs(zone.pos.x - pos.x), math.abs(zone.pos.y - pos.y)) <= NewYear.CONFIG.townRange) then
            return true
        end
    end
    return false
end

local function tick()
    if (os.time() >= showUntil) then
        showUntil = 0
        return
    end
    local config = NewYear.CONFIG
    local zones = Weather.getZones()
    for _, zone in ipairs(zones) do
        for _ = 1, config.townBursts do
            burst(zone.pos, config.townRadius)
        end
    end
    for _, pid in ipairs(getPlayersOnline()) do
        local pos = getCreaturePosition(pid)
        if (pos and not nearTown(pos, zones)) then
            burst(pos, config.playerRadius)
        end
    end
    addEvent(tick, config.tick)
end

function NewYear.isShowing()
    return showUntil > os.time()
end

-- Starts the fireworks now, for seconds (the configured length by default)
function NewYear.startShow(seconds)
    local running = NewYear.isShowing()
    showUntil = os.time() + (seconds or NewYear.CONFIG.duration)
    if (not running) then
        tick()
    end
end

function NewYear.stopShow()
    showUntil = 0
end

local function say(key, text, class, announcement)
    if (lastSaid == key) then
        return
    end
    lastSaid = key
    if (class == MESSAGE_EVENT_ADVANCE) then
        for _, pid in ipairs(getPlayersOnline()) do
            doPlayerSendTextMessage(pid, MESSAGE_EVENT_ADVANCE, text)
        end
    else
        doBroadcastMessage(text, class, announcement)
    end
end

function NewYear.onThink(now)
    now = now or os.time()
    local t = os.date("*t", now)
    if (t.month == 12 and t.day == 31 and t.hour == 23) then
        local nextYear = t.year + 1
        if (t.min == 55) then
            say("5min", string.format("%d is 5 minutes away: fireworks in every town at midnight!", nextYear), MESSAGE_STATUS_WARNING,
                { category = "event", title = "Fireworks at midnight", text = "Every town lights up at midnight. Happy New Year!" })
        elseif (t.min == 59 and t.sec < 50) then
            say("1min", string.format("One minute to %d!", nextYear), MESSAGE_STATUS_WARNING,
                { category = "event", title = "One minute to " .. nextYear, text = "The fireworks start at midnight." })
        elseif (t.min == 59) then
            say("count" .. (60 - t.sec), tostring(60 - t.sec) .. "...", MESSAGE_EVENT_ADVANCE)
        end
    elseif (t.month == 1 and t.day == 1 and t.hour == 0 and t.min < 2 and lastSaid ~= "year" .. t.year) then
        lastSaid = "year" .. t.year
        doBroadcastMessage(string.format("Happy New Year %d!", t.year), MESSAGE_STATUS_WARNING,
            { category = "event", title = "Happy New Year " .. t.year .. "!", text = "Fireworks in every town. Thanks for playing PokeVerse!" })
        for _, pid in ipairs(getPlayersOnline()) do
            doPlayerSendTextMessage(pid, MESSAGE_EVENT_ADVANCE, string.format("Happy New Year %d!", t.year))
        end
        NewYear.startShow(NewYear.CONFIG.duration - (t.min * 60 + t.sec))
    end
end
