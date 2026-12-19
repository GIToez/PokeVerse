-- Gym leader duels: the intro and victory banners in the client (game_gymbattle), sent as JSON on
-- EXTENDED_IDS.GYM:
--   {type = "intro", key, name, gym, title, element, badge, quote, look}
--   {type = "victory", key, name, gym, title, element, badge, quote, look}
-- key names the leader's portrait and badge icon in the client. NpcBattle sends them for the NPCs
-- listed here that give a badge.

GymLeaders = {}

GymLeaders.LEADERS = {
    ["Brock"] = { key = "brock", gym = "Pewter City Gym", title = "The Rock-Solid Pokemon Trainer",
        element = ELEMENT_ROCK, badge = BADGES.BOULDER,
        intro = "My defense is as hard as stone. Let's see you crack it!",
        victory = "You broke through my rock-hard defense... The Boulder Badge is yours!" },
    ["Misty"] = { key = "misty", gym = "Cerulean City Gym", title = "The Tomboyish Mermaid",
        element = ELEMENT_WATER, badge = BADGES.CASCADE,
        intro = "My water Pokemon are going to wash you right out of my gym!",
        victory = "Wow, you're too much! Fine, take the Cascade Badge!" },
    ["Lt. Surge"] = { key = "ltsurge", gym = "Vermilion City Gym", title = "The Lightning American",
        element = ELEMENT_ELECTRIC, badge = BADGES.THUNDER,
        intro = "Hey kid! Electric Pokemon saved me in the war. They'll zap you just the same!",
        victory = "Whoa! You're the real deal, kid! Take the Thunder Badge!" },
    ["Erika"] = { key = "erika", gym = "Celadon City Gym", title = "The Nature-Loving Princess",
        element = ELEMENT_GRASS, badge = BADGES.RAINBOW,
        intro = "I'm afraid my grass Pokemon will not wilt so easily.",
        victory = "Oh my, I concede defeat... Please accept the Rainbow Badge." },
    ["Koga"] = { key = "koga", gym = "Fuchsia City Gym", title = "The Poisonous Ninja Master",
        element = ELEMENT_POISON, badge = BADGES.SOUL,
        intro = "A ninja's poison strikes before you ever see it coming!",
        victory = "Humph! You have proven your worth. Take the Soul Badge!" },
    ["Sabrina"] = { key = "sabrina", gym = "Saffron City Gym", title = "The Master of Psychic Pokemon",
        element = ELEMENT_PSYCHIC, badge = BADGES.MARSH,
        intro = "I foresaw your arrival. I also foresaw your defeat.",
        victory = "This loss... I did not see it coming. The Marsh Badge is yours." },
    ["Blaine"] = { key = "blaine", gym = "Cinnabar Island Gym", title = "The Hotheaded Quiz Master",
        element = ELEMENT_FIRE, badge = BADGES.VOLCANO,
        intro = "Hah! I hope you brought Burn Heal, because my fire burns hot!",
        victory = "I have burnt out! You've earned the Volcano Badge!" },
    ["Giovanni"] = { key = "giovanni", gym = "Viridian City Gym", title = "The Self-Proclaimed Strongest Trainer",
        element = ELEMENT_GROUND, badge = BADGES.EARTH,
        intro = "So you've come this far. Now face the strongest trainer in Kanto!",
        victory = "Ha! That was a truly intense battle. Take the Earth Badge, you have earned it." },
    -- Johto (the halls: scripts/mapper/build_gyms.py)
    ["Falkner"] = { key = "falkner", gym = "Violet City Gym", title = "The Elegant Master of Flying Pokemon",
        element = ELEMENT_FLYING, badge = BADGES.ZEPHYR,
        intro = "People say you can clip flying-type Pokemon's wings with a jolt of electricity... I won't allow such insults!",
        victory = "...Darn! My dad's cherished bird Pokemon... All right. Take this. It's the official Pokemon League Zephyr Badge." },
    ["Bugsy"] = { key = "bugsy", gym = "Azalea Town Gym", title = "The Walking Bug Pokemon Encyclopedia",
        element = ELEMENT_BUG, badge = BADGES.HIVE,
        intro = "My research says my bugs will win. Let me show you what I've learned!",
        victory = "Whoa, amazing! You're an expert on Pokemon! Here, take the Hive Badge." },
    ["Whitney"] = { key = "whitney", gym = "Goldenrod City Gym", title = "The Incredibly Pretty Girl",
        element = ELEMENT_NORMAL, badge = BADGES.PLAIN,
        intro = "You want to battle? I'm warning you, I'm good!",
        victory = "Waaah! ...Sniff... Fine, here's the Plain Badge. You were really good..." },
    ["Morty"] = { key = "morty", gym = "Ecruteak City Gym", title = "The Mystic Seer of the Future",
        element = ELEMENT_GHOST, badge = BADGES.FOG,
        intro = "I've trained here so I can see that legendary Pokemon. Now, I'll see what you're made of!",
        victory = "I'm not good enough yet... All right, this badge is yours. The Fog Badge." },
    ["Chuck"] = { key = "chuck", gym = "Cianwood City Gym", title = "His Roaring Fists Do the Talking",
        element = ELEMENT_FIGHT, badge = BADGES.STORM,
        intro = "Watch this! Urggh! ...Oooarrgh! There! Scared now, are you?",
        victory = "Wha? Huh? I lost? How about that! You're worthy of the Storm Badge!" },
    ["Jasmine"] = { key = "jasmine", gym = "Olivine City Gym", title = "The Steel-Clad Defense Girl",
        element = ELEMENT_STEEL, badge = BADGES.MINERAL,
        intro = "...Um... May I begin?",
        victory = "...Well done... That was a great battle. Here, the Mineral Badge." },
    ["Pryce"] = { key = "pryce", gym = "Mahogany Town Gym", title = "The Teacher of Winter's Harshness",
        element = ELEMENT_ICE, badge = BADGES.GLACIER,
        intro = "Since I am your elder, let me show you what I mean.",
        victory = "Ah, I am impressed by your prowess. With your strong will, you will overcome all life's obstacles. You are worthy of the Glacier Badge!" },
    ["Clair"] = { key = "clair", gym = "Blackthorn City Gym", title = "The Blessed User of Dragon Pokemon",
        element = ELEMENT_DRAGON, badge = BADGES.RISING,
        intro = "Do you still want to take me on? ...Fine. Let's do it! As a Gym Leader, I will use my full power against any opponent!",
        victory = "I lost? I don't believe it... Fine. Here's the Rising Badge. You've earned it." },
}

