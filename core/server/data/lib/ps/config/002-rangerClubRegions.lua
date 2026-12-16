-- Written by scripts/make-ranger-regions.py: the Ranger Club tasks and bosses of Johto, Hoenn,
-- Sinnoh and Unova (one rank for every club; a club gives its own region's tasks). Don't edit: run it again.

RangerClub.TASK_IDS.JOHTO_ZUBAT = 76
RangerClub.BOSS_IDS.JOHTO_ZUBAT = 77
RangerClub.BOSSES[77] = {
    id = 77, name = "Zubat", monster = "RC Zubat", statusStorage = 47001, region = "johto",
    requiredItem = {itemid = 17855, count = 1}, -- zubat doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[76] = {
    id = 76, name = "Zubat", monster = "Zubat", defeats = 25, region = "johto",
    boss = 77, defeatsStorage = 47000, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[76])

RangerClub.TASK_IDS.JOHTO_SWINUB = 77
RangerClub.BOSS_IDS.JOHTO_SWINUB = 78
RangerClub.BOSSES[78] = {
    id = 78, name = "Swinub", monster = "RC Swinub", statusStorage = 47003, region = "johto",
    requiredItem = {itemid = 18019, count = 1}, -- swinub doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[77] = {
    id = 77, name = "Swinub", monster = "Swinub", defeats = 25, region = "johto",
    boss = 78, defeatsStorage = 47002, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[77])

RangerClub.TASK_IDS.JOHTO_WEEDLE = 78
RangerClub.BOSS_IDS.JOHTO_WEEDLE = 79
RangerClub.BOSSES[79] = {
    id = 79, name = "Weedle", monster = "RC Weedle", statusStorage = 47005, region = "johto",
    requiredItem = {itemid = 17831, count = 1}, -- weedle doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[78] = {
    id = 78, name = "Weedle", monster = "Weedle", defeats = 10, region = "johto",
    boss = 79, defeatsStorage = 47004, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 1, items = {{itemid = 12244, count = 10, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[78])

RangerClub.TASK_IDS.JOHTO_DODUO = 79
RangerClub.BOSS_IDS.JOHTO_DODUO = 80
RangerClub.BOSSES[80] = {
    id = 80, name = "Doduo", monster = "RC Doduo", statusStorage = 47007, region = "johto",
    requiredItem = {itemid = 17895, count = 1}, -- doduo doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[79] = {
    id = 79, name = "Doduo", monster = "Doduo", defeats = 40, region = "johto",
    boss = 80, defeatsStorage = 47006, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 3, items = {{itemid = 2152, count = 2, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[79])

RangerClub.TASK_IDS.JOHTO_GEODUDE = 80
RangerClub.TASKS[80] = {
    id = 80, name = "Geodude", monster = "Geodude", defeats = 40, region = "johto",
    boss = nil, defeatsStorage = 47008, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 3, items = {{itemid = 2152, count = 2, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[80])

RangerClub.TASK_IDS.JOHTO_TENTACOOL = 81
RangerClub.BOSS_IDS.JOHTO_TENTACOOL = 81
RangerClub.BOSSES[81] = {
    id = 81, name = "Tentacool", monster = "RC Tentacool", statusStorage = 47011, region = "johto",
    requiredItem = {itemid = 17884, count = 1}, -- tentacool doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[81] = {
    id = 81, name = "Tentacool", monster = "Tentacool", defeats = 40, region = "johto",
    boss = 81, defeatsStorage = 47010, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 3, items = {{itemid = 2152, count = 2, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[81])

RangerClub.TASK_IDS.JOHTO_ODDISH = 82
RangerClub.BOSS_IDS.JOHTO_ODDISH = 82
RangerClub.BOSSES[82] = {
    id = 82, name = "Oddish", monster = "RC Oddish", statusStorage = 47013, region = "johto",
    requiredItem = {itemid = 17857, count = 1}, -- oddish doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[82] = {
    id = 82, name = "Oddish", monster = "Oddish", defeats = 25, region = "johto",
    boss = 82, defeatsStorage = 47012, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[82])

RangerClub.TASK_IDS.JOHTO_HOOTHOOT = 83
RangerClub.BOSS_IDS.JOHTO_HOOTHOOT = 83
RangerClub.BOSSES[83] = {
    id = 83, name = "Hoothoot", monster = "RC Hoothoot", statusStorage = 47015, region = "johto",
    requiredItem = {itemid = 17963, count = 1}, -- hoothoot doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[83] = {
    id = 83, name = "Hoothoot", monster = "Hoothoot", defeats = 25, region = "johto",
    boss = 83, defeatsStorage = 47014, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[83])

RangerClub.TASK_IDS.JOHTO_METAPOD = 84
RangerClub.BOSS_IDS.JOHTO_METAPOD = 84
RangerClub.BOSSES[84] = {
    id = 84, name = "Metapod", monster = "RC Metapod", statusStorage = 47017, region = "johto",
    requiredItem = {itemid = 17829, count = 1}, -- metapod doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[84] = {
    id = 84, name = "Metapod", monster = "Metapod", defeats = 35, region = "johto",
    boss = 84, defeatsStorage = 47016, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[84])

RangerClub.TASK_IDS.JOHTO_SENTRET = 85
RangerClub.BOSS_IDS.JOHTO_SENTRET = 85
RangerClub.BOSSES[85] = {
    id = 85, name = "Sentret", monster = "RC Sentret", statusStorage = 47019, region = "johto",
    requiredItem = {itemid = 17961, count = 1}, -- sentret doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[85] = {
    id = 85, name = "Sentret", monster = "Sentret", defeats = 10, region = "johto",
    boss = 85, defeatsStorage = 47018, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 1, items = {{itemid = 12244, count = 10, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[85])

RangerClub.TASK_IDS.JOHTO_KAKUNA = 86
RangerClub.BOSS_IDS.JOHTO_KAKUNA = 86
RangerClub.BOSSES[86] = {
    id = 86, name = "Kakuna", monster = "RC Kakuna", statusStorage = 47021, region = "johto",
    requiredItem = {itemid = 17832, count = 1}, -- kakuna doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[86] = {
    id = 86, name = "Kakuna", monster = "Kakuna", defeats = 35, region = "johto",
    boss = 86, defeatsStorage = 47020, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[86])

RangerClub.TASK_IDS.JOHTO_MAREEP = 87
RangerClub.BOSS_IDS.JOHTO_MAREEP = 87
RangerClub.BOSSES[87] = {
    id = 87, name = "Mareep", monster = "RC Mareep", statusStorage = 47023, region = "johto",
    requiredItem = {itemid = 17979, count = 1}, -- mareep doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[87] = {
    id = 87, name = "Mareep", monster = "Mareep", defeats = 35, region = "johto",
    boss = 87, defeatsStorage = 47022, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[87])

RangerClub.TASK_IDS.JOHTO_BELLSPROUT = 88
RangerClub.BOSS_IDS.JOHTO_BELLSPROUT = 88
RangerClub.BOSSES[88] = {
    id = 88, name = "Bellsprout", monster = "RC Bellsprout", statusStorage = 47025, region = "johto",
    requiredItem = {itemid = 17881, count = 1}, -- bellsprout doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[88] = {
    id = 88, name = "Bellsprout", monster = "Bellsprout", defeats = 25, region = "johto",
    boss = 88, defeatsStorage = 47024, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[88])

RangerClub.TASK_IDS.JOHTO_PARAS = 89
RangerClub.BOSS_IDS.JOHTO_PARAS = 89
RangerClub.BOSSES[89] = {
    id = 89, name = "Paras", monster = "RC Paras", statusStorage = 47027, region = "johto",
    requiredItem = {itemid = 17860, count = 1}, -- paras doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[89] = {
    id = 89, name = "Paras", monster = "Paras", defeats = 25, region = "johto",
    boss = 89, defeatsStorage = 47026, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[89])

RangerClub.TASK_IDS.JOHTO_SPEAROW = 90
RangerClub.BOSS_IDS.JOHTO_SPEAROW = 90
RangerClub.BOSSES[90] = {
    id = 90, name = "Spearow", monster = "RC Spearow", statusStorage = 47029, region = "johto",
    requiredItem = {itemid = 17838, count = 1}, -- spearow doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[90] = {
    id = 90, name = "Spearow", monster = "Spearow", defeats = 25, region = "johto",
    boss = 90, defeatsStorage = 47028, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[90])

RangerClub.TASK_IDS.JOHTO_GRIMER = 91
RangerClub.BOSS_IDS.JOHTO_GRIMER = 91
RangerClub.BOSSES[91] = {
    id = 91, name = "Grimer", monster = "RC Grimer", statusStorage = 47031, region = "johto",
    requiredItem = {itemid = 17898, count = 1}, -- grimer doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[91] = {
    id = 91, name = "Grimer", monster = "Grimer", defeats = 40, region = "johto",
    boss = 91, defeatsStorage = 47030, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 3, items = {{itemid = 2152, count = 2, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[91])

RangerClub.TASK_IDS.JOHTO_GLOOM = 92
RangerClub.BOSS_IDS.JOHTO_GLOOM = 92
RangerClub.BOSSES[92] = {
    id = 92, name = "Gloom", monster = "RC Gloom", statusStorage = 47033, region = "johto",
    requiredItem = {itemid = 17858, count = 1}, -- gloom doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[92] = {
    id = 92, name = "Gloom", monster = "Gloom", defeats = 50, region = "johto",
    boss = 92, defeatsStorage = 47032, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 3, items = {{itemid = 12244, count = 10, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[92])

RangerClub.TASK_IDS.JOHTO_LARVITAR = 93
RangerClub.BOSS_IDS.JOHTO_LARVITAR = 93
RangerClub.BOSSES[93] = {
    id = 93, name = "Larvitar", monster = "RC Larvitar", statusStorage = 47035, region = "johto",
    requiredItem = {itemid = 18045, count = 1}, -- larvitar doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[93] = {
    id = 93, name = "Larvitar", monster = "Larvitar", defeats = 35, region = "johto",
    boss = 93, defeatsStorage = 47034, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[93])

RangerClub.TASK_IDS.JOHTO_RATICATE = 94
RangerClub.BOSS_IDS.JOHTO_RATICATE = 94
RangerClub.BOSSES[94] = {
    id = 94, name = "Raticate", monster = "RC Raticate", statusStorage = 47037, region = "johto",
    requiredItem = {itemid = 17837, count = 1}, -- raticate doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[94] = {
    id = 94, name = "Raticate", monster = "Raticate", defeats = 70, region = "johto",
    boss = 94, defeatsStorage = 47036, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[94])

RangerClub.TASK_IDS.JOHTO_SNEASEL = 95
RangerClub.BOSS_IDS.JOHTO_SNEASEL = 95
RangerClub.BOSSES[95] = {
    id = 95, name = "Sneasel", monster = "RC Sneasel", statusStorage = 47039, region = "johto",
    requiredItem = {itemid = 18014, count = 1}, -- sneasel doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[95] = {
    id = 95, name = "Sneasel", monster = "Sneasel", defeats = 150, region = "johto",
    boss = 95, defeatsStorage = 47038, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 17, items = {{itemid = 12248, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[95])

RangerClub.TASK_IDS.JOHTO_DONPHAN = 96
RangerClub.BOSS_IDS.JOHTO_DONPHAN = 96
RangerClub.BOSSES[96] = {
    id = 96, name = "Donphan", monster = "RC Donphan", statusStorage = 47041, region = "johto",
    requiredItem = {itemid = 18031, count = 1}, -- donphan doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[96] = {
    id = 96, name = "Donphan", monster = "Donphan", defeats = 150, region = "johto",
    boss = 96, defeatsStorage = 47040, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 17, items = {{itemid = 12248, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[96])

RangerClub.TASK_IDS.JOHTO_GIRAFARIG = 97
RangerClub.BOSS_IDS.JOHTO_GIRAFARIG = 97
RangerClub.BOSSES[97] = {
    id = 97, name = "Girafarig", monster = "RC Girafarig", statusStorage = 47043, region = "johto",
    requiredItem = {itemid = 18002, count = 1}, -- girafarig doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[97] = {
    id = 97, name = "Girafarig", monster = "Girafarig", defeats = 150, region = "johto",
    boss = 97, defeatsStorage = 47042, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 17, items = {{itemid = 12248, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[97])

RangerClub.TASK_IDS.JOHTO_QUAGSIRE = 98
RangerClub.BOSS_IDS.JOHTO_QUAGSIRE = 98
RangerClub.BOSSES[98] = {
    id = 98, name = "Quagsire", monster = "RC Quagsire", statusStorage = 47045, region = "johto",
    requiredItem = {itemid = 17995, count = 1}, -- quagsire doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[98] = {
    id = 98, name = "Quagsire", monster = "Quagsire", defeats = 150, region = "johto",
    boss = 98, defeatsStorage = 47044, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 17, items = {{itemid = 12248, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[98])

RangerClub.TASK_IDS.JOHTO_FLAAFFY = 99
RangerClub.BOSS_IDS.JOHTO_FLAAFFY = 99
RangerClub.BOSSES[99] = {
    id = 99, name = "Flaaffy", monster = "RC Flaaffy", statusStorage = 47047, region = "johto",
    requiredItem = {itemid = 17980, count = 1}, -- flaaffy doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[99] = {
    id = 99, name = "Flaaffy", monster = "Flaaffy", defeats = 100, region = "johto",
    boss = 99, defeatsStorage = 47046, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 12161, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[99])

RangerClub.TASK_IDS.JOHTO_ONIX = 100
RangerClub.BOSS_IDS.JOHTO_ONIX = 100
RangerClub.BOSSES[100] = {
    id = 100, name = "Onix", monster = "RC Onix", statusStorage = 47049, region = "johto",
    requiredItem = {itemid = 17905, count = 1}, -- onix doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[100] = {
    id = 100, name = "Onix", monster = "Onix", defeats = 70, region = "johto",
    boss = 100, defeatsStorage = 47048, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 13182, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[100])

RangerClub.TASK_IDS.JOHTO_DROWZEE = 101
RangerClub.BOSS_IDS.JOHTO_DROWZEE = 101
RangerClub.BOSSES[101] = {
    id = 101, name = "Drowzee", monster = "RC Drowzee", statusStorage = 47051, region = "johto",
    requiredItem = {itemid = 17906, count = 1}, -- drowzee doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[101] = {
    id = 101, name = "Drowzee", monster = "Drowzee", defeats = 100, region = "johto",
    boss = 101, defeatsStorage = 47050, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 12161, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[101])

RangerClub.TASK_IDS.JOHTO_FARFETCHD = 102
RangerClub.BOSS_IDS.JOHTO_FARFETCHD = 102
RangerClub.BOSSES[102] = {
    id = 102, name = "Farfetchd", monster = "RC Farfetchd", statusStorage = 47053, region = "johto",
    requiredItem = {itemid = 17894, count = 1}, -- farfetchd doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[102] = {
    id = 102, name = "Farfetchd", monster = "Farfetchd", defeats = 150, region = "johto",
    boss = 102, defeatsStorage = 47052, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 17, items = {{itemid = 12248, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[102])

RangerClub.TASK_IDS.JOHTO_DELIBIRD = 103
RangerClub.BOSS_IDS.JOHTO_DELIBIRD = 103
RangerClub.BOSSES[103] = {
    id = 103, name = "Delibird", monster = "RC Delibird", statusStorage = 47055, region = "johto",
    requiredItem = {itemid = 18024, count = 1}, -- delibird doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[103] = {
    id = 103, name = "Delibird", monster = "Delibird", defeats = 100, region = "johto",
    boss = 103, defeatsStorage = 47054, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 16, items = {{itemid = 12165, count = 10, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[103])

RangerClub.TASK_IDS.JOHTO_DITTO = 104
RangerClub.BOSS_IDS.JOHTO_DITTO = 104
RangerClub.BOSSES[104] = {
    id = 104, name = "Ditto", monster = "RC Ditto", statusStorage = 47057, region = "johto",
    requiredItem = {itemid = 17939, count = 1}, -- ditto doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[104] = {
    id = 104, name = "Ditto", monster = "Ditto", defeats = 150, region = "johto",
    boss = 104, defeatsStorage = 47056, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 17, items = {{itemid = 12248, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[104])

RangerClub.TASK_IDS.JOHTO_GLIGAR = 105
RangerClub.BOSS_IDS.JOHTO_GLIGAR = 105
RangerClub.BOSSES[105] = {
    id = 105, name = "Gligar", monster = "RC Gligar", statusStorage = 47059, region = "johto",
    requiredItem = {itemid = 18006, count = 1}, -- gligar doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[105] = {
    id = 105, name = "Gligar", monster = "Gligar", defeats = 150, region = "johto",
    boss = 105, defeatsStorage = 47058, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 17, items = {{itemid = 12248, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[105])

RangerClub.TASK_IDS.JOHTO_PHANPY = 106
RangerClub.BOSS_IDS.JOHTO_PHANPY = 106
RangerClub.BOSSES[106] = {
    id = 106, name = "Phanpy", monster = "RC Phanpy", statusStorage = 47061, region = "johto",
    requiredItem = {itemid = 18030, count = 1}, -- phanpy doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[106] = {
    id = 106, name = "Phanpy", monster = "Phanpy", defeats = 100, region = "johto",
    boss = 106, defeatsStorage = 47060, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 12161, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[106])

RangerClub.TASK_IDS.JOHTO_TEDDIURSA = 107
RangerClub.BOSS_IDS.JOHTO_TEDDIURSA = 107
RangerClub.BOSSES[107] = {
    id = 107, name = "Teddiursa", monster = "RC Teddiursa", statusStorage = 47063, region = "johto",
    requiredItem = {itemid = 18015, count = 1}, -- teddiursa doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[107] = {
    id = 107, name = "Teddiursa", monster = "Teddiursa", defeats = 100, region = "johto",
    boss = 107, defeatsStorage = 47062, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 12161, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[107])

RangerClub.TASK_IDS.JOHTO_NIDORINO = 108
RangerClub.BOSS_IDS.JOHTO_NIDORINO = 108
RangerClub.BOSSES[108] = {
    id = 108, name = "Nidorino", monster = "RC Nidorino", statusStorage = 47065, region = "johto",
    requiredItem = {itemid = 17848, count = 1}, -- nidorino doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[108] = {
    id = 108, name = "Nidorino", monster = "Nidorino", defeats = 100, region = "johto",
    boss = 108, defeatsStorage = 47064, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 12161, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[108])

RangerClub.TASK_IDS.JOHTO_DODRIO = 109
RangerClub.BOSS_IDS.JOHTO_DODRIO = 109
RangerClub.BOSSES[109] = {
    id = 109, name = "Dodrio", monster = "RC Dodrio", statusStorage = 47067, region = "johto",
    requiredItem = {itemid = 17896, count = 1}, -- dodrio doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[109] = {
    id = 109, name = "Dodrio", monster = "Dodrio", defeats = 250, region = "johto",
    boss = 109, defeatsStorage = 47066, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[109])

RangerClub.TASK_IDS.JOHTO_NOCTOWL = 110
RangerClub.BOSS_IDS.JOHTO_NOCTOWL = 110
RangerClub.BOSSES[110] = {
    id = 110, name = "Noctowl", monster = "RC Noctowl", statusStorage = 47069, region = "johto",
    requiredItem = {itemid = 17964, count = 1}, -- noctowl doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[110] = {
    id = 110, name = "Noctowl", monster = "Noctowl", defeats = 250, region = "johto",
    boss = 110, defeatsStorage = 47068, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[110])

RangerClub.TASK_IDS.JOHTO_PARASECT = 111
RangerClub.BOSS_IDS.JOHTO_PARASECT = 111
RangerClub.BOSSES[111] = {
    id = 111, name = "Parasect", monster = "RC Parasect", statusStorage = 47071, region = "johto",
    requiredItem = {itemid = 17861, count = 1}, -- parasect doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[111] = {
    id = 111, name = "Parasect", monster = "Parasect", defeats = 250, region = "johto",
    boss = 111, defeatsStorage = 47070, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 12165, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[111])

RangerClub.TASK_IDS.JOHTO_MACHOKE = 112
RangerClub.BOSS_IDS.JOHTO_MACHOKE = 112
RangerClub.BOSSES[112] = {
    id = 112, name = "Machoke", monster = "RC Machoke", statusStorage = 47073, region = "johto",
    requiredItem = {itemid = 17879, count = 1}, -- machoke doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[112] = {
    id = 112, name = "Machoke", monster = "Machoke", defeats = 250, region = "johto",
    boss = 112, defeatsStorage = 47072, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[112])

RangerClub.TASK_IDS.JOHTO_MILTANK = 113
RangerClub.BOSS_IDS.JOHTO_MILTANK = 113
RangerClub.BOSSES[113] = {
    id = 113, name = "Miltank", monster = "RC Miltank", statusStorage = 47075, region = "johto",
    requiredItem = {itemid = 18040, count = 1}, -- miltank doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[113] = {
    id = 113, name = "Miltank", monster = "Miltank", defeats = 250, region = "johto",
    boss = 113, defeatsStorage = 47074, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 12165, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[113])

RangerClub.TASK_IDS.JOHTO_STANTLER = 114
RangerClub.BOSS_IDS.JOHTO_STANTLER = 114
RangerClub.BOSSES[114] = {
    id = 114, name = "Stantler", monster = "RC Stantler", statusStorage = 47077, region = "johto",
    requiredItem = {itemid = 18033, count = 1}, -- stantler doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[114] = {
    id = 114, name = "Stantler", monster = "Stantler", defeats = 250, region = "johto",
    boss = 114, defeatsStorage = 47076, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[114])

RangerClub.TASK_IDS.JOHTO_LICKITUNG = 115
RangerClub.BOSS_IDS.JOHTO_LICKITUNG = 115
RangerClub.BOSSES[115] = {
    id = 115, name = "Lickitung", monster = "RC Lickitung", statusStorage = 47079, region = "johto",
    requiredItem = {itemid = 17917, count = 1}, -- lickitung doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[115] = {
    id = 115, name = "Lickitung", monster = "Lickitung", defeats = 250, region = "johto",
    boss = 115, defeatsStorage = 47078, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 12165, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[115])

RangerClub.TASK_IDS.JOHTO_FURRET = 116
RangerClub.BOSS_IDS.JOHTO_FURRET = 116
RangerClub.BOSSES[116] = {
    id = 116, name = "Furret", monster = "RC Furret", statusStorage = 47081, region = "johto",
    requiredItem = {itemid = 17962, count = 1}, -- furret doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[116] = {
    id = 116, name = "Furret", monster = "Furret", defeats = 250, region = "johto",
    boss = 116, defeatsStorage = 47080, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[116])

RangerClub.TASK_IDS.JOHTO_SKARMORY = 117
RangerClub.BOSS_IDS.JOHTO_SKARMORY = 117
RangerClub.BOSSES[117] = {
    id = 117, name = "Skarmory", monster = "RC Skarmory", statusStorage = 47083, region = "johto",
    requiredItem = {itemid = 18026, count = 1}, -- skarmory doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[117] = {
    id = 117, name = "Skarmory", monster = "Skarmory", defeats = 250, region = "johto",
    boss = 117, defeatsStorage = 47082, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 2675, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[117])

RangerClub.TASK_IDS.JOHTO_KADABRA = 118
RangerClub.BOSS_IDS.JOHTO_KADABRA = 118
RangerClub.BOSSES[118] = {
    id = 118, name = "Kadabra", monster = "RC Kadabra", statusStorage = 47085, region = "johto",
    requiredItem = {itemid = 17876, count = 1}, -- kadabra doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[118] = {
    id = 118, name = "Kadabra", monster = "Kadabra", defeats = 250, region = "johto",
    boss = 118, defeatsStorage = 47084, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[118])

RangerClub.TASK_IDS.JOHTO_MEGANIUM = 119
RangerClub.BOSS_IDS.JOHTO_MEGANIUM = 119
RangerClub.BOSSES[119] = {
    id = 119, name = "Meganium", monster = "RC Meganium", statusStorage = 47087, region = "johto",
    requiredItem = {itemid = 17954, count = 1}, -- meganium doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[119] = {
    id = 119, name = "Meganium", monster = "Meganium", defeats = 500, region = "johto",
    boss = 119, defeatsStorage = 47086, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[119])

RangerClub.TASK_IDS.JOHTO_TYPHLOSION = 120
RangerClub.BOSS_IDS.JOHTO_TYPHLOSION = 120
RangerClub.BOSSES[120] = {
    id = 120, name = "Typhlosion", monster = "RC Typhlosion", statusStorage = 47089, region = "johto",
    requiredItem = {itemid = 17957, count = 1}, -- typhlosion doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[120] = {
    id = 120, name = "Typhlosion", monster = "Typhlosion", defeats = 500, region = "johto",
    boss = 120, defeatsStorage = 47088, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[120])

RangerClub.TASK_IDS.JOHTO_FERALIGATR = 121
RangerClub.BOSS_IDS.JOHTO_FERALIGATR = 121
RangerClub.BOSSES[121] = {
    id = 121, name = "Feraligatr", monster = "RC Feraligatr", statusStorage = 47091, region = "johto",
    requiredItem = {itemid = 17960, count = 1}, -- feraligatr doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[121] = {
    id = 121, name = "Feraligatr", monster = "Feraligatr", defeats = 500, region = "johto",
    boss = 121, defeatsStorage = 47090, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[121])

RangerClub.TASK_IDS.JOHTO_URSARING = 122
RangerClub.BOSS_IDS.JOHTO_URSARING = 122
RangerClub.BOSSES[122] = {
    id = 122, name = "Ursaring", monster = "RC Ursaring", statusStorage = 47093, region = "johto",
    requiredItem = {itemid = 18016, count = 1}, -- ursaring doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[122] = {
    id = 122, name = "Ursaring", monster = "Ursaring", defeats = 500, region = "johto",
    boss = 122, defeatsStorage = 47092, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[122])

RangerClub.TASK_IDS.JOHTO_AMPHAROS = 123
RangerClub.BOSS_IDS.JOHTO_AMPHAROS = 123
RangerClub.BOSSES[123] = {
    id = 123, name = "Ampharos", monster = "RC Ampharos", statusStorage = 47095, region = "johto",
    requiredItem = {itemid = 17981, count = 1}, -- ampharos doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[123] = {
    id = 123, name = "Ampharos", monster = "Ampharos", defeats = 400, region = "johto",
    boss = 123, defeatsStorage = 47094, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[123])

RangerClub.TASK_IDS.JOHTO_CROBAT = 124
RangerClub.BOSS_IDS.JOHTO_CROBAT = 124
RangerClub.BOSSES[124] = {
    id = 124, name = "Crobat", monster = "RC Crobat", statusStorage = 47097, region = "johto",
    requiredItem = {itemid = 17969, count = 1}, -- crobat doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[124] = {
    id = 124, name = "Crobat", monster = "Crobat", defeats = 500, region = "johto",
    boss = 124, defeatsStorage = 47096, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[124])

RangerClub.TASK_IDS.JOHTO_NINETALES = 125
RangerClub.BOSS_IDS.JOHTO_NINETALES = 125
RangerClub.BOSSES[125] = {
    id = 125, name = "Ninetales", monster = "RC Ninetales", statusStorage = 47099, region = "johto",
    requiredItem = {itemid = 17853, count = 1}, -- ninetales doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[125] = {
    id = 125, name = "Ninetales", monster = "Ninetales", defeats = 400, region = "johto",
    boss = 125, defeatsStorage = 47098, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[125])

RangerClub.TASK_IDS.HOENN_TREECKO = 126
RangerClub.BOSS_IDS.HOENN_TREECKO = 126
RangerClub.BOSSES[126] = {
    id = 126, name = "Treecko", monster = "RC Treecko", statusStorage = 47101, region = "hoenn",
    requiredItem = {itemid = 28976, count = 1}, -- treecko doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[126] = {
    id = 126, name = "Treecko", monster = "Treecko", defeats = 90, region = "hoenn",
    boss = 126, defeatsStorage = 47100, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 4, items = {{itemid = 2152, count = 4, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[126])

RangerClub.TASK_IDS.HOENN_TORCHIC = 127
RangerClub.BOSS_IDS.HOENN_TORCHIC = 127
RangerClub.BOSSES[127] = {
    id = 127, name = "Torchic", monster = "RC Torchic", statusStorage = 47103, region = "hoenn",
    requiredItem = {itemid = 28979, count = 1}, -- torchic doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[127] = {
    id = 127, name = "Torchic", monster = "Torchic", defeats = 90, region = "hoenn",
    boss = 127, defeatsStorage = 47102, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 4, items = {{itemid = 2152, count = 4, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[127])

RangerClub.TASK_IDS.HOENN_MUDKIP = 128
RangerClub.BOSS_IDS.HOENN_MUDKIP = 128
RangerClub.BOSSES[128] = {
    id = 128, name = "Mudkip", monster = "RC Mudkip", statusStorage = 47105, region = "hoenn",
    requiredItem = {itemid = 28982, count = 1}, -- mudkip doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[128] = {
    id = 128, name = "Mudkip", monster = "Mudkip", defeats = 90, region = "hoenn",
    boss = 128, defeatsStorage = 47104, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 4, items = {{itemid = 2152, count = 4, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[128])

RangerClub.TASK_IDS.HOENN_ZIGZAGOON = 129
RangerClub.BOSS_IDS.HOENN_ZIGZAGOON = 129
RangerClub.BOSSES[129] = {
    id = 129, name = "Zigzagoon", monster = "RC Zigzagoon", statusStorage = 47107, region = "hoenn",
    requiredItem = {itemid = 28987, count = 1}, -- zigzagoon doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[129] = {
    id = 129, name = "Zigzagoon", monster = "Zigzagoon", defeats = 25, region = "hoenn",
    boss = 129, defeatsStorage = 47106, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[129])

RangerClub.TASK_IDS.HOENN_POOCHYENA = 130
RangerClub.BOSS_IDS.HOENN_POOCHYENA = 130
RangerClub.BOSSES[130] = {
    id = 130, name = "Poochyena", monster = "RC Poochyena", statusStorage = 47109, region = "hoenn",
    requiredItem = {itemid = 28985, count = 1}, -- poochyena doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[130] = {
    id = 130, name = "Poochyena", monster = "Poochyena", defeats = 10, region = "hoenn",
    boss = 130, defeatsStorage = 47108, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 1, items = {{itemid = 12244, count = 10, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[130])

RangerClub.TASK_IDS.HOENN_SPINDA = 131
RangerClub.BOSS_IDS.HOENN_SPINDA = 131
RangerClub.BOSSES[131] = {
    id = 131, name = "Spinda", monster = "RC Spinda", statusStorage = 47111, region = "hoenn",
    requiredItem = {itemid = 29051, count = 1}, -- spinda doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[131] = {
    id = 131, name = "Spinda", monster = "Spinda", defeats = 35, region = "hoenn",
    boss = 131, defeatsStorage = 47110, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[131])

RangerClub.TASK_IDS.HOENN_NUMEL = 132
RangerClub.BOSS_IDS.HOENN_NUMEL = 132
RangerClub.BOSSES[132] = {
    id = 132, name = "Numel", monster = "RC Numel", statusStorage = 47113, region = "hoenn",
    requiredItem = {itemid = 29046, count = 1}, -- numel doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[132] = {
    id = 132, name = "Numel", monster = "Numel", defeats = 35, region = "hoenn",
    boss = 132, defeatsStorage = 47112, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[132])

RangerClub.TASK_IDS.HOENN_WURMPLE = 133
RangerClub.BOSS_IDS.HOENN_WURMPLE = 133
RangerClub.BOSSES[133] = {
    id = 133, name = "Wurmple", monster = "RC Wurmple", statusStorage = 47115, region = "hoenn",
    requiredItem = {itemid = 28989, count = 1}, -- wurmple doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[133] = {
    id = 133, name = "Wurmple", monster = "Wurmple", defeats = 10, region = "hoenn",
    boss = 133, defeatsStorage = 47114, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 1, items = {{itemid = 12244, count = 10, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[133])

RangerClub.TASK_IDS.HOENN_WINGULL = 134
RangerClub.BOSS_IDS.HOENN_WINGULL = 134
RangerClub.BOSSES[134] = {
    id = 134, name = "Wingull", monster = "RC Wingull", statusStorage = 47117, region = "hoenn",
    requiredItem = {itemid = 29002, count = 1}, -- wingull doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[134] = {
    id = 134, name = "Wingull", monster = "Wingull", defeats = 35, region = "hoenn",
    boss = 134, defeatsStorage = 47116, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[134])

RangerClub.TASK_IDS.HOENN_WHISMUR = 135
RangerClub.BOSS_IDS.HOENN_WHISMUR = 135
RangerClub.BOSSES[135] = {
    id = 135, name = "Whismur", monster = "RC Whismur", statusStorage = 47119, region = "hoenn",
    requiredItem = {itemid = 29017, count = 1}, -- whismur doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[135] = {
    id = 135, name = "Whismur", monster = "Whismur", defeats = 35, region = "hoenn",
    boss = 135, defeatsStorage = 47118, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[135])

RangerClub.TASK_IDS.HOENN_SHUPPET = 136
RangerClub.BOSS_IDS.HOENN_SHUPPET = 136
RangerClub.BOSSES[136] = {
    id = 136, name = "Shuppet", monster = "RC Shuppet", statusStorage = 47121, region = "hoenn",
    requiredItem = {itemid = 29077, count = 1}, -- shuppet doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[136] = {
    id = 136, name = "Shuppet", monster = "Shuppet", defeats = 25, region = "hoenn",
    boss = 136, defeatsStorage = 47120, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[136])

RangerClub.TASK_IDS.HOENN_MARILL = 137
RangerClub.BOSS_IDS.HOENN_MARILL = 137
RangerClub.BOSSES[137] = {
    id = 137, name = "Marill", monster = "RC Marill", statusStorage = 47123, region = "hoenn",
    requiredItem = {itemid = 17983, count = 1}, -- marill doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[137] = {
    id = 137, name = "Marill", monster = "Marill", defeats = 35, region = "hoenn",
    boss = 137, defeatsStorage = 47122, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[137])

RangerClub.TASK_IDS.HOENN_TAILLOW = 138
RangerClub.BOSS_IDS.HOENN_TAILLOW = 138
RangerClub.BOSSES[138] = {
    id = 138, name = "Taillow", monster = "RC Taillow", statusStorage = 47125, region = "hoenn",
    requiredItem = {itemid = 29000, count = 1}, -- taillow doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[138] = {
    id = 138, name = "Taillow", monster = "Taillow", defeats = 35, region = "hoenn",
    boss = 138, defeatsStorage = 47124, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[138])

RangerClub.TASK_IDS.HOENN_TRAPINCH = 139
RangerClub.BOSS_IDS.HOENN_TRAPINCH = 139
RangerClub.BOSSES[139] = {
    id = 139, name = "Trapinch", monster = "RC Trapinch", statusStorage = 47127, region = "hoenn",
    requiredItem = {itemid = 29052, count = 1}, -- trapinch doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[139] = {
    id = 139, name = "Trapinch", monster = "Trapinch", defeats = 35, region = "hoenn",
    boss = 139, defeatsStorage = 47126, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[139])

RangerClub.TASK_IDS.HOENN_BAGON = 140
RangerClub.BOSS_IDS.HOENN_BAGON = 140
RangerClub.BOSSES[140] = {
    id = 140, name = "Bagon", monster = "RC Bagon", statusStorage = 47129, region = "hoenn",
    requiredItem = {itemid = 29095, count = 1}, -- bagon doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[140] = {
    id = 140, name = "Bagon", monster = "Bagon", defeats = 35, region = "hoenn",
    boss = 140, defeatsStorage = 47128, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[140])

RangerClub.TASK_IDS.HOENN_DUSKULL = 141
RangerClub.BOSS_IDS.HOENN_DUSKULL = 141
RangerClub.BOSSES[141] = {
    id = 141, name = "Duskull", monster = "RC Duskull", statusStorage = 47131, region = "hoenn",
    requiredItem = {itemid = 29079, count = 1}, -- duskull doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[141] = {
    id = 141, name = "Duskull", monster = "Duskull", defeats = 35, region = "hoenn",
    boss = 141, defeatsStorage = 47130, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[141])

RangerClub.TASK_IDS.HOENN_GULPIN = 142
RangerClub.BOSS_IDS.HOENN_GULPIN = 142
RangerClub.BOSSES[142] = {
    id = 142, name = "Gulpin", monster = "RC Gulpin", statusStorage = 47133, region = "hoenn",
    requiredItem = {itemid = 29040, count = 1}, -- gulpin doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[142] = {
    id = 142, name = "Gulpin", monster = "Gulpin", defeats = 25, region = "hoenn",
    boss = 142, defeatsStorage = 47132, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[142])

RangerClub.TASK_IDS.HOENN_SPHEAL = 143
RangerClub.BOSS_IDS.HOENN_SPHEAL = 143
RangerClub.BOSSES[143] = {
    id = 143, name = "Spheal", monster = "RC Spheal", statusStorage = 47135, region = "hoenn",
    requiredItem = {itemid = 29087, count = 1}, -- spheal doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[143] = {
    id = 143, name = "Spheal", monster = "Spheal", defeats = 35, region = "hoenn",
    boss = 143, defeatsStorage = 47134, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[143])

RangerClub.TASK_IDS.HOENN_BALTOY = 144
RangerClub.BOSS_IDS.HOENN_BALTOY = 144
RangerClub.BOSSES[144] = {
    id = 144, name = "Baltoy", monster = "RC Baltoy", statusStorage = 47137, region = "hoenn",
    requiredItem = {itemid = 29067, count = 1}, -- baltoy doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[144] = {
    id = 144, name = "Baltoy", monster = "Baltoy", defeats = 35, region = "hoenn",
    boss = 144, defeatsStorage = 47136, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[144])

RangerClub.TASK_IDS.HOENN_NINCADA = 145
RangerClub.BOSS_IDS.HOENN_NINCADA = 145
RangerClub.BOSSES[145] = {
    id = 145, name = "Nincada", monster = "RC Nincada", statusStorage = 47139, region = "hoenn",
    requiredItem = {itemid = 29014, count = 1}, -- nincada doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[145] = {
    id = 145, name = "Nincada", monster = "Nincada", defeats = 25, region = "hoenn",
    boss = 145, defeatsStorage = 47138, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[145])

RangerClub.TASK_IDS.HOENN_SWABLU = 146
RangerClub.BOSS_IDS.HOENN_SWABLU = 146
RangerClub.BOSSES[146] = {
    id = 146, name = "Swablu", monster = "RC Swablu", statusStorage = 47141, region = "hoenn",
    requiredItem = {itemid = 29057, count = 1}, -- swablu doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[146] = {
    id = 146, name = "Swablu", monster = "Swablu", defeats = 25, region = "hoenn",
    boss = 146, defeatsStorage = 47140, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[146])

RangerClub.TASK_IDS.HOENN_MIGHTYENA = 147
RangerClub.BOSS_IDS.HOENN_MIGHTYENA = 147
RangerClub.BOSSES[147] = {
    id = 147, name = "Mightyena", monster = "RC Mightyena", statusStorage = 47143, region = "hoenn",
    requiredItem = {itemid = 28986, count = 1}, -- mightyena doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[147] = {
    id = 147, name = "Mightyena", monster = "Mightyena", defeats = 100, region = "hoenn",
    boss = 147, defeatsStorage = 47142, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 12161, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[147])

RangerClub.TASK_IDS.HOENN_ROSELIA = 148
RangerClub.BOSS_IDS.HOENN_ROSELIA = 148
RangerClub.BOSSES[148] = {
    id = 148, name = "Roselia", monster = "RC Roselia", statusStorage = 47145, region = "hoenn",
    requiredItem = {itemid = 29039, count = 1}, -- roselia doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[148] = {
    id = 148, name = "Roselia", monster = "Roselia", defeats = 100, region = "hoenn",
    boss = 148, defeatsStorage = 47144, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 12161, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[148])

RangerClub.TASK_IDS.HOENN_ELECTRIKE = 149
RangerClub.BOSS_IDS.HOENN_ELECTRIKE = 149
RangerClub.BOSSES[149] = {
    id = 149, name = "Electrike", monster = "RC Electrike", statusStorage = 47147, region = "hoenn",
    requiredItem = {itemid = 29033, count = 1}, -- electrike doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[149] = {
    id = 149, name = "Electrike", monster = "Electrike", defeats = 70, region = "hoenn",
    boss = 149, defeatsStorage = 47146, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[149])

RangerClub.TASK_IDS.HOENN_CAMERUPT = 150
RangerClub.BOSS_IDS.HOENN_CAMERUPT = 150
RangerClub.BOSSES[150] = {
    id = 150, name = "Camerupt", monster = "RC Camerupt", statusStorage = 47149, region = "hoenn",
    requiredItem = {itemid = 29047, count = 1}, -- camerupt doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[150] = {
    id = 150, name = "Camerupt", monster = "Camerupt", defeats = 150, region = "hoenn",
    boss = 150, defeatsStorage = 47148, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 17, items = {{itemid = 12248, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[150])

RangerClub.TASK_IDS.HOENN_TROPIUS = 151
RangerClub.BOSS_IDS.HOENN_TROPIUS = 151
RangerClub.BOSSES[151] = {
    id = 151, name = "Tropius", monster = "RC Tropius", statusStorage = 47151, region = "hoenn",
    requiredItem = {itemid = 29081, count = 1}, -- tropius doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[151] = {
    id = 151, name = "Tropius", monster = "Tropius", defeats = 70, region = "hoenn",
    boss = 151, defeatsStorage = 47150, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 13182, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[151])

RangerClub.TASK_IDS.HOENN_MINUN = 152
RangerClub.BOSS_IDS.HOENN_MINUN = 152
RangerClub.BOSSES[152] = {
    id = 152, name = "Minun", monster = "RC Minun", statusStorage = 47153, region = "hoenn",
    requiredItem = {itemid = 29036, count = 1}, -- minun doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[152] = {
    id = 152, name = "Minun", monster = "Minun", defeats = 70, region = "hoenn",
    boss = 152, defeatsStorage = 47152, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[152])

RangerClub.TASK_IDS.HOENN_MACHOP = 153
RangerClub.BOSS_IDS.HOENN_MACHOP = 153
RangerClub.BOSSES[153] = {
    id = 153, name = "Machop", monster = "RC Machop", statusStorage = 47155, region = "hoenn",
    requiredItem = {itemid = 17878, count = 1}, -- machop doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[153] = {
    id = 153, name = "Machop", monster = "Machop", defeats = 70, region = "hoenn",
    boss = 153, defeatsStorage = 47154, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[153])

RangerClub.TASK_IDS.HOENN_ILLUMISE = 154
RangerClub.BOSS_IDS.HOENN_ILLUMISE = 154
RangerClub.BOSSES[154] = {
    id = 154, name = "Illumise", monster = "RC Illumise", statusStorage = 47157, region = "hoenn",
    requiredItem = {itemid = 29038, count = 1}, -- illumise doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[154] = {
    id = 154, name = "Illumise", monster = "Illumise", defeats = 70, region = "hoenn",
    boss = 154, defeatsStorage = 47156, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 13182, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[154])

RangerClub.TASK_IDS.HOENN_COMBUSKEN = 155
RangerClub.BOSS_IDS.HOENN_COMBUSKEN = 155
RangerClub.BOSSES[155] = {
    id = 155, name = "Combusken", monster = "RC Combusken", statusStorage = 47159, region = "hoenn",
    requiredItem = {itemid = 28980, count = 1}, -- combusken doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[155] = {
    id = 155, name = "Combusken", monster = "Combusken", defeats = 150, region = "hoenn",
    boss = 155, defeatsStorage = 47158, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 17, items = {{itemid = 12248, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[155])

RangerClub.TASK_IDS.HOENN_VOLBEAT = 156
RangerClub.BOSS_IDS.HOENN_VOLBEAT = 156
RangerClub.BOSSES[156] = {
    id = 156, name = "Volbeat", monster = "RC Volbeat", statusStorage = 47161, region = "hoenn",
    requiredItem = {itemid = 29037, count = 1}, -- volbeat doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[156] = {
    id = 156, name = "Volbeat", monster = "Volbeat", defeats = 70, region = "hoenn",
    boss = 156, defeatsStorage = 47160, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 13182, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[156])

RangerClub.TASK_IDS.HOENN_PLUSLE = 157
RangerClub.BOSS_IDS.HOENN_PLUSLE = 157
RangerClub.BOSSES[157] = {
    id = 157, name = "Plusle", monster = "RC Plusle", statusStorage = 47163, region = "hoenn",
    requiredItem = {itemid = 29035, count = 1}, -- plusle doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[157] = {
    id = 157, name = "Plusle", monster = "Plusle", defeats = 70, region = "hoenn",
    boss = 157, defeatsStorage = 47162, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[157])

RangerClub.TASK_IDS.HOENN_LOUDRED = 158
RangerClub.BOSS_IDS.HOENN_LOUDRED = 158
RangerClub.BOSSES[158] = {
    id = 158, name = "Loudred", monster = "RC Loudred", statusStorage = 47165, region = "hoenn",
    requiredItem = {itemid = 29018, count = 1}, -- loudred doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[158] = {
    id = 158, name = "Loudred", monster = "Loudred", defeats = 100, region = "hoenn",
    boss = 158, defeatsStorage = 47164, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 12161, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[158])

RangerClub.TASK_IDS.HOENN_SEALEO = 159
RangerClub.BOSS_IDS.HOENN_SEALEO = 159
RangerClub.BOSSES[159] = {
    id = 159, name = "Sealeo", monster = "RC Sealeo", statusStorage = 47167, region = "hoenn",
    requiredItem = {itemid = 29088, count = 1}, -- sealeo doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[159] = {
    id = 159, name = "Sealeo", monster = "Sealeo", defeats = 70, region = "hoenn",
    boss = 159, defeatsStorage = 47166, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 13182, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[159])

RangerClub.TASK_IDS.HOENN_VIBRAVA = 160
RangerClub.BOSS_IDS.HOENN_VIBRAVA = 160
RangerClub.BOSSES[160] = {
    id = 160, name = "Vibrava", monster = "RC Vibrava", statusStorage = 47169, region = "hoenn",
    requiredItem = {itemid = 29053, count = 1}, -- vibrava doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[160] = {
    id = 160, name = "Vibrava", monster = "Vibrava", defeats = 70, region = "hoenn",
    boss = 160, defeatsStorage = 47168, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[160])

RangerClub.TASK_IDS.HOENN_MARSHTOMP = 161
RangerClub.BOSS_IDS.HOENN_MARSHTOMP = 161
RangerClub.BOSSES[161] = {
    id = 161, name = "Marshtomp", monster = "RC Marshtomp", statusStorage = 47171, region = "hoenn",
    requiredItem = {itemid = 28983, count = 1}, -- marshtomp doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[161] = {
    id = 161, name = "Marshtomp", monster = "Marshtomp", defeats = 150, region = "hoenn",
    boss = 161, defeatsStorage = 47170, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 17, items = {{itemid = 12248, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[161])

RangerClub.TASK_IDS.HOENN_LINOONE = 162
RangerClub.BOSS_IDS.HOENN_LINOONE = 162
RangerClub.BOSSES[162] = {
    id = 162, name = "Linoone", monster = "RC Linoone", statusStorage = 47173, region = "hoenn",
    requiredItem = {itemid = 28988, count = 1}, -- linoone doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[162] = {
    id = 162, name = "Linoone", monster = "Linoone", defeats = 250, region = "hoenn",
    boss = 162, defeatsStorage = 47172, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[162])

RangerClub.TASK_IDS.HOENN_SOLROCK = 163
RangerClub.BOSS_IDS.HOENN_SOLROCK = 163
RangerClub.BOSSES[163] = {
    id = 163, name = "Solrock", monster = "RC Solrock", statusStorage = 47175, region = "hoenn",
    requiredItem = {itemid = 29062, count = 1}, -- solrock doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[163] = {
    id = 163, name = "Solrock", monster = "Solrock", defeats = 250, region = "hoenn",
    boss = 163, defeatsStorage = 47174, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 12165, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[163])

RangerClub.TASK_IDS.HOENN_LUNATONE = 164
RangerClub.BOSS_IDS.HOENN_LUNATONE = 164
RangerClub.BOSSES[164] = {
    id = 164, name = "Lunatone", monster = "RC Lunatone", statusStorage = 47177, region = "hoenn",
    requiredItem = {itemid = 29061, count = 1}, -- lunatone doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[164] = {
    id = 164, name = "Lunatone", monster = "Lunatone", defeats = 250, region = "hoenn",
    boss = 164, defeatsStorage = 47176, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 12165, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[164])

RangerClub.TASK_IDS.HOENN_SWELLOW = 165
RangerClub.BOSS_IDS.HOENN_SWELLOW = 165
RangerClub.BOSSES[165] = {
    id = 165, name = "Swellow", monster = "RC Swellow", statusStorage = 47179, region = "hoenn",
    requiredItem = {itemid = 29001, count = 1}, -- swellow doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[165] = {
    id = 165, name = "Swellow", monster = "Swellow", defeats = 250, region = "hoenn",
    boss = 165, defeatsStorage = 47178, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[165])

RangerClub.TASK_IDS.HOENN_PELIPPER = 166
RangerClub.BOSS_IDS.HOENN_PELIPPER = 166
RangerClub.BOSSES[166] = {
    id = 166, name = "Pelipper", monster = "RC Pelipper", statusStorage = 47181, region = "hoenn",
    requiredItem = {itemid = 29003, count = 1}, -- pelipper doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[166] = {
    id = 166, name = "Pelipper", monster = "Pelipper", defeats = 250, region = "hoenn",
    boss = 166, defeatsStorage = 47180, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[166])

RangerClub.TASK_IDS.HOENN_ALTARIA = 167
RangerClub.BOSS_IDS.HOENN_ALTARIA = 167
RangerClub.BOSSES[167] = {
    id = 167, name = "Altaria", monster = "RC Altaria", statusStorage = 47183, region = "hoenn",
    requiredItem = {itemid = 29058, count = 1}, -- altaria doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[167] = {
    id = 167, name = "Altaria", monster = "Altaria", defeats = 250, region = "hoenn",
    boss = 167, defeatsStorage = 47182, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[167])

RangerClub.TASK_IDS.HOENN_BANETTE = 168
RangerClub.BOSS_IDS.HOENN_BANETTE = 168
RangerClub.BOSSES[168] = {
    id = 168, name = "Banette", monster = "RC Banette", statusStorage = 47185, region = "hoenn",
    requiredItem = {itemid = 29078, count = 1}, -- banette doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[168] = {
    id = 168, name = "Banette", monster = "Banette", defeats = 250, region = "hoenn",
    boss = 168, defeatsStorage = 47184, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[168])

RangerClub.TASK_IDS.HOENN_MANECTRIC = 169
RangerClub.BOSS_IDS.HOENN_MANECTRIC = 169
RangerClub.BOSSES[169] = {
    id = 169, name = "Manectric", monster = "RC Manectric", statusStorage = 47187, region = "hoenn",
    requiredItem = {itemid = 29034, count = 1}, -- manectric doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[169] = {
    id = 169, name = "Manectric", monster = "Manectric", defeats = 250, region = "hoenn",
    boss = 169, defeatsStorage = 47186, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 12165, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[169])

RangerClub.TASK_IDS.HOENN_TORKOAL = 170
RangerClub.BOSS_IDS.HOENN_TORKOAL = 170
RangerClub.BOSSES[170] = {
    id = 170, name = "Torkoal", monster = "RC Torkoal", statusStorage = 47189, region = "hoenn",
    requiredItem = {itemid = 29048, count = 1}, -- torkoal doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[170] = {
    id = 170, name = "Torkoal", monster = "Torkoal", defeats = 250, region = "hoenn",
    boss = 170, defeatsStorage = 47188, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 2675, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[170])

RangerClub.TASK_IDS.HOENN_WHISCASH = 171
RangerClub.BOSS_IDS.HOENN_WHISCASH = 171
RangerClub.BOSSES[171] = {
    id = 171, name = "Whiscash", monster = "RC Whiscash", statusStorage = 47191, region = "hoenn",
    requiredItem = {itemid = 29064, count = 1}, -- whiscash doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[171] = {
    id = 171, name = "Whiscash", monster = "Whiscash", defeats = 250, region = "hoenn",
    boss = 171, defeatsStorage = 47190, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 2675, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[171])

RangerClub.TASK_IDS.HOENN_CLAYDOL = 172
RangerClub.BOSS_IDS.HOENN_CLAYDOL = 172
RangerClub.BOSSES[172] = {
    id = 172, name = "Claydol", monster = "RC Claydol", statusStorage = 47193, region = "hoenn",
    requiredItem = {itemid = 29068, count = 1}, -- claydol doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[172] = {
    id = 172, name = "Claydol", monster = "Claydol", defeats = 250, region = "hoenn",
    boss = 172, defeatsStorage = 47192, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 12165, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[172])

RangerClub.TASK_IDS.HOENN_RELICANTH = 173
RangerClub.BOSS_IDS.HOENN_RELICANTH = 173
RangerClub.BOSSES[173] = {
    id = 173, name = "Relicanth", monster = "RC Relicanth", statusStorage = 47195, region = "hoenn",
    requiredItem = {itemid = 29093, count = 1}, -- relicanth doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[173] = {
    id = 173, name = "Relicanth", monster = "Relicanth", defeats = 250, region = "hoenn",
    boss = 173, defeatsStorage = 47194, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 2675, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[173])

RangerClub.TASK_IDS.HOENN_SCEPTILE = 174
RangerClub.BOSS_IDS.HOENN_SCEPTILE = 174
RangerClub.BOSSES[174] = {
    id = 174, name = "Sceptile", monster = "RC Sceptile", statusStorage = 47197, region = "hoenn",
    requiredItem = {itemid = 28978, count = 1}, -- sceptile doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[174] = {
    id = 174, name = "Sceptile", monster = "Sceptile", defeats = 500, region = "hoenn",
    boss = 174, defeatsStorage = 47196, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[174])

RangerClub.TASK_IDS.HOENN_BLAZIKEN = 175
RangerClub.BOSS_IDS.HOENN_BLAZIKEN = 175
RangerClub.BOSSES[175] = {
    id = 175, name = "Blaziken", monster = "RC Blaziken", statusStorage = 47199, region = "hoenn",
    requiredItem = {itemid = 28981, count = 1}, -- blaziken doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[175] = {
    id = 175, name = "Blaziken", monster = "Blaziken", defeats = 500, region = "hoenn",
    boss = 175, defeatsStorage = 47198, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[175])

RangerClub.TASK_IDS.HOENN_SWAMPERT = 176
RangerClub.BOSS_IDS.HOENN_SWAMPERT = 176
RangerClub.BOSSES[176] = {
    id = 176, name = "Swampert", monster = "RC Swampert", statusStorage = 47201, region = "hoenn",
    requiredItem = {itemid = 28984, count = 1}, -- swampert doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[176] = {
    id = 176, name = "Swampert", monster = "Swampert", defeats = 500, region = "hoenn",
    boss = 176, defeatsStorage = 47200, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[176])

RangerClub.TASK_IDS.HOENN_WALREIN = 177
RangerClub.BOSS_IDS.HOENN_WALREIN = 177
RangerClub.BOSSES[177] = {
    id = 177, name = "Walrein", monster = "RC Walrein", statusStorage = 47203, region = "hoenn",
    requiredItem = {itemid = 29089, count = 1}, -- walrein doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[177] = {
    id = 177, name = "Walrein", monster = "Walrein", defeats = 500, region = "hoenn",
    boss = 177, defeatsStorage = 47202, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[177])

RangerClub.TASK_IDS.HOENN_FLYGON = 178
RangerClub.BOSS_IDS.HOENN_FLYGON = 178
RangerClub.BOSSES[178] = {
    id = 178, name = "Flygon", monster = "RC Flygon", statusStorage = 47205, region = "hoenn",
    requiredItem = {itemid = 29054, count = 1}, -- flygon doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[178] = {
    id = 178, name = "Flygon", monster = "Flygon", defeats = 500, region = "hoenn",
    boss = 178, defeatsStorage = 47204, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[178])

RangerClub.TASK_IDS.SINNOH_TURTWIG = 179
RangerClub.BOSS_IDS.SINNOH_TURTWIG = 179
RangerClub.BOSSES[179] = {
    id = 179, name = "Turtwig", monster = "RC Turtwig", statusStorage = 47207, region = "sinnoh",
    requiredItem = {itemid = 30976, count = 1}, -- turtwig doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[179] = {
    id = 179, name = "Turtwig", monster = "Turtwig", defeats = 90, region = "sinnoh",
    boss = 179, defeatsStorage = 47206, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 4, items = {{itemid = 2152, count = 4, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[179])

RangerClub.TASK_IDS.SINNOH_CHIMCHAR = 180
RangerClub.BOSS_IDS.SINNOH_CHIMCHAR = 180
RangerClub.BOSSES[180] = {
    id = 180, name = "Chimchar", monster = "RC Chimchar", statusStorage = 47209, region = "sinnoh",
    requiredItem = {itemid = 30979, count = 1}, -- chimchar doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[180] = {
    id = 180, name = "Chimchar", monster = "Chimchar", defeats = 90, region = "sinnoh",
    boss = 180, defeatsStorage = 47208, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 4, items = {{itemid = 2152, count = 4, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[180])

RangerClub.TASK_IDS.SINNOH_PIPLUP = 181
RangerClub.BOSS_IDS.SINNOH_PIPLUP = 181
RangerClub.BOSSES[181] = {
    id = 181, name = "Piplup", monster = "RC Piplup", statusStorage = 47211, region = "sinnoh",
    requiredItem = {itemid = 30982, count = 1}, -- piplup doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[181] = {
    id = 181, name = "Piplup", monster = "Piplup", defeats = 90, region = "sinnoh",
    boss = 181, defeatsStorage = 47210, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 4, items = {{itemid = 2152, count = 4, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[181])

RangerClub.TASK_IDS.SINNOH_BIDOOF = 182
RangerClub.BOSS_IDS.SINNOH_BIDOOF = 182
RangerClub.BOSSES[182] = {
    id = 182, name = "Bidoof", monster = "RC Bidoof", statusStorage = 47213, region = "sinnoh",
    requiredItem = {itemid = 30988, count = 1}, -- bidoof doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[182] = {
    id = 182, name = "Bidoof", monster = "Bidoof", defeats = 25, region = "sinnoh",
    boss = 182, defeatsStorage = 47212, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[182])

RangerClub.TASK_IDS.SINNOH_STARLY = 183
RangerClub.BOSS_IDS.SINNOH_STARLY = 183
RangerClub.BOSSES[183] = {
    id = 183, name = "Starly", monster = "RC Starly", statusStorage = 47215, region = "sinnoh",
    requiredItem = {itemid = 30985, count = 1}, -- starly doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[183] = {
    id = 183, name = "Starly", monster = "Starly", defeats = 25, region = "sinnoh",
    boss = 183, defeatsStorage = 47214, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[183])

RangerClub.TASK_IDS.SINNOH_KRICKETOT = 184
RangerClub.BOSS_IDS.SINNOH_KRICKETOT = 184
RangerClub.BOSSES[184] = {
    id = 184, name = "Kricketot", monster = "RC Kricketot", statusStorage = 47217, region = "sinnoh",
    requiredItem = {itemid = 30990, count = 1}, -- kricketot doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[184] = {
    id = 184, name = "Kricketot", monster = "Kricketot", defeats = 10, region = "sinnoh",
    boss = 184, defeatsStorage = 47216, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 1, items = {{itemid = 12244, count = 10, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[184])

RangerClub.TASK_IDS.SINNOH_MEDITITE = 185
RangerClub.BOSS_IDS.SINNOH_MEDITITE = 185
RangerClub.BOSSES[185] = {
    id = 185, name = "Meditite", monster = "RC Meditite", statusStorage = 47219, region = "sinnoh",
    requiredItem = {itemid = 29031, count = 1}, -- meditite doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[185] = {
    id = 185, name = "Meditite", monster = "Meditite", defeats = 35, region = "sinnoh",
    boss = 185, defeatsStorage = 47218, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[185])

RangerClub.TASK_IDS.SINNOH_BUIZEL = 186
RangerClub.BOSS_IDS.SINNOH_BUIZEL = 186
RangerClub.BOSSES[186] = {
    id = 186, name = "Buizel", monster = "RC Buizel", statusStorage = 47221, region = "sinnoh",
    requiredItem = {itemid = 31007, count = 1}, -- buizel doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[186] = {
    id = 186, name = "Buizel", monster = "Buizel", defeats = 40, region = "sinnoh",
    boss = 186, defeatsStorage = 47220, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 3, items = {{itemid = 2152, count = 2, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[186])

RangerClub.TASK_IDS.SINNOH_GLAMEOW = 187
RangerClub.BOSS_IDS.SINNOH_GLAMEOW = 187
RangerClub.BOSSES[187] = {
    id = 187, name = "Glameow", monster = "RC Glameow", statusStorage = 47223, region = "sinnoh",
    requiredItem = {itemid = 31020, count = 1}, -- glameow doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[187] = {
    id = 187, name = "Glameow", monster = "Glameow", defeats = 40, region = "sinnoh",
    boss = 187, defeatsStorage = 47222, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 3, items = {{itemid = 2152, count = 2, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[187])

RangerClub.TASK_IDS.SINNOH_BRONZOR = 188
RangerClub.BOSS_IDS.SINNOH_BRONZOR = 188
RangerClub.BOSSES[188] = {
    id = 188, name = "Bronzor", monster = "RC Bronzor", statusStorage = 47225, region = "sinnoh",
    requiredItem = {itemid = 31025, count = 1}, -- bronzor doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[188] = {
    id = 188, name = "Bronzor", monster = "Bronzor", defeats = 35, region = "sinnoh",
    boss = 188, defeatsStorage = 47224, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[188])

RangerClub.TASK_IDS.SINNOH_BUDEW = 189
RangerClub.BOSS_IDS.SINNOH_BUDEW = 189
RangerClub.BOSSES[189] = {
    id = 189, name = "Budew", monster = "RC Budew", statusStorage = 47227, region = "sinnoh",
    requiredItem = {itemid = 30995, count = 1}, -- budew doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[189] = {
    id = 189, name = "Budew", monster = "Budew", defeats = 10, region = "sinnoh",
    boss = 189, defeatsStorage = 47226, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 1, items = {{itemid = 12244, count = 10, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[189])

RangerClub.TASK_IDS.SINNOH_PSYDUCK = 190
RangerClub.BOSS_IDS.SINNOH_PSYDUCK = 190
RangerClub.BOSSES[190] = {
    id = 190, name = "Psyduck", monster = "RC Psyduck", statusStorage = 47229, region = "sinnoh",
    requiredItem = {itemid = 12263, count = 1}, -- psyduck doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[190] = {
    id = 190, name = "Psyduck", monster = "Psyduck", defeats = 20, region = "sinnoh",
    boss = 190, defeatsStorage = 47228, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12161, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[190])

RangerClub.TASK_IDS.SINNOH_SHINX = 191
RangerClub.BOSS_IDS.SINNOH_SHINX = 191
RangerClub.BOSSES[191] = {
    id = 191, name = "Shinx", monster = "RC Shinx", statusStorage = 47231, region = "sinnoh",
    requiredItem = {itemid = 30992, count = 1}, -- shinx doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[191] = {
    id = 191, name = "Shinx", monster = "Shinx", defeats = 25, region = "sinnoh",
    boss = 191, defeatsStorage = 47230, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[191])

RangerClub.TASK_IDS.SINNOH_VOLTORB = 192
RangerClub.BOSS_IDS.SINNOH_VOLTORB = 192
RangerClub.BOSSES[192] = {
    id = 192, name = "Voltorb", monster = "RC Voltorb", statusStorage = 47233, region = "sinnoh",
    requiredItem = {itemid = 17910, count = 1}, -- voltorb doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[192] = {
    id = 192, name = "Voltorb", monster = "Voltorb", defeats = 20, region = "sinnoh",
    boss = 192, defeatsStorage = 47232, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12161, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[192])

RangerClub.TASK_IDS.SINNOH_CHINGLING = 193
RangerClub.BOSS_IDS.SINNOH_CHINGLING = 193
RangerClub.BOSSES[193] = {
    id = 193, name = "Chingling", monster = "RC Chingling", statusStorage = 47235, region = "sinnoh",
    requiredItem = {itemid = 31022, count = 1}, -- chingling doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[193] = {
    id = 193, name = "Chingling", monster = "Chingling", defeats = 10, region = "sinnoh",
    boss = 193, defeatsStorage = 47234, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 1, items = {{itemid = 12244, count = 10, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[193])

RangerClub.TASK_IDS.SINNOH_MAKUHITA = 194
RangerClub.BOSS_IDS.SINNOH_MAKUHITA = 194
RangerClub.BOSSES[194] = {
    id = 194, name = "Makuhita", monster = "RC Makuhita", statusStorage = 47237, region = "sinnoh",
    requiredItem = {itemid = 29020, count = 1}, -- makuhita doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[194] = {
    id = 194, name = "Makuhita", monster = "Makuhita", defeats = 35, region = "sinnoh",
    boss = 194, defeatsStorage = 47236, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[194])

RangerClub.TASK_IDS.SINNOH_KIRLIA = 195
RangerClub.BOSS_IDS.SINNOH_KIRLIA = 195
RangerClub.BOSSES[195] = {
    id = 195, name = "Kirlia", monster = "RC Kirlia", statusStorage = 47239, region = "sinnoh",
    requiredItem = {itemid = 29005, count = 1}, -- kirlia doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[195] = {
    id = 195, name = "Kirlia", monster = "Kirlia", defeats = 35, region = "sinnoh",
    boss = 195, defeatsStorage = 47238, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[195])

RangerClub.TASK_IDS.SINNOH_STUNKY = 196
RangerClub.BOSS_IDS.SINNOH_STUNKY = 196
RangerClub.BOSSES[196] = {
    id = 196, name = "Stunky", monster = "RC Stunky", statusStorage = 47241, region = "sinnoh",
    requiredItem = {itemid = 31023, count = 1}, -- stunky doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[196] = {
    id = 196, name = "Stunky", monster = "Stunky", defeats = 35, region = "sinnoh",
    boss = 196, defeatsStorage = 47240, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[196])

RangerClub.TASK_IDS.SINNOH_RALTS = 197
RangerClub.BOSS_IDS.SINNOH_RALTS = 197
RangerClub.BOSSES[197] = {
    id = 197, name = "Ralts", monster = "RC Ralts", statusStorage = 47243, region = "sinnoh",
    requiredItem = {itemid = 29004, count = 1}, -- ralts doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[197] = {
    id = 197, name = "Ralts", monster = "Ralts", defeats = 10, region = "sinnoh",
    boss = 197, defeatsStorage = 47242, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 1, items = {{itemid = 12244, count = 10, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[197])

RangerClub.TASK_IDS.SINNOH_SKITTY = 198
RangerClub.BOSS_IDS.SINNOH_SKITTY = 198
RangerClub.BOSSES[198] = {
    id = 198, name = "Skitty", monster = "RC Skitty", statusStorage = 47245, region = "sinnoh",
    requiredItem = {itemid = 29024, count = 1}, -- skitty doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[198] = {
    id = 198, name = "Skitty", monster = "Skitty", defeats = 25, region = "sinnoh",
    boss = 198, defeatsStorage = 47244, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[198])

RangerClub.TASK_IDS.SINNOH_UNOWN = 199
RangerClub.TASKS[199] = {
    id = 199, name = "Unown", monster = "Unown", defeats = 35, region = "sinnoh",
    boss = nil, defeatsStorage = 47246, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[199])

RangerClub.TASK_IDS.SINNOH_SHELLOS = 200
RangerClub.BOSS_IDS.SINNOH_SHELLOS = 199
RangerClub.BOSSES[199] = {
    id = 199, name = "Shellos", monster = "RC Shellos", statusStorage = 47249, region = "sinnoh",
    requiredItem = {itemid = 31011, count = 1}, -- shellos doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[200] = {
    id = 200, name = "Shellos", monster = "Shellos", defeats = 70, region = "sinnoh",
    boss = 199, defeatsStorage = 47248, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[200])

RangerClub.TASK_IDS.SINNOH_STARAVIA = 201
RangerClub.BOSS_IDS.SINNOH_STARAVIA = 200
RangerClub.BOSSES[200] = {
    id = 200, name = "Staravia", monster = "RC Staravia", statusStorage = 47251, region = "sinnoh",
    requiredItem = {itemid = 30986, count = 1}, -- staravia doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[201] = {
    id = 201, name = "Staravia", monster = "Staravia", defeats = 70, region = "sinnoh",
    boss = 200, defeatsStorage = 47250, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[201])

RangerClub.TASK_IDS.SINNOH_SNOVER = 202
RangerClub.BOSS_IDS.SINNOH_SNOVER = 201
RangerClub.BOSSES[201] = {
    id = 201, name = "Snover", monster = "RC Snover", statusStorage = 47253, region = "sinnoh",
    requiredItem = {itemid = 31048, count = 1}, -- snover doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[202] = {
    id = 202, name = "Snover", monster = "Snover", defeats = 70, region = "sinnoh",
    boss = 201, defeatsStorage = 47252, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 13182, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[202])

RangerClub.TASK_IDS.SINNOH_BIBAREL = 203
RangerClub.BOSS_IDS.SINNOH_BIBAREL = 202
RangerClub.BOSSES[202] = {
    id = 202, name = "Bibarel", monster = "RC Bibarel", statusStorage = 47255, region = "sinnoh",
    requiredItem = {itemid = 30989, count = 1}, -- bibarel doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[203] = {
    id = 203, name = "Bibarel", monster = "Bibarel", defeats = 100, region = "sinnoh",
    boss = 202, defeatsStorage = 47254, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 12161, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[203])

RangerClub.TASK_IDS.SINNOH_AZUMARILL = 204
RangerClub.BOSS_IDS.SINNOH_AZUMARILL = 203
RangerClub.BOSSES[203] = {
    id = 203, name = "Azumarill", monster = "RC Azumarill", statusStorage = 47257, region = "sinnoh",
    requiredItem = {itemid = 17984, count = 1}, -- azumarill doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[204] = {
    id = 204, name = "Azumarill", monster = "Azumarill", defeats = 100, region = "sinnoh",
    boss = 203, defeatsStorage = 47256, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 16, items = {{itemid = 12165, count = 10, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[204])

RangerClub.TASK_IDS.SINNOH_CROAGUNK = 205
RangerClub.BOSS_IDS.SINNOH_CROAGUNK = 204
RangerClub.BOSSES[204] = {
    id = 204, name = "Croagunk", monster = "RC Croagunk", statusStorage = 47259, region = "sinnoh",
    requiredItem = {itemid = 31042, count = 1}, -- croagunk doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[205] = {
    id = 205, name = "Croagunk", monster = "Croagunk", defeats = 70, region = "sinnoh",
    boss = 204, defeatsStorage = 47258, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[205])

RangerClub.TASK_IDS.SINNOH_SMEARGLE = 206
RangerClub.BOSS_IDS.SINNOH_SMEARGLE = 205
RangerClub.BOSSES[205] = {
    id = 205, name = "Smeargle", monster = "RC Smeargle", statusStorage = 47261, region = "sinnoh",
    requiredItem = {itemid = 18034, count = 1}, -- smeargle doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[206] = {
    id = 206, name = "Smeargle", monster = "Smeargle", defeats = 100, region = "sinnoh",
    boss = 205, defeatsStorage = 47260, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 16, items = {{itemid = 12165, count = 10, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[206])

RangerClub.TASK_IDS.SINNOH_HARIYAMA = 207
RangerClub.BOSS_IDS.SINNOH_HARIYAMA = 206
RangerClub.BOSSES[206] = {
    id = 206, name = "Hariyama", monster = "RC Hariyama", statusStorage = 47263, region = "sinnoh",
    requiredItem = {itemid = 29021, count = 1}, -- hariyama doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[207] = {
    id = 207, name = "Hariyama", monster = "Hariyama", defeats = 150, region = "sinnoh",
    boss = 206, defeatsStorage = 47262, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 17, items = {{itemid = 12248, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[207])

RangerClub.TASK_IDS.SINNOH_PILOSWINE = 208
RangerClub.BOSS_IDS.SINNOH_PILOSWINE = 207
RangerClub.BOSSES[207] = {
    id = 207, name = "Piloswine", monster = "RC Piloswine", statusStorage = 47265, region = "sinnoh",
    requiredItem = {itemid = 18020, count = 1}, -- piloswine doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[208] = {
    id = 208, name = "Piloswine", monster = "Piloswine", defeats = 150, region = "sinnoh",
    boss = 207, defeatsStorage = 47264, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 17, items = {{itemid = 12248, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[208])

RangerClub.TASK_IDS.SINNOH_HOUNDOUR = 209
RangerClub.BOSS_IDS.SINNOH_HOUNDOUR = 208
RangerClub.BOSSES[208] = {
    id = 208, name = "Houndour", monster = "RC Houndour", statusStorage = 47267, region = "sinnoh",
    requiredItem = {itemid = 18027, count = 1}, -- houndour doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[209] = {
    id = 209, name = "Houndour", monster = "Houndour", defeats = 100, region = "sinnoh",
    boss = 208, defeatsStorage = 47266, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 12161, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[209])

RangerClub.TASK_IDS.SINNOH_DUSCLOPS = 210
RangerClub.BOSS_IDS.SINNOH_DUSCLOPS = 209
RangerClub.BOSSES[209] = {
    id = 209, name = "Dusclops", monster = "RC Dusclops", statusStorage = 47269, region = "sinnoh",
    requiredItem = {itemid = 29080, count = 1}, -- dusclops doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[210] = {
    id = 210, name = "Dusclops", monster = "Dusclops", defeats = 100, region = "sinnoh",
    boss = 209, defeatsStorage = 47268, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 16, items = {{itemid = 12165, count = 10, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[210])

RangerClub.TASK_IDS.SINNOH_GASTLY = 211
RangerClub.BOSS_IDS.SINNOH_GASTLY = 210
RangerClub.BOSSES[210] = {
    id = 210, name = "Gastly", monster = "RC Gastly", statusStorage = 47271, region = "sinnoh",
    requiredItem = {itemid = 17902, count = 1}, -- gastly doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[211] = {
    id = 211, name = "Gastly", monster = "Gastly", defeats = 70, region = "sinnoh",
    boss = 210, defeatsStorage = 47270, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[211])

RangerClub.TASK_IDS.SINNOH_KRICKETUNE = 212
RangerClub.BOSS_IDS.SINNOH_KRICKETUNE = 211
RangerClub.BOSSES[211] = {
    id = 211, name = "Kricketune", monster = "RC Kricketune", statusStorage = 47273, region = "sinnoh",
    requiredItem = {itemid = 30991, count = 1}, -- kricketune doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[212] = {
    id = 212, name = "Kricketune", monster = "Kricketune", defeats = 150, region = "sinnoh",
    boss = 211, defeatsStorage = 47272, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 17, items = {{itemid = 12248, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[212])

RangerClub.TASK_IDS.SINNOH_TYROGUE = 213
RangerClub.BOSS_IDS.SINNOH_TYROGUE = 212
RangerClub.BOSSES[212] = {
    id = 212, name = "Tyrogue", monster = "RC Tyrogue", statusStorage = 47275, region = "sinnoh",
    requiredItem = {itemid = 18035, count = 1}, -- tyrogue doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[213] = {
    id = 213, name = "Tyrogue", monster = "Tyrogue", defeats = 70, region = "sinnoh",
    boss = 212, defeatsStorage = 47274, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[213])

RangerClub.TASK_IDS.SINNOH_ELECTRODE = 214
RangerClub.BOSS_IDS.SINNOH_ELECTRODE = 213
RangerClub.BOSSES[213] = {
    id = 213, name = "Electrode", monster = "RC Electrode", statusStorage = 47277, region = "sinnoh",
    requiredItem = {itemid = 17911, count = 1}, -- electrode doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[214] = {
    id = 214, name = "Electrode", monster = "Electrode", defeats = 150, region = "sinnoh",
    boss = 213, defeatsStorage = 47276, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 17, items = {{itemid = 12248, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[214])

RangerClub.TASK_IDS.SINNOH_FLOATZEL = 215
RangerClub.BOSS_IDS.SINNOH_FLOATZEL = 214
RangerClub.BOSSES[214] = {
    id = 214, name = "Floatzel", monster = "RC Floatzel", statusStorage = 47279, region = "sinnoh",
    requiredItem = {itemid = 31008, count = 1}, -- floatzel doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[215] = {
    id = 215, name = "Floatzel", monster = "Floatzel", defeats = 250, region = "sinnoh",
    boss = 214, defeatsStorage = 47278, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 12165, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[215])

RangerClub.TASK_IDS.SINNOH_CHATOT = 216
RangerClub.BOSS_IDS.SINNOH_CHATOT = 215
RangerClub.BOSSES[215] = {
    id = 215, name = "Chatot", monster = "RC Chatot", statusStorage = 47281, region = "sinnoh",
    requiredItem = {itemid = 31030, count = 1}, -- chatot doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[216] = {
    id = 216, name = "Chatot", monster = "Chatot", defeats = 250, region = "sinnoh",
    boss = 215, defeatsStorage = 47280, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[216])

RangerClub.TASK_IDS.SINNOH_MEDICHAM = 217
RangerClub.BOSS_IDS.SINNOH_MEDICHAM = 216
RangerClub.BOSSES[216] = {
    id = 216, name = "Medicham", monster = "RC Medicham", statusStorage = 47283, region = "sinnoh",
    requiredItem = {itemid = 29032, count = 1}, -- medicham doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[217] = {
    id = 217, name = "Medicham", monster = "Medicham", defeats = 250, region = "sinnoh",
    boss = 216, defeatsStorage = 47282, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[217])

RangerClub.TASK_IDS.SINNOH_GASTRODON = 218
RangerClub.BOSS_IDS.SINNOH_GASTRODON = 217
RangerClub.BOSSES[217] = {
    id = 217, name = "Gastrodon", monster = "RC Gastrodon", statusStorage = 47285, region = "sinnoh",
    requiredItem = {itemid = 31012, count = 1}, -- gastrodon doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[218] = {
    id = 218, name = "Gastrodon", monster = "Gastrodon", defeats = 250, region = "sinnoh",
    boss = 217, defeatsStorage = 47284, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 12165, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[218])

RangerClub.TASK_IDS.SINNOH_MAGCARGO = 219
RangerClub.BOSS_IDS.SINNOH_MAGCARGO = 218
RangerClub.BOSSES[218] = {
    id = 218, name = "Magcargo", monster = "RC Magcargo", statusStorage = 47287, region = "sinnoh",
    requiredItem = {itemid = 18018, count = 1}, -- magcargo doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[219] = {
    id = 219, name = "Magcargo", monster = "Magcargo", defeats = 250, region = "sinnoh",
    boss = 218, defeatsStorage = 47286, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[219])

RangerClub.TASK_IDS.SINNOH_MR__MIME = 220
RangerClub.BOSS_IDS.SINNOH_MR__MIME = 219
RangerClub.BOSSES[219] = {
    id = 219, name = "Mr. Mime", monster = "RC Mr. Mime", statusStorage = 47289, region = "sinnoh",
    requiredItem = {itemid = 17930, count = 1}, -- mr. mime doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[220] = {
    id = 220, name = "Mr. Mime", monster = "Mr. Mime", defeats = 250, region = "sinnoh",
    boss = 219, defeatsStorage = 47288, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[220])

RangerClub.TASK_IDS.SINNOH_PRIMEAPE = 221
RangerClub.BOSS_IDS.SINNOH_PRIMEAPE = 220
RangerClub.BOSSES[220] = {
    id = 220, name = "Primeape", monster = "RC Primeape", statusStorage = 47291, region = "sinnoh",
    requiredItem = {itemid = 17870, count = 1}, -- primeape doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[221] = {
    id = 221, name = "Primeape", monster = "Primeape", defeats = 250, region = "sinnoh",
    boss = 220, defeatsStorage = 47290, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[221])

RangerClub.TASK_IDS.SINNOH_BRONZONG = 222
RangerClub.BOSS_IDS.SINNOH_BRONZONG = 221
RangerClub.BOSSES[221] = {
    id = 221, name = "Bronzong", monster = "RC Bronzong", statusStorage = 47293, region = "sinnoh",
    requiredItem = {itemid = 31026, count = 1}, -- bronzong doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[222] = {
    id = 222, name = "Bronzong", monster = "Bronzong", defeats = 250, region = "sinnoh",
    boss = 221, defeatsStorage = 47292, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 12165, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[222])

RangerClub.TASK_IDS.SINNOH_CHIMECHO = 223
RangerClub.BOSS_IDS.SINNOH_CHIMECHO = 222
RangerClub.BOSSES[222] = {
    id = 222, name = "Chimecho", monster = "RC Chimecho", statusStorage = 47295, region = "sinnoh",
    requiredItem = {itemid = 29082, count = 1}, -- chimecho doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[223] = {
    id = 223, name = "Chimecho", monster = "Chimecho", defeats = 250, region = "sinnoh",
    boss = 222, defeatsStorage = 47294, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[223])

RangerClub.TASK_IDS.SINNOH_STEELIX = 224
RangerClub.BOSS_IDS.SINNOH_STEELIX = 223
RangerClub.BOSSES[223] = {
    id = 223, name = "Steelix", monster = "RC Steelix", statusStorage = 47297, region = "sinnoh",
    requiredItem = {itemid = 18007, count = 1}, -- steelix doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[224] = {
    id = 224, name = "Steelix", monster = "Steelix", defeats = 250, region = "sinnoh",
    boss = 223, defeatsStorage = 47296, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[224])

RangerClub.TASK_IDS.SINNOH_CHANSEY = 225
RangerClub.BOSS_IDS.SINNOH_CHANSEY = 224
RangerClub.BOSSES[224] = {
    id = 224, name = "Chansey", monster = "RC Chansey", statusStorage = 47299, region = "sinnoh",
    requiredItem = {itemid = 12268, count = 1}, -- chansey doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[225] = {
    id = 225, name = "Chansey", monster = "Chansey", defeats = 250, region = "sinnoh",
    boss = 224, defeatsStorage = 47298, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[225])

RangerClub.TASK_IDS.SINNOH_ZANGOOSE = 226
RangerClub.BOSS_IDS.SINNOH_ZANGOOSE = 225
RangerClub.BOSSES[225] = {
    id = 225, name = "Zangoose", monster = "RC Zangoose", statusStorage = 47301, region = "sinnoh",
    requiredItem = {itemid = 29059, count = 1}, -- zangoose doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[226] = {
    id = 226, name = "Zangoose", monster = "Zangoose", defeats = 250, region = "sinnoh",
    boss = 225, defeatsStorage = 47300, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 2675, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[226])

RangerClub.TASK_IDS.SINNOH_TORTERRA = 227
RangerClub.BOSS_IDS.SINNOH_TORTERRA = 226
RangerClub.BOSSES[226] = {
    id = 226, name = "Torterra", monster = "RC Torterra", statusStorage = 47303, region = "sinnoh",
    requiredItem = {itemid = 30978, count = 1}, -- torterra doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[227] = {
    id = 227, name = "Torterra", monster = "Torterra", defeats = 500, region = "sinnoh",
    boss = 226, defeatsStorage = 47302, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[227])

RangerClub.TASK_IDS.SINNOH_INFERNAPE = 228
RangerClub.BOSS_IDS.SINNOH_INFERNAPE = 227
RangerClub.BOSSES[227] = {
    id = 227, name = "Infernape", monster = "RC Infernape", statusStorage = 47305, region = "sinnoh",
    requiredItem = {itemid = 30981, count = 1}, -- infernape doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[228] = {
    id = 228, name = "Infernape", monster = "Infernape", defeats = 500, region = "sinnoh",
    boss = 227, defeatsStorage = 47304, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[228])

RangerClub.TASK_IDS.SINNOH_EMPOLEON = 229
RangerClub.BOSS_IDS.SINNOH_EMPOLEON = 228
RangerClub.BOSSES[228] = {
    id = 228, name = "Empoleon", monster = "RC Empoleon", statusStorage = 47307, region = "sinnoh",
    requiredItem = {itemid = 30984, count = 1}, -- empoleon doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[229] = {
    id = 229, name = "Empoleon", monster = "Empoleon", defeats = 500, region = "sinnoh",
    boss = 228, defeatsStorage = 47306, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[229])

RangerClub.TASK_IDS.SINNOH_SCIZOR = 230
RangerClub.BOSS_IDS.SINNOH_SCIZOR = 229
RangerClub.BOSSES[229] = {
    id = 229, name = "Scizor", monster = "RC Scizor", statusStorage = 47309, region = "sinnoh",
    requiredItem = {itemid = 18011, count = 1}, -- scizor doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[230] = {
    id = 230, name = "Scizor", monster = "Scizor", defeats = 400, region = "sinnoh",
    boss = 229, defeatsStorage = 47308, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[230])

RangerClub.TASK_IDS.UNOVA_SNIVY = 231
RangerClub.BOSS_IDS.UNOVA_SNIVY = 230
RangerClub.BOSSES[230] = {
    id = 230, name = "Snivy", monster = "RC Snivy", statusStorage = 47311, region = "unova",
    requiredItem = {itemid = 34333, count = 1}, -- snivy doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[231] = {
    id = 231, name = "Snivy", monster = "Snivy", defeats = 90, region = "unova",
    boss = 230, defeatsStorage = 47310, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 4, items = {{itemid = 2152, count = 4, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[231])

RangerClub.TASK_IDS.UNOVA_TEPIG = 232
RangerClub.BOSS_IDS.UNOVA_TEPIG = 231
RangerClub.BOSSES[231] = {
    id = 231, name = "Tepig", monster = "RC Tepig", statusStorage = 47313, region = "unova",
    requiredItem = {itemid = 34336, count = 1}, -- tepig doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[232] = {
    id = 232, name = "Tepig", monster = "Tepig", defeats = 90, region = "unova",
    boss = 231, defeatsStorage = 47312, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 4, items = {{itemid = 2152, count = 4, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[232])

RangerClub.TASK_IDS.UNOVA_OSHAWOTT = 233
RangerClub.BOSS_IDS.UNOVA_OSHAWOTT = 232
RangerClub.BOSSES[232] = {
    id = 232, name = "Oshawott", monster = "RC Oshawott", statusStorage = 47315, region = "unova",
    requiredItem = {itemid = 34339, count = 1}, -- oshawott doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[233] = {
    id = 233, name = "Oshawott", monster = "Oshawott", defeats = 90, region = "unova",
    boss = 232, defeatsStorage = 47314, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 4, items = {{itemid = 2152, count = 4, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[233])

RangerClub.TASK_IDS.UNOVA_PATRAT = 234
RangerClub.BOSS_IDS.UNOVA_PATRAT = 233
RangerClub.BOSSES[233] = {
    id = 233, name = "Patrat", monster = "RC Patrat", statusStorage = 47317, region = "unova",
    requiredItem = {itemid = 34342, count = 1}, -- patrat doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[234] = {
    id = 234, name = "Patrat", monster = "Patrat", defeats = 25, region = "unova",
    boss = 233, defeatsStorage = 47316, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[234])

RangerClub.TASK_IDS.UNOVA_WOOBAT = 235
RangerClub.BOSS_IDS.UNOVA_WOOBAT = 234
RangerClub.BOSSES[234] = {
    id = 234, name = "Woobat", monster = "RC Woobat", statusStorage = 47319, region = "unova",
    requiredItem = {itemid = 34364, count = 1}, -- woobat doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[235] = {
    id = 235, name = "Woobat", monster = "Woobat", defeats = 40, region = "unova",
    boss = 234, defeatsStorage = 47318, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 3, items = {{itemid = 2152, count = 2, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[235])

RangerClub.TASK_IDS.UNOVA_PURRLOIN = 236
RangerClub.BOSS_IDS.UNOVA_PURRLOIN = 235
RangerClub.BOSSES[235] = {
    id = 235, name = "Purrloin", monster = "RC Purrloin", statusStorage = 47321, region = "unova",
    requiredItem = {itemid = 34347, count = 1}, -- purrloin doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[236] = {
    id = 236, name = "Purrloin", monster = "Purrloin", defeats = 35, region = "unova",
    boss = 235, defeatsStorage = 47320, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[236])

RangerClub.TASK_IDS.UNOVA_TRUBBISH = 237
RangerClub.BOSS_IDS.UNOVA_TRUBBISH = 236
RangerClub.BOSSES[236] = {
    id = 236, name = "Trubbish", monster = "RC Trubbish", statusStorage = 47323, region = "unova",
    requiredItem = {itemid = 34405, count = 1}, -- trubbish doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[237] = {
    id = 237, name = "Trubbish", monster = "Trubbish", defeats = 40, region = "unova",
    boss = 236, defeatsStorage = 47322, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 3, items = {{itemid = 2152, count = 2, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[237])

RangerClub.TASK_IDS.UNOVA_MINCCINO = 238
RangerClub.BOSS_IDS.UNOVA_MINCCINO = 237
RangerClub.BOSSES[237] = {
    id = 237, name = "Minccino", monster = "RC Minccino", statusStorage = 47325, region = "unova",
    requiredItem = {itemid = 34409, count = 1}, -- minccino doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[238] = {
    id = 238, name = "Minccino", monster = "Minccino", defeats = 35, region = "unova",
    boss = 237, defeatsStorage = 47324, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[238])

RangerClub.TASK_IDS.UNOVA_PIDOVE = 239
RangerClub.BOSS_IDS.UNOVA_PIDOVE = 238
RangerClub.BOSSES[238] = {
    id = 238, name = "Pidove", monster = "RC Pidove", statusStorage = 47327, region = "unova",
    requiredItem = {itemid = 34357, count = 1}, -- pidove doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[239] = {
    id = 239, name = "Pidove", monster = "Pidove", defeats = 25, region = "unova",
    boss = 238, defeatsStorage = 47326, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[239])

RangerClub.TASK_IDS.UNOVA_DEERLING = 240
RangerClub.BOSS_IDS.UNOVA_DEERLING = 239
RangerClub.BOSSES[239] = {
    id = 239, name = "Deerling", monster = "RC Deerling", statusStorage = 47329, region = "unova",
    requiredItem = {itemid = 34422, count = 1}, -- deerling doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[240] = {
    id = 240, name = "Deerling", monster = "Deerling", defeats = 40, region = "unova",
    boss = 239, defeatsStorage = 47328, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 3, items = {{itemid = 2152, count = 2, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[240])

RangerClub.TASK_IDS.UNOVA_VENIPEDE = 241
RangerClub.BOSS_IDS.UNOVA_VENIPEDE = 240
RangerClub.BOSSES[240] = {
    id = 240, name = "Venipede", monster = "RC Venipede", statusStorage = 47331, region = "unova",
    requiredItem = {itemid = 34380, count = 1}, -- venipede doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[241] = {
    id = 241, name = "Venipede", monster = "Venipede", defeats = 25, region = "unova",
    boss = 240, defeatsStorage = 47330, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[241])

RangerClub.TASK_IDS.UNOVA_SHELMET = 242
RangerClub.BOSS_IDS.UNOVA_SHELMET = 241
RangerClub.BOSSES[241] = {
    id = 241, name = "Shelmet", monster = "RC Shelmet", statusStorage = 47333, region = "unova",
    requiredItem = {itemid = 34453, count = 1}, -- shelmet doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[242] = {
    id = 242, name = "Shelmet", monster = "Shelmet", defeats = 40, region = "unova",
    boss = 241, defeatsStorage = 47332, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 3, items = {{itemid = 2152, count = 2, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[242])

RangerClub.TASK_IDS.UNOVA_SEWADDLE = 243
RangerClub.BOSS_IDS.UNOVA_SEWADDLE = 242
RangerClub.BOSSES[242] = {
    id = 242, name = "Sewaddle", monster = "RC Sewaddle", statusStorage = 47335, region = "unova",
    requiredItem = {itemid = 34377, count = 1}, -- sewaddle doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[243] = {
    id = 243, name = "Sewaddle", monster = "Sewaddle", defeats = 25, region = "unova",
    boss = 242, defeatsStorage = 47334, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 12244, count = 15, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[243])

RangerClub.TASK_IDS.UNOVA_KARRABLAST = 244
RangerClub.BOSS_IDS.UNOVA_KARRABLAST = 243
RangerClub.BOSSES[243] = {
    id = 243, name = "Karrablast", monster = "RC Karrablast", statusStorage = 47337, region = "unova",
    requiredItem = {itemid = 34425, count = 1}, -- karrablast doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[244] = {
    id = 244, name = "Karrablast", monster = "Karrablast", defeats = 40, region = "unova",
    boss = 243, defeatsStorage = 47336, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 3, items = {{itemid = 2152, count = 2, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[244])

RangerClub.TASK_IDS.UNOVA_FOONGUS = 245
RangerClub.BOSS_IDS.UNOVA_FOONGUS = 244
RangerClub.BOSSES[244] = {
    id = 244, name = "Foongus", monster = "RC Foongus", statusStorage = 47339, region = "unova",
    requiredItem = {itemid = 34427, count = 1}, -- foongus doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[245] = {
    id = 245, name = "Foongus", monster = "Foongus", defeats = 35, region = "unova",
    boss = 244, defeatsStorage = 47338, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[245])

RangerClub.TASK_IDS.UNOVA_SANDILE = 246
RangerClub.BOSS_IDS.UNOVA_SANDILE = 245
RangerClub.BOSSES[245] = {
    id = 245, name = "Sandile", monster = "RC Sandile", statusStorage = 47341, region = "unova",
    requiredItem = {itemid = 34388, count = 1}, -- sandile doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[246] = {
    id = 246, name = "Sandile", monster = "Sandile", defeats = 40, region = "unova",
    boss = 245, defeatsStorage = 47340, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 3, items = {{itemid = 2152, count = 2, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[246])

RangerClub.TASK_IDS.UNOVA_BLITZLE = 247
RangerClub.BOSS_IDS.UNOVA_BLITZLE = 246
RangerClub.BOSSES[246] = {
    id = 246, name = "Blitzle", monster = "RC Blitzle", statusStorage = 47343, region = "unova",
    requiredItem = {itemid = 34359, count = 1}, -- blitzle doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[247] = {
    id = 247, name = "Blitzle", monster = "Blitzle", defeats = 35, region = "unova",
    boss = 246, defeatsStorage = 47342, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[247])

RangerClub.TASK_IDS.UNOVA_GOTHITA = 248
RangerClub.BOSS_IDS.UNOVA_GOTHITA = 247
RangerClub.BOSSES[247] = {
    id = 247, name = "Gothita", monster = "RC Gothita", statusStorage = 47345, region = "unova",
    requiredItem = {itemid = 34411, count = 1}, -- gothita doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[248] = {
    id = 248, name = "Gothita", monster = "Gothita", defeats = 35, region = "unova",
    boss = 247, defeatsStorage = 47344, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[248])

RangerClub.TASK_IDS.UNOVA_SUNKERN = 249
RangerClub.BOSS_IDS.UNOVA_SUNKERN = 248
RangerClub.BOSSES[248] = {
    id = 248, name = "Sunkern", monster = "RC Sunkern", statusStorage = 47347, region = "unova",
    requiredItem = {itemid = 17991, count = 1}, -- sunkern doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[249] = {
    id = 249, name = "Sunkern", monster = "Sunkern", defeats = 10, region = "unova",
    boss = 248, defeatsStorage = 47346, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 1, items = {{itemid = 12244, count = 10, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[249])

RangerClub.TASK_IDS.UNOVA_ROGGENROLA = 250
RangerClub.BOSS_IDS.UNOVA_ROGGENROLA = 249
RangerClub.BOSSES[249] = {
    id = 249, name = "Roggenrola", monster = "RC Roggenrola", statusStorage = 47349, region = "unova",
    requiredItem = {itemid = 34361, count = 1}, -- roggenrola doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[250] = {
    id = 250, name = "Roggenrola", monster = "Roggenrola", defeats = 35, region = "unova",
    boss = 249, defeatsStorage = 47348, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[250])

RangerClub.TASK_IDS.UNOVA_SOLOSIS = 251
RangerClub.BOSS_IDS.UNOVA_SOLOSIS = 250
RangerClub.BOSSES[250] = {
    id = 250, name = "Solosis", monster = "RC Solosis", statusStorage = 47351, region = "unova",
    requiredItem = {itemid = 34414, count = 1}, -- solosis doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 1, maxcount = 10, unique = nil}}}
}
RangerClub.TASKS[251] = {
    id = 251, name = "Solosis", monster = "Solosis", defeats = 35, region = "unova",
    boss = 250, defeatsStorage = 47350, requiredRank = RangerClub.RANK_IDS.ROOKIE,
    rewards = {experience = 0, points = 2, items = {{itemid = 2687, count = 30, unique = nil}, {itemid = 12249, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.ROOKIE].tasks, RangerClub.TASKS[251])

RangerClub.TASK_IDS.UNOVA_BOLDORE = 252
RangerClub.BOSS_IDS.UNOVA_BOLDORE = 251
RangerClub.BOSSES[251] = {
    id = 251, name = "Boldore", monster = "RC Boldore", statusStorage = 47353, region = "unova",
    requiredItem = {itemid = 34362, count = 1}, -- boldore doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[252] = {
    id = 252, name = "Boldore", monster = "Boldore", defeats = 100, region = "unova",
    boss = 251, defeatsStorage = 47352, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 12161, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[252])

RangerClub.TASK_IDS.UNOVA_WATCHOG = 253
RangerClub.BOSS_IDS.UNOVA_WATCHOG = 252
RangerClub.BOSSES[252] = {
    id = 252, name = "Watchog", monster = "RC Watchog", statusStorage = 47355, region = "unova",
    requiredItem = {itemid = 34343, count = 1}, -- watchog doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[253] = {
    id = 253, name = "Watchog", monster = "Watchog", defeats = 70, region = "unova",
    boss = 252, defeatsStorage = 47354, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 13182, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[253])

RangerClub.TASK_IDS.UNOVA_AUDINO = 254
RangerClub.BOSS_IDS.UNOVA_AUDINO = 253
RangerClub.BOSSES[253] = {
    id = 253, name = "Audino", monster = "RC Audino", statusStorage = 47357, region = "unova",
    requiredItem = {itemid = 34368, count = 1}, -- audino doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[254] = {
    id = 254, name = "Audino", monster = "Audino", defeats = 70, region = "unova",
    boss = 253, defeatsStorage = 47356, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[254])

RangerClub.TASK_IDS.UNOVA_PALPITOAD = 255
RangerClub.BOSS_IDS.UNOVA_PALPITOAD = 254
RangerClub.BOSSES[254] = {
    id = 254, name = "Palpitoad", monster = "RC Palpitoad", statusStorage = 47359, region = "unova",
    requiredItem = {itemid = 34373, count = 1}, -- palpitoad doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[255] = {
    id = 255, name = "Palpitoad", monster = "Palpitoad", defeats = 100, region = "unova",
    boss = 254, defeatsStorage = 47358, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 12161, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[255])

RangerClub.TASK_IDS.UNOVA_CUBCHOO = 256
RangerClub.BOSS_IDS.UNOVA_CUBCHOO = 255
RangerClub.BOSSES[255] = {
    id = 255, name = "Cubchoo", monster = "RC Cubchoo", statusStorage = 47361, region = "unova",
    requiredItem = {itemid = 34450, count = 1}, -- cubchoo doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[256] = {
    id = 256, name = "Cubchoo", monster = "Cubchoo", defeats = 70, region = "unova",
    boss = 255, defeatsStorage = 47360, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[256])

RangerClub.TASK_IDS.UNOVA_HERDIER = 257
RangerClub.BOSS_IDS.UNOVA_HERDIER = 256
RangerClub.BOSSES[256] = {
    id = 256, name = "Herdier", monster = "RC Herdier", statusStorage = 47363, region = "unova",
    requiredItem = {itemid = 34345, count = 1}, -- herdier doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[257] = {
    id = 257, name = "Herdier", monster = "Herdier", defeats = 100, region = "unova",
    boss = 256, defeatsStorage = 47362, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 12161, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[257])

RangerClub.TASK_IDS.UNOVA_LIEPARD = 258
RangerClub.BOSS_IDS.UNOVA_LIEPARD = 257
RangerClub.BOSSES[257] = {
    id = 257, name = "Liepard", monster = "RC Liepard", statusStorage = 47365, region = "unova",
    requiredItem = {itemid = 34348, count = 1}, -- liepard doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[258] = {
    id = 258, name = "Liepard", monster = "Liepard", defeats = 150, region = "unova",
    boss = 257, defeatsStorage = 47364, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 17, items = {{itemid = 12248, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[258])

RangerClub.TASK_IDS.UNOVA_MIENFOO = 259
RangerClub.BOSS_IDS.UNOVA_MIENFOO = 258
RangerClub.BOSSES[258] = {
    id = 258, name = "Mienfoo", monster = "RC Mienfoo", statusStorage = 47367, region = "unova",
    requiredItem = {itemid = 34456, count = 1}, -- mienfoo doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[259] = {
    id = 259, name = "Mienfoo", monster = "Mienfoo", defeats = 70, region = "unova",
    boss = 258, defeatsStorage = 47366, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[259])

RangerClub.TASK_IDS.UNOVA_PAWNIARD = 260
RangerClub.BOSS_IDS.UNOVA_PAWNIARD = 259
RangerClub.BOSSES[259] = {
    id = 259, name = "Pawniard", monster = "RC Pawniard", statusStorage = 47369, region = "unova",
    requiredItem = {itemid = 34461, count = 1}, -- pawniard doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[260] = {
    id = 260, name = "Pawniard", monster = "Pawniard", defeats = 70, region = "unova",
    boss = 259, defeatsStorage = 47368, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 13182, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[260])

RangerClub.TASK_IDS.UNOVA_DUOSION = 261
RangerClub.BOSS_IDS.UNOVA_DUOSION = 260
RangerClub.BOSSES[260] = {
    id = 260, name = "Duosion", monster = "RC Duosion", statusStorage = 47371, region = "unova",
    requiredItem = {itemid = 34415, count = 1}, -- duosion doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[261] = {
    id = 261, name = "Duosion", monster = "Duosion", defeats = 100, region = "unova",
    boss = 260, defeatsStorage = 47370, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 12161, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[261])

RangerClub.TASK_IDS.UNOVA_DARUMAKA = 262
RangerClub.BOSS_IDS.UNOVA_DARUMAKA = 261
RangerClub.BOSSES[261] = {
    id = 261, name = "Darumaka", monster = "RC Darumaka", statusStorage = 47373, region = "unova",
    requiredItem = {itemid = 34391, count = 1}, -- darumaka doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[262] = {
    id = 262, name = "Darumaka", monster = "Darumaka", defeats = 70, region = "unova",
    boss = 261, defeatsStorage = 47372, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[262])

RangerClub.TASK_IDS.UNOVA_DRIFBLIM = 263
RangerClub.BOSS_IDS.UNOVA_DRIFBLIM = 262
RangerClub.BOSSES[262] = {
    id = 262, name = "Drifblim", monster = "RC Drifblim", statusStorage = 47375, region = "unova",
    requiredItem = {itemid = 31015, count = 1}, -- drifblim doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[263] = {
    id = 263, name = "Drifblim", monster = "Drifblim", defeats = 150, region = "unova",
    boss = 262, defeatsStorage = 47374, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 17, items = {{itemid = 12248, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[263])

RangerClub.TASK_IDS.UNOVA_GARBODOR = 264
RangerClub.BOSS_IDS.UNOVA_GARBODOR = 263
RangerClub.BOSSES[263] = {
    id = 263, name = "Garbodor", monster = "RC Garbodor", statusStorage = 47377, region = "unova",
    requiredItem = {itemid = 34406, count = 1}, -- garbodor doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[264] = {
    id = 264, name = "Garbodor", monster = "Garbodor", defeats = 150, region = "unova",
    boss = 263, defeatsStorage = 47376, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 17, items = {{itemid = 12248, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[264])

RangerClub.TASK_IDS.UNOVA_GOTHORITA = 265
RangerClub.BOSS_IDS.UNOVA_GOTHORITA = 264
RangerClub.BOSSES[264] = {
    id = 264, name = "Gothorita", monster = "RC Gothorita", statusStorage = 47379, region = "unova",
    requiredItem = {itemid = 34412, count = 1}, -- gothorita doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[265] = {
    id = 265, name = "Gothorita", monster = "Gothorita", defeats = 150, region = "unova",
    boss = 264, defeatsStorage = 47378, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 17, items = {{itemid = 12248, count = 5, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[265])

RangerClub.TASK_IDS.UNOVA_SWADLOON = 266
RangerClub.BOSS_IDS.UNOVA_SWADLOON = 265
RangerClub.BOSSES[265] = {
    id = 265, name = "Swadloon", monster = "RC Swadloon", statusStorage = 47381, region = "unova",
    requiredItem = {itemid = 34378, count = 1}, -- swadloon doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 10, maxcount = 20, unique = nil}}}
}
RangerClub.TASKS[266] = {
    id = 266, name = "Swadloon", monster = "Swadloon", defeats = 100, region = "unova",
    boss = 265, defeatsStorage = 47380, requiredRank = RangerClub.RANK_IDS.MENTOR,
    rewards = {experience = 0, points = 15, items = {{itemid = 12161, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.MENTOR].tasks, RangerClub.TASKS[266])

RangerClub.TASK_IDS.UNOVA_ZEBSTRIKA = 267
RangerClub.BOSS_IDS.UNOVA_ZEBSTRIKA = 266
RangerClub.BOSSES[266] = {
    id = 266, name = "Zebstrika", monster = "RC Zebstrika", statusStorage = 47383, region = "unova",
    requiredItem = {itemid = 34360, count = 1}, -- zebstrika doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[267] = {
    id = 267, name = "Zebstrika", monster = "Zebstrika", defeats = 250, region = "unova",
    boss = 266, defeatsStorage = 47382, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 12165, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[267])

RangerClub.TASK_IDS.UNOVA_STUNFISK = 268
RangerClub.BOSS_IDS.UNOVA_STUNFISK = 267
RangerClub.BOSSES[267] = {
    id = 267, name = "Stunfisk", monster = "RC Stunfisk", statusStorage = 47385, region = "unova",
    requiredItem = {itemid = 34455, count = 1}, -- stunfisk doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[268] = {
    id = 268, name = "Stunfisk", monster = "Stunfisk", defeats = 250, region = "unova",
    boss = 267, defeatsStorage = 47384, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 2675, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[268])

RangerClub.TASK_IDS.UNOVA_GURDURR = 269
RangerClub.BOSS_IDS.UNOVA_GURDURR = 268
RangerClub.BOSSES[268] = {
    id = 268, name = "Gurdurr", monster = "RC Gurdurr", statusStorage = 47387, region = "unova",
    requiredItem = {itemid = 34370, count = 1}, -- gurdurr doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[269] = {
    id = 269, name = "Gurdurr", monster = "Gurdurr", defeats = 250, region = "unova",
    boss = 268, defeatsStorage = 47386, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[269])

RangerClub.TASK_IDS.UNOVA_ABSOL = 270
RangerClub.BOSS_IDS.UNOVA_ABSOL = 269
RangerClub.BOSSES[269] = {
    id = 269, name = "Absol", monster = "RC Absol", statusStorage = 47389, region = "unova",
    requiredItem = {itemid = 29083, count = 1}, -- absol doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[270] = {
    id = 270, name = "Absol", monster = "Absol", defeats = 250, region = "unova",
    boss = 269, defeatsStorage = 47388, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 2675, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[270])

RangerClub.TASK_IDS.UNOVA_EXCADRILL = 271
RangerClub.BOSS_IDS.UNOVA_EXCADRILL = 270
RangerClub.BOSSES[270] = {
    id = 270, name = "Excadrill", monster = "RC Excadrill", statusStorage = 47391, region = "unova",
    requiredItem = {itemid = 34367, count = 1}, -- excadrill doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[271] = {
    id = 271, name = "Excadrill", monster = "Excadrill", defeats = 250, region = "unova",
    boss = 270, defeatsStorage = 47390, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[271])

RangerClub.TASK_IDS.UNOVA_SEVIPER = 272
RangerClub.BOSS_IDS.UNOVA_SEVIPER = 271
RangerClub.BOSSES[271] = {
    id = 271, name = "Seviper", monster = "RC Seviper", statusStorage = 47393, region = "unova",
    requiredItem = {itemid = 29060, count = 1}, -- seviper doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[272] = {
    id = 272, name = "Seviper", monster = "Seviper", defeats = 250, region = "unova",
    boss = 271, defeatsStorage = 47392, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 2675, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[272])

RangerClub.TASK_IDS.UNOVA_BEARTIC = 273
RangerClub.BOSS_IDS.UNOVA_BEARTIC = 272
RangerClub.BOSSES[272] = {
    id = 272, name = "Beartic", monster = "RC Beartic", statusStorage = 47395, region = "unova",
    requiredItem = {itemid = 34451, count = 1}, -- beartic doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[273] = {
    id = 273, name = "Beartic", monster = "Beartic", defeats = 250, region = "unova",
    boss = 272, defeatsStorage = 47394, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 2675, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[273])

RangerClub.TASK_IDS.UNOVA_HEATMOR = 274
RangerClub.BOSS_IDS.UNOVA_HEATMOR = 273
RangerClub.BOSSES[273] = {
    id = 273, name = "Heatmor", monster = "RC Heatmor", statusStorage = 47397, region = "unova",
    requiredItem = {itemid = 34468, count = 1}, -- heatmor doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[274] = {
    id = 274, name = "Heatmor", monster = "Heatmor", defeats = 250, region = "unova",
    boss = 273, defeatsStorage = 47396, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 2675, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[274])

RangerClub.TASK_IDS.UNOVA_AMOONGUSS = 275
RangerClub.BOSS_IDS.UNOVA_AMOONGUSS = 274
RangerClub.BOSSES[274] = {
    id = 274, name = "Amoonguss", monster = "RC Amoonguss", statusStorage = 47399, region = "unova",
    requiredItem = {itemid = 34428, count = 1}, -- amoonguss doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[275] = {
    id = 275, name = "Amoonguss", monster = "Amoonguss", defeats = 250, region = "unova",
    boss = 274, defeatsStorage = 47398, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 12165, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[275])

RangerClub.TASK_IDS.UNOVA_DURANT = 276
RangerClub.BOSS_IDS.UNOVA_DURANT = 275
RangerClub.BOSSES[275] = {
    id = 275, name = "Durant", monster = "RC Durant", statusStorage = 47401, region = "unova",
    requiredItem = {itemid = 34469, count = 1}, -- durant doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[276] = {
    id = 276, name = "Durant", monster = "Durant", defeats = 250, region = "unova",
    boss = 275, defeatsStorage = 47400, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 2675, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[276])

RangerClub.TASK_IDS.UNOVA_SCRAFTY = 277
RangerClub.BOSS_IDS.UNOVA_SCRAFTY = 276
RangerClub.BOSSES[276] = {
    id = 276, name = "Scrafty", monster = "RC Scrafty", statusStorage = 47403, region = "unova",
    requiredItem = {itemid = 34397, count = 1}, -- scrafty doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[277] = {
    id = 277, name = "Scrafty", monster = "Scrafty", defeats = 250, region = "unova",
    boss = 276, defeatsStorage = 47402, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[277])

RangerClub.TASK_IDS.UNOVA_GOLURK = 278
RangerClub.BOSS_IDS.UNOVA_GOLURK = 277
RangerClub.BOSSES[277] = {
    id = 277, name = "Golurk", monster = "RC Golurk", statusStorage = 47405, region = "unova",
    requiredItem = {itemid = 34460, count = 1}, -- golurk doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 30, maxcount = 50, unique = nil}}}
}
RangerClub.TASKS[278] = {
    id = 278, name = "Golurk", monster = "Golurk", defeats = 250, region = "unova",
    boss = 277, defeatsStorage = 47404, requiredRank = RangerClub.RANK_IDS.COORDINATOR,
    rewards = {experience = 0, points = 30, items = {{itemid = 12165, count = 20, unique = nil}}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COORDINATOR].tasks, RangerClub.TASKS[278])

RangerClub.TASK_IDS.UNOVA_SERPERIOR = 279
RangerClub.BOSS_IDS.UNOVA_SERPERIOR = 278
RangerClub.BOSSES[278] = {
    id = 278, name = "Serperior", monster = "RC Serperior", statusStorage = 47407, region = "unova",
    requiredItem = {itemid = 34335, count = 1}, -- serperior doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[279] = {
    id = 279, name = "Serperior", monster = "Serperior", defeats = 500, region = "unova",
    boss = 278, defeatsStorage = 47406, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[279])

RangerClub.TASK_IDS.UNOVA_EMBOAR = 280
RangerClub.BOSS_IDS.UNOVA_EMBOAR = 279
RangerClub.BOSSES[279] = {
    id = 279, name = "Emboar", monster = "RC Emboar", statusStorage = 47409, region = "unova",
    requiredItem = {itemid = 34338, count = 1}, -- emboar doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[280] = {
    id = 280, name = "Emboar", monster = "Emboar", defeats = 500, region = "unova",
    boss = 279, defeatsStorage = 47408, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[280])

RangerClub.TASK_IDS.UNOVA_SAMUROTT = 281
RangerClub.BOSS_IDS.UNOVA_SAMUROTT = 280
RangerClub.BOSSES[280] = {
    id = 280, name = "Samurott", monster = "RC Samurott", statusStorage = 47411, region = "unova",
    requiredItem = {itemid = 34341, count = 1}, -- samurott doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[281] = {
    id = 281, name = "Samurott", monster = "Samurott", defeats = 500, region = "unova",
    boss = 280, defeatsStorage = 47410, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[281])

RangerClub.TASK_IDS.UNOVA_CRYOGONAL = 282
RangerClub.BOSS_IDS.UNOVA_CRYOGONAL = 281
RangerClub.BOSSES[281] = {
    id = 281, name = "Cryogonal", monster = "RC Cryogonal", statusStorage = 47413, region = "unova",
    requiredItem = {itemid = 34452, count = 1}, -- cryogonal doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[282] = {
    id = 282, name = "Cryogonal", monster = "Cryogonal", defeats = 500, region = "unova",
    boss = 281, defeatsStorage = 47412, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[282])

RangerClub.TASK_IDS.UNOVA_TYRANITAR = 283
RangerClub.BOSS_IDS.UNOVA_TYRANITAR = 282
RangerClub.BOSSES[282] = {
    id = 282, name = "Tyranitar", monster = "RC Tyranitar", statusStorage = 47415, region = "unova",
    requiredItem = {itemid = 18047, count = 1}, -- tyranitar doll
    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = 50, maxcount = 80, unique = nil}}}
}
RangerClub.TASKS[283] = {
    id = 283, name = "Tyranitar", monster = "Tyranitar", defeats = 500, region = "unova",
    boss = 282, defeatsStorage = 47414, requiredRank = RangerClub.RANK_IDS.COACH,
    rewards = {experience = 0, points = 50, items = {}}
}
table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.COACH].tasks, RangerClub.TASKS[283])

