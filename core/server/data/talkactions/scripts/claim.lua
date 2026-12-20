-- !claim: sends the Discord giveaway items this account won and has not claimed yet to the
-- speaking character's PC inbox (110-discordGiveaways.lua). Only the speaker sees the answer.

local function say(cid, text)
    doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, text)
end

function onSay(cid, words, param, channel)
    if (not DiscordGiveaways or not DiscordGiveaways.isEnabled()) then
        say(cid, "Discord giveaways are not available on this server.")
        return true
    end

    local sent, waiting = DiscordGiveaways.claimAll(getPlayerAccountId(cid), getPlayerGUID(cid), getCreatureName(cid))
    if (#sent == 0 and waiting == 0) then
        say(cid, "You have no Discord giveaway prizes waiting. Win one in the PokeVerse Discord!")
    elseif (waiting > 0) then
        say(cid, string.format("%d prize%s could not be sent right now. Please try again later.", waiting,
            waiting == 1 and "" or "s"))
    end
    return true
end