-- The rest of the leaders' banners come with their gyms (lib/ps/config/gyms.lua, build_gyms.py)
for name, b in pairs(GymBanners or {}) do
    if (not GymLeaders.LEADERS[name]) then
        GymLeaders.LEADERS[name] = { key = b.key, gym = b.gym, title = b.title, element = _G[b.element],
            badge = BADGES[b.badge], intro = b.intro, victory = b.victory }
    end
end

function GymLeaders.get(npcName, rewardBadge)
    local leader = GymLeaders.LEADERS[npcName]
    if (leader and rewardBadge and leader.badge == rewardBadge) then
        return leader
    end
    return nil
end

function GymLeaders.send(cid, kind, npcName, npcUid)
    local leader = GymLeaders.LEADERS[npcName]
    if (not leader or not isPlayer(cid) or not getPlayerUsingOtClient(cid)) then
        return
    end

    local outfit = isCreature(npcUid) and getCreatureOutfit(npcUid) or nil
    doSendPlayerExtendedOpcode(cid, EXTENDED_IDS.GYM, JSON.encode({
        type = kind,
        key = leader.key,
        name = npcName,
        gym = __L(cid, leader.gym),
        title = __L(cid, leader.title),
        element = leader.element,
        badge = leader.badge.name,
        quote = __L(cid, kind == "victory" and leader.victory or leader.intro),
        look = outfit and outfit.lookType or nil
    }))
end
