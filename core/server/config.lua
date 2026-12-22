-- The Forgotten Server Config

	-- Account manager
	accountManager = false
	namelockManager = true
	newPlayerChooseVoc = false
	newPlayerSpawnPosX = 5000
	newPlayerSpawnPosY = 806
	newPlayerSpawnPosZ = 6
	newPlayerTownId = 34
	newPlayerLevel = 1
	newPlayerMagicLevel = 0
	generateAccountNumber = false

	-- Unjustified kills
	-- NOTE: *Banishment and *BlackSkull variables are >summed up<
	-- (dailyFragsToRedSkull + dailyFragsToBanishment) with their
	-- *RedSkull equivalents.
	-- Auto banishing works only if useBlackSkull set to negative.
	-- advancedFragList is not advised if you use huge frags
	-- requirements.
	redSkullLength = 30 * 24 * 60 * 60
	blackSkullLength = 45 * 24 * 60 * 60
	dailyFragsToRedSkull = 3
	weeklyFragsToRedSkull = 5
	monthlyFragsToRedSkull = 10
	dailyFragsToBlackSkull = dailyFragsToRedSkull
	weeklyFragsToBlackSkull = weeklyFragsToRedSkull
	monthlyFragsToBlackSkull = monthlyFragsToRedSkull
	dailyFragsToBanishment = dailyFragsToRedSkull
	weeklyFragsToBanishment = weeklyFragsToRedSkull
	monthlyFragsToBanishment = monthlyFragsToRedSkull
	blackSkulledDeathHealth = 40
	blackSkulledDeathMana = 0
	useBlackSkull = true
	useFragHandler = true
	advancedFragList = false

	-- Banishments
	-- violationNameReportActionType 1 = just a report, 2 = name lock, 3 = player banishment
	-- killsBanLength works only if useBlackSkull option is disabled.
	notationsToBan = 3
	warningsToFinalBan = 4
	warningsToDeletion = 5
	banLength = 10 * 24 * 60 * 60
	killsBanLength = 7 * 24 * 60 * 60
	finalBanLength = 30 * 24 * 60 * 60
	ipBanishmentLength = 1 * 24 * 60 * 60
	broadcastBanishments = true
	maxViolationCommentSize = 200
	violationNameReportActionType = 2
	autoBanishUnknownBytes = false

	-- Battle
	-- NOTE: showHealingDamageForMonsters inheritates from showHealingDamage.
	-- loginProtectionPeriod is the famous Tibia anti-magebomb system.
	-- deathLostPercent set to nil enables manual mode.
	worldType = "no-pvp"
	protectionLevel = 1
	pvpTileIgnoreLevelAndVocationProtection = true
	pzLocked = 5 * 1000
	huntingDuration = 60 * 1000
	criticalHitChance = 0
	criticalHitMultiplier = 0
	displayCriticalHitNotify = false
	removeWeaponAmmunition = true
	removeWeaponCharges = true
	removeRuneCharges = true
	whiteSkullTime = 60 * 60 * 1000
	noDamageToSameLookfeet = false
	showHealingDamage = true
	showHealingDamageForMonsters = true
	fieldOwnershipDuration = 5 * 1000
	stopAttackingAtExit = false
	oldConditionAccuracy = false
	loginProtectionPeriod = 10 * 1000
	deathLostPercent = 5
	stairhopDelay = 1 * 1000
	pushCreatureDelay = 2 * 1000
	deathContainerId = 1987
	gainExperienceColor = 66
	addManaSpentInPvPZone = true
	squareColor = 0
	allowFightback = true

	-- Connection config
	worldId = 1
	ip = "127.0.0.1"
	bindOnlyConfiguredIpAddress = true
	loginPort = 7564
	gamePort = 8548
	adminPort = 7180
	statusPort = 7190
	loginTries = 10
	retryTimeout = 5 * 1000
	loginTimeout = 60 * 1000
	maxPlayers = 100
	maxCharactersPerAccount = 3
	motd = "Welcome to PokeVerse!"
	displayOnOrOffAtCharlist = false
	onePlayerOnlinePerAccount = true
	allowClones = false
	-- world name shown on the character list; live servers set it with the LIVE_SERVER_NAME variable
	serverName = "LeafGreen"
	loginMessage = "Welcome to PokeVerse! Train your Pokemon, complete quests and explore every city."
	statusTimeout = 5 * 60 * 1000
	replaceKickOnLogin = true
	forceSlowConnectionsToDisconnect = false
	loginOnlyWithLoginServer = false
	premiumPlayerSkipWaitList = false

	-- Database
	-- NOTE: sqlFile is used only by sqlite database, and sqlKeepAlive by mysql database.
	-- To disable sqlKeepAlive such as mysqlReadTimeout use 0 value.
	sqlType = "mysql"
	sqlHost = "127.0.0.1"
	sqlPort = 3307
	sqlUser = "pokeverse"
	sqlPass = "pokeverse"
	sqlDatabase = "pokeverse"
	sqlFile = ""
	sqlKeepAlive = 0
	mysqlReadTimeout = 10
	mysqlWriteTimeout = 10
	encryptionType = "sha256"

	-- Login security
	-- NOTE: passwords are stored salted (PBKDF2-SHA256, passwordHashIterations rounds). Accounts with an
	-- older encryptionType hash are rehashed the next time they log in.
	-- loginLockoutAttempts wrong passwords in a row lock the account for loginLockoutMinutes (0 attempts: never).
	-- rsaKeyFile holds the private login key (p, q and d, one per line; the live server writes it from the
	-- GitHub secret POKEVERSE_RSA_PRIVATE_KEY). Without it the server uses the open OpenTibia key, which the
	-- client uses for local and LAN addresses only.
	passwordHashIterations = 60000
	loginLockoutAttempts = 10
	loginLockoutMinutes = 15
	rsaKeyFile = ""

	-- Account emails
	-- NOTE: emailRequired: new accounts verify an email with a 6-digit code before they can play, and older
	-- accounts without one get emailGraceDays to add it. Codes, password resets and change notices are sent
	-- through smtpHost (Gmail: smtp.gmail.com, port 587, smtpStartTls, an App Password); without smtpHost
	-- they are printed in the server console. smtpCaFile replaces the system certificates (tests only).
	-- The live server writes these from GMAIL_ADDRESS and GMAIL_APP_PASSWORD (docs/live-server.md).
	emailRequired = false
	emailGraceDays = 7
	smtpHost = ""
	smtpPort = 587
	smtpStartTls = true
	smtpUser = ""
	smtpPassword = ""
	smtpFrom = ""
	smtpFromName = "PokeVerse"
	smtpCaFile = ""

	-- Buying Verse Orbs with PayPal (docs/payments.md)
	-- NOTE: paymentsUrl is the address of the payment service (core/payments/payments.py) that the Store's
	-- Buy Verse Orbs button opens; empty hides the button. The live server sets https://account.pokeverse.quest.
	paymentsUrl = ""

	-- Deathlist
	deathListEnabled = false
	deathListRequiredTime = 1 * 60 * 1000
	deathAssistCount = 19
	maxDeathRecords = 5

	-- Guilds
	ingameGuildManagement = true
	levelToFormGuild = 30
	premiumDaysToFormGuild = 0
	guildNameMinLength = 4
	guildNameMaxLength = 20

	-- Highscores
	highscoreDisplayPlayers = 15
	updateHighscoresAfterMinutes = 60

	-- Houses
	buyableAndSellableHouses = true
	houseNeedPremium = true
	bedsRequirePremium = true
	levelToBuyHouse = 25
	housesPerAccount = 1
	houseRentAsPrice = false
	housePriceAsRent = true
	housePriceEachSquare = 50
	houseRentPeriod = "weekly"
	houseCleanOld = 60 * 60 * 24 * 45
	guildHalls = true

	-- Item usage
	timeBetweenActions = 200
	timeBetweenExActions = 1000
	hotkeyAimbotEnabled = true

	-- Map
	-- NOTE: storeTrash costs more memory, but will perform alot faster cleaning.
	mapName = "map"
	mapAuthor = "Unknown"
	randomizeTiles = false
	storeTrash = true
	cleanProtectedZones = true
	mailboxDisabledTowns = "-1"

	-- Process
	-- NOTE: defaultPriority works only on Windows and niceLevel on *nix
	-- coresUsed are seperated by comma cores ids used by server process,
	-- default is -1, so it stays untouched (automaticaly assigned by OS).
	defaultPriority = "high"
	niceLevel = 5
	coresUsed = "0"

	-- Startup
	optimizeDatabaseAtStartup = false
	removePremiumOnInit = false
	confirmOutdatedVersion = false

	-- Spells
	formulaLevel = 5.0
	formulaMagic = 1.0
	bufferMutedOnSpellFailure = false
	spellNameInsteadOfWords = false
	emoteSpells = false

	-- Outfits
	allowChangeOutfit = true
	allowChangeColors = true
	allowChangeAddons = true
	disableOutfitsForPrivilegedPlayers = false
	addonsOnlyPremium = true

	-- Miscellaneous
	-- NOTE: promptExceptionTracerErrorBox works only with precompiled support feature,
	-- called "exception tracer" (__EXCEPTION_TRACER__ flag).
	dataDirectory = "data/"
	bankSystem = true
	displaySkillLevelOnAdvance = false
	promptExceptionTracerErrorBox = true
	separateViplistPerCharacter = false
	maximumDoorLevel = 500
	maxMessageBuffer = 8

	-- Saving-related
	-- useHouseDataStorage usage may be found at README.
	saveGlobalStorage = true
	useHouseDataStorage = false
	storePlayerDirection = false

	-- Loot
	-- monsterLootMessage 0 to disable, 1 - only party, 2 - only player, 3 - party or player (like Tibia's)
	checkCorpseOwner = true
	monsterLootMessage = 3
	monsterLootMessageType = 25

	-- Ghost mode
	ghostModeInvisibleEffect = false
	ghostModeSpellEffects = true

	-- Limits
	idleWarningTime = 15 * 60 * 1000
	idleKickTime = 20 * 60 * 1000
	expireReportsAfterReads = 1
	playerQueryDeepness = 2
	maxItemsPerPZTile = 0
	maxItemsPerHouseTile = 0

	-- Premium-related
	freePremium = false
	premiumForPromotion = true

	-- Blessings
	-- NOTE: blessingReduction* regards items/containers loss.
	-- eachBlessReduction is how much each bless reduces the experience/magic/skills loss.
	blessingOnlyPremium = false
	blessingReductionBase = 30
	blessingReductionDecreament = 5
	eachBlessReduction = 8

	-- Rates
	-- NOTE: experienceStages configuration is located in data/XML/stages.xml.
	-- rateExperienceFromPlayers 0 to disable.
	experienceStages = true
	rateExperience = 1.0
	rateExperienceFromPlayers = 0
	rateSkill = 1.0
	rateMagic = 1.0
	rateLoot = 1.0
	rateSpawn = 1

	-- Monster rates
	rateMonsterHealth = 1.0
	rateMonsterMana = 1.0
	rateMonsterAttack = 1.0
	rateMonsterDefense = 1.0

	-- Experience from players
	-- NOTE: min~Threshold* set to 0 will disable the minimum threshold:
	-- player will gain experience from every lower leveled player.
	-- max~Threshold* set to 0 will disable the maximum threshold:
	-- player will gain experience from every higher leveled player.
	minLevelThresholdForKilledPlayer = 0.9
	maxLevelThresholdForKilledPlayer = 1.1

	-- Stamina
	-- NOTE: Stamina is stored in miliseconds, so seconds are multiplied by 1000.
	-- rateStaminaHits multiplies every hit done a creature, which are later
	-- multiplied by player attack speed.
	-- rateStaminaGain is divider of every logged out second, eg:
	-- 60000 / 3 = 20000 milliseconds, what gives 20 stamina seconds for 1 minute being logged off.
	-- rateStaminaThresholdGain is divider for the premium stamina.
	-- staminaRatingLimitTop (minutes): above it, logged-off stamina comes back rateStaminaThresholdGain times slower.
	-- The experience bonus of each stamina level is in Player::getStaminaExperienceRate.
	rateStaminaLoss = 1
	rateStaminaGain = 3
	rateStaminaThresholdGain = 12
	staminaRatingLimitTop = 41 * 60

	-- Party
	-- NOTE: experienceShareLevelDifference is float number.
	-- experienceShareLevelDifference is highestLevel * value
	experienceShareRadiusX = 30
	experienceShareRadiusY = 30
	experienceShareRadiusZ = 1
	experienceShareLevelDifference = 2 / 3
	extraPartyExperienceLimit = 20
	extraPartyExperiencePercent = 50
	experienceShareActivity = 2 * 60 * 1000

	-- Global save
	-- NOTE: globalSaveHour means like 03:00, not that it will save every 3 hours,
	-- if you want such a system please check out data/globalevents/globalevents.xml.
	globalSaveEnabled = false
	globalSaveHour = 5
	shutdownAtGlobalSave = true
	cleanMapAtGlobalSave = true

	-- Spawns
	deSpawnRange = 2
	deSpawnRadius = 25

	-- Summons
	maxPlayerSummons = 1
	teleportAllSummons = true
	teleportPlayerSummons = true

	-- Status
	ownerName = "PokeVerse"
	ownerEmail = ""
	url = "https://gitoez.github.io/PokeVerse-Clients/"
	location = "EUA"
	displayGamemastersWithOnlineCommand = false

	-- Logs
	-- NOTE: This kind of logging does not work in GUI version.
	-- For such, please compile the software with __GUI_LOGS__ flag.
	adminLogsEnabled = true
	displayPlayersLogging = true
	prefixChannelLogs = ""
	runFile = ""
	outLogName = ""
	errorLogName = ""
	truncateLogsOnStartup = false

	-- PokeVerse
	shinyAppearChance = 8192
	deathLossExperience = false
	deathProtection = 20 -- Death loss experience after this level
    updateHighscores = false
    rateCatch = 1.0
	advancedSave = false
	disconnectAtExit = true
	defaultTownId = 3 -- Cerulean
	logMapItems = false

	-- Discord bridge (PokeVerse-Discord companion bot), see docs/discord-bridge.md.
	-- Disabled by default. The secret must be at least 16 characters and must be the
	-- same value configured in the bot. Put real secrets in config.local.lua (next to
	-- this file, never committed) instead of editing them here.
	-- NOTE: discordBridgeAllowRemote = false keeps the bridge on loopback addresses only.
	discordBridgeEnabled = false
	discordBridgeHost = "127.0.0.1"
	discordBridgePort = 7199
	discordBridgeSecret = ""
	discordBridgeQueueSize = 2000
	discordBridgeAllowRemote = false
	-- Admin-only login/logout events for the bot's private #player-activity channel.
	-- discordBridgeSessionIps = false leaves IP addresses out of those events.
	discordBridgePlayerSessions = true
	discordBridgeSessionIps = true
	-- Discord account linking (!discord link in game, /link in Discord).
	discordBridgeAccountLinking = true
	-- Verse Orbs for server boosters with a linked account (needs account linking). Every
	-- completed 7 days of continuous boosting pays Weekly, every LoyaltyEvery-th week adds
	-- Loyalty and every YearlyEvery-th week adds Yearly (0 turns a bonus off). Loyalty weeks also
	-- add the community bonus: +1 per CommunityEvery server boosts, at most CommunityMax.
	discordBridgeBoosterRewards = true
	discordBridgeBoosterWeekly = 1
	discordBridgeBoosterLoyaltyEvery = 4
	discordBridgeBoosterLoyalty = 1
	discordBridgeBoosterYearlyEvery = 52
	discordBridgeBoosterYearly = 15
	discordBridgeBoosterCommunityEvery = 5
	discordBridgeBoosterCommunityMax = 5
	-- Server boost perks for everyone online, by the Discord server's boost level (the bot sends
	-- it; the last level is kept across restarts). Each level keeps the perks below it.
	discordBridgeBoostPerks = true
	discordBridgeBoostPerkExpPercent = 5 -- level 1 and up: kill experience
	discordBridgeBoostPerkCatchPercent = 5 -- level 2 and up: catch chance (a multiplier, 40% becomes 42%)
	discordBridgeBoostPerkShinyPercent = 10 -- level 3: shiny chance (1 in 4,096 becomes about 1 in 3,724)
	-- In-game Counselor (Tutor+) and Staff (Gamemaster+) channels with the bot's private rooms.
	discordBridgeStaffChat = true
	-- Giveaways the Discord bot runs for members with a linked account (needs account linking).
	-- Entering needs a character at MinLevel and logins on MinDays different days (a giveaway can ask
	-- for other values); staff never win. A prize is at most MaxOrbs Verse Orbs or MaxItems items.
	-- The Discord bot's leaderboards (#leaderboards, /leaderboard): weekly counts and the weekly prizes
	-- (paid through the giveaways, so they need discordBridgeGiveaways for the prizes).
	discordBridgeLeaderboards = true
	discordBridgeGiveaways = true
	discordBridgeGiveawayMinLevel = 20
	discordBridgeGiveawayMinDays = 3
	discordBridgeGiveawayMaxOrbs = 500
	discordBridgeGiveawayMaxItems = 100
	-- tell the trainers in the game when a giveaway starts, ends soon and ends, with the invite below
	discordBridgeGiveawayNotices = true
	discordInviteUrl = "https://discord.gg/P88WNBB56E"

	-- Daily game server restart with in-game warnings (30, 15, 10, 5 and 1 minutes, then 30 and
	-- 10 seconds). Players, Pokemon, items and the world are saved before the server stops;
	-- systemd starts it again (live server only, see docs/live-server.md). The time is the
	-- server's local time (24-hour HH:MM). Staff can change or cancel it in game with /restart.
	dailyRestartEnabled = false
	dailyRestartTime = "00:00"
