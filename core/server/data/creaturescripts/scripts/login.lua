local energyRegenCondition = createConditionObject(CONDITION_REGENERATION, -1, nil, 1000)
setConditionParam(energyRegenCondition, CONDITION_PARAM_MANAGAIN, 5)
setConditionParam(energyRegenCondition, CONDITION_PARAM_MANATICKS, 2000)

local voltagicEnergyRegenCondition = createConditionObject(CONDITION_REGENERATION, -1, nil, 1000)
setConditionParam(voltagicEnergyRegenCondition, CONDITION_PARAM_MANAGAIN, 10)
setConditionParam(voltagicEnergyRegenCondition, CONDITION_PARAM_MANATICKS, 2000)

local lowLevelEnergyRegenCondition = createConditionObject(CONDITION_REGENERATION, -1, nil, 1000)
setConditionParam(lowLevelEnergyRegenCondition, CONDITION_PARAM_MANAGAIN, 25)
setConditionParam(lowLevelEnergyRegenCondition, CONDITION_PARAM_MANATICKS, 2000)

local invulnerableCondition = createConditionObject(CONDITION_INVULNERABLE, 4 * 1000)

local checkFirstAchievment = true
local loginMessage = getConfigValue('loginMessage')

local events = {"onDeath", "onKill", "onGainExperience", "onAddContainerItem", "onRemoveContainerItem",
"onPrepareDeath", "onTarget", "onJoinChannel", "onReportBug", "onTradeRequestAccept", "onStatisticChange",
"onQuestInfo", "Mail", "GuildMotd", "Idle", "onAdvance", "onTextEdit", "onTalkChannel", "onLeaveChannel", "onTournamentStart", "onStaminaChange", "onCustomOutfit", "onOutfit", "ExtendedOpcode", "onLook", "beltDefense"}

