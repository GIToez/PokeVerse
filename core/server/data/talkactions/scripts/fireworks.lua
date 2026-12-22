-- /fireworks [seconds]   the New Year fireworks now, in every town and around trainers on the routes
--                        (default 60 seconds; NewYear.CONFIG.duration at midnight on January 1)
-- /fireworks stop        end them
function onSay(cid, words, param, channel)
	param = param:trim():lower()
	if (param == "stop") then
		NewYear.stopShow()
		doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, "Fireworks stopped.")
		return true
	end
	local seconds = tonumber(param) or 60
	seconds = math.max(5, math.min(seconds, 15 * 60))
	NewYear.startShow(seconds)
	doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, string.format("Fireworks for %d seconds in every town.", seconds))
	return true
end