if (getBooleanFromString(getConfigValue('advancedSave'))) then
    events[#events + 1] = "AdvancedSave"
end

ONLINE_TUTORS = {}

function onLogin(cid)
	local accountManager = getPlayerAccountManager(cid)
	if(accountManager == MANAGER_NONE) then
		for _, v in pairs(events) do
            registerCreatureEvent(cid, v)
        end
        doCreatureSetStorage(cid, playersStorages.playSessionStart, os.time())
        doPlayerRestoreForcedOutfit(cid)

        local lastLogin, str = getPlayerLastLoginSaved(cid), loginMessage
		if (lastLogin > 0) then
			doPlayerFixBagSlot(cid)
			doPlayerAddExtraBadgeSlots(cid)
			doPlayerSendTextMessage(cid, MESSAGE_STATUS_DEFAULT, str)
			str = string.format(__L(cid, "Your last visit was %s ago, on %s."), table.concat(string.timediff(os.time() - lastLogin, cid)), os.date("%a %b %d %X %Y", lastLogin))
		else
			
			--str = str .. " Please choose your outfit."
			--doPlayerSendOutfitWindow(cid)
			doPlayerEnsureStartingKit(cid)
			doPlayerAddExtraBadgeSlots(cid)
			-- Give start items
			if (getPlayerTown(cid) ~= 10 and getPlayerLevel(cid) == 1) then -- Isnt starting at beginner island
				local lockedBackpack = getPlayerItemById(cid, true, 13499)
				if (isItem(lockedBackpack)) then
					doTransformItem(lockedBackpack.uid, 12282)
				end
				doPlayerRemoveItem(cid, 13492, getPlayerItemCount(cid, 13492)) -- Empty Soul Ball
				doPlayerRemoveItem(cid, 13497, getPlayerItemCount(cid, 13497)) -- Special Small Stone

				--doPlayerAddMainItems(cid)
				--doCreatePokemonBall(cid, "soul", getPlayerFirstPokemon(cid), 5, nil, nil, 0, cid, false, 999999, nil, nil, nil, nil, nil, nil, nil,
				--	nil, nil, function(ball) setBallOriginalTrainer(ball, cid) end)
				doPlayerAddLevel(cid, 4)
				--setPlayerGotStarterPokemon(cid, true)
			else
				doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_ORANGE, "This is your first login on PokeVerse! Welcome! Remember that if you need help you can read the Wiki tab of the Pokepedia (press M) or ask in the Help channel.")
				doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_BLUE, "You are on the Beginner Island, a place made for new players. Talk to Professor Tommy to start your journey.")
				doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_RED, "You are not required to stay on this island. Anytime you want to leave, go to Professor Tommy and talk about 'skip beginner island', even though you are no pokemon he will give you one.")
			end
			
			--doPlayerAddTownMarks(cid, getTownName(getPlayerTown(cid)))
			--doPlayerSendTip(cid, TIP_IDS.WELCOME)
			doSendPlayerExtendedOpcode(cid, EXTENDED_IDS.GAMEPLAY_TUTORIAL_TEXT, string.format(__L(cid, "Hello %s! Welcome to PokeVerse, a world full of adventures and discoveries. Walk with W A S D or the arrow keys, or left-click the ground where you want to go."), getCreatureName(cid)))
			doSendPlayerExtendedOpcode(cid, EXTENDED_IDS.GAMEPLAY_TUTORIAL_IMAGE, "keyboard")
			--addEvent(function(cid)
				--if (isCreature(cid)) then
					--doPlayerPopupFYI(cid, "Use the arrow keys on your keyboard to move your character. Say \"Hi\" at the Default channel to the character ahead to start a dialogue.")
				--end
			--end, 10000, cid)
			--if (getPlayerTown(cid) == 34) then -- Tutorial Island
				--addEvent(function(cid)
					--if (isCreature(cid)) then
						--doPlayerSendTip(cid, TIP_IDS.WALK_TALK)
					--end
				--end, 15000, cid)
			--end
        end
		
		if (getPlayerTown(cid) == 34) then
			registerCreatureEvent(cid, "gameplayTutorial_onKill")
		end
		
		addEvent(function(cid)
			if (isCreature(cid)) then
				doPlayerOpenChannel(cid, CHANNEL_HELP)
				doPlayerOpenChannel(cid, getPlayerGameChatChannel(cid))
			end
		end, 500, cid)

		doPlayerEnsureBelt(cid)
		doPlayerEnforcePokemonLimit(cid)

		doPlayerSendTextMessage(cid, MESSAGE_STATUS_DEFAULT, "If you need some help, read the Wiki tab of the Pokepedia (press M) or ask in the Help channel.")
		doPlayerSendTextMessage(cid, MESSAGE_STATUS_DEFAULT, str)

        doPlayerRemoveFrontierBalls(cid)
		doPlayerRemoveEpicBalls(cid)
    setPlayerColosseumArenaPaid(cid, false)
        doPlayerReset(cid)

        if (not isPremium(cid)) then
            if (isSurfing(cid)) then
                setSurfingStatus(cid, false)
                doTeleportThing(cid, getTownTemplePosition(getPlayerTown(cid)))

            elseif (isFlying(cid)) then
                setFlyingStatus(cid, false)
                doTeleportThing(cid, getTownTemplePosition(getPlayerTown(cid)))
				
			elseif (isLevitating(cid)) then
                setLevitatingStatus(cid, false)
                doTeleportThing(cid, getTownTemplePosition(getPlayerTown(cid)))

            elseif (isDiving(cid)) then
                setDivingStatus(cid, false)
                doTeleportThing(cid, getTownTemplePosition(getPlayerTown(cid)))
            end

            if (isUnderwater(cid)) then
                OxygenMask.doPlayerUnlock(cid)
                setUnderwaterStatus(cid, false)
                doTeleportThing(cid, getTownTemplePosition(getPlayerTown(cid)))
            end
        end
		
		-- still on your Pokemon: mark it in use on the Poke bar once it's filled, so Order can get you off
		addEvent(function() if (isPlayer(cid)) then doPlayerMarkMountOnBar(cid) end end, 2000)
		if (isRiding(cid) or isSurfing(cid) or isDiving(cid)) then
            doPlayerUpdateOutfit(cid)

		elseif (isFlying(cid) or isLevitating(cid)) then
			for i, unsetTilePosition in ipairs(getUnsetTilesArroundPosition(getCreaturePosition(cid))) do
				doCreateTileInPosition(VOID_TILE_ID, unsetTilePosition)
			end
			doPlayerUpdateOutfit(cid)
		end

        if (getPlayerMasteryDungeon(cid) > 0) then
            doTeleportThing(cid, getTownTemplePosition(getPlayerTown(cid)))
            setPlayerMasteryDungeon(cid, 0)
        end

        ExpBoost.onLogin(cid)
        Analyser.onLogin(cid)
        MegaEvolution.onLogin(cid)
        PokemonAddon.onLogin(cid)
        doExtraExpRateCheck(cid)
        ServerExpEvent.onLogin(cid)
        Daycare.onLogin(cid)
        Bank.onLogin(cid)
        PokeTrader.onLogin(cid)
        EventShop.onLogin(cid)
        PokemonShop.onLogin(cid)
        Hints.onLogin(cid)
        ShinyEvent.onLogin(cid)
        DiscordBoostPerks.onLogin(cid)
        if (DiscordGiveaways) then
            addEvent(function()
                if (isPlayer(cid)) then
                    DiscordGiveaways.onLogin(cid)
                end
            end, 3000)
        end
        EventCalendar.onLogin(cid)
        doExtraLootRateCheck(cid)
        doExtraCatchRateCheck(cid)
        doExtraEggRateCheck(cid)
        doAddCondition(cid, (doMasteryAdvantageCheck(cid, MASTERY_ADVANTAGES.PASSIVE_ENERGY_REGENERATION) and
                voltagicEnergyRegenCondition or (getPlayerLevel(cid) > 30 and energyRegenCondition or
                lowLevelEnergyRegenCondition)))

        local loss = getConfigValue('deathLostPercent')
        if(loss ~= nil) then
            doPlayerSetLossPercent(cid, PLAYERLOSS_EXPERIENCE, loss * 10)
        end

        doPlayerCheckTms(cid) -- TODO: Remove it after TS or no
        PokemonStats.onLogin(cid)
        Tasks.onLogin(cid)

        if (checkFirstAchievment) then
            addEvent(function(cid)
                if (isCreature(cid)) then
                    doPlayerAchievementCheck(cid, ACHIEVEMENT_IDS.SERVER_FIRST)
                end
                checkFirstAchievment = nil
            end, 500, cid)
        end

        doPlayerAchievementCheck(cid, ACHIEVEMENT_IDS.HOUSE)
        doPlayerAchievementCheck(cid, ACHIEVEMENT_IDS.PREMIUM_ACCOUNT)
        doPlayerAchievementCheck(cid, ACHIEVEMENT_IDS.JOIN_GUILD)
		if (not getTilePzInfo(getCreaturePosition(cid)) and not isGamemaster(cid)) then
			doAddCondition(cid, invulnerableCondition)
		end
		addEvent(function(cid) if (isCreature(cid)) then doPlayerSendWindowsData(cid) end end, 500, cid)
		
		if (getPlayerBlockLogout(cid)) then
			doTeleportThing(cid, TRADE_ROOM_POSITION, false)
            setPlayerBlockLogout(cid, false)
        end
		
		if (getPlayerAutoLootSave(cid)) then
			setPlayerAutoLoot(cid, true)
		end

		PC.onLogin(cid)
		Pokepedia.onLogin(cid)
		addEvent(doPokedexCreditOwned, 2000, cid)
		Vocations.onLogin(cid)
		TrainerCard.onLogin(cid)
		Admin.onLogin(cid)
		Quests.onLogin(cid)
		EvolutionBadge.onLogin(cid)
		addEvent(GTS.onLogin, 3000, cid)

	elseif(accountManager == MANAGER_NAMELOCK) then
		doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_ORANGE, "Hello, it appears that your character has been namelocked, what would you like as your new name?")

	elseif(accountManager == MANAGER_ACCOUNT) then
		doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_ORANGE, "Hello, type 'account' to manage your account and if you want to start over then type 'cancel'.")

	else
		doPlayerSendTextMessage(cid, MESSAGE_STATUS_CONSOLE_ORANGE, "Hello, type 'account' to create an account or type 'recover' to recover an account.")
	end

	WarpStyles.play(cid, "login")
	
	if (isTutor(cid)) then
		ONLINE_TUTORS[getPlayerGUID(cid)] = true
	
	elseif (isGamemaster(cid)) then
		addEvent(function(cid)
			if (isCreature(cid)) then
				doPlayerOpenChannel(cid, CHANNEL_HELP)
				doPlayerOpenChannel(cid, CHANNEL_GAMECHAT_PTBR)
				doPlayerOpenChannel(cid, CHANNEL_GAMECHAT_ENUS)
				doPlayerOpenChannel(cid, CHANNEL_RULE_VIOLATIONS)
			end
		end, 500, cid)
	end

	return true
end
