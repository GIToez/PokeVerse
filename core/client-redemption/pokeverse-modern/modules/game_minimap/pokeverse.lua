-- PokeVerse world map: the map picture, city names (full map only) and the guide NPC marks.
-- The names and regions are map_labels.lua's (scripts/mapper/build_map_labels.py).

MAPMARK_TICK = 0
MAPMARK_QUESTION = 1
MAPMARK_EXCLAMATION = 2
MAPMARK_STAR = 3
MAPMARK_CROSS = 4
MAPMARK_TEMPLE = 5
MAPMARK_KISS = 6
MAPMARK_SHOVEL = 7
MAPMARK_SWORD = 8
MAPMARK_FLAG = 9
MAPMARK_LOCK = 10
MAPMARK_BAG = 11
MAPMARK_SKULL = 12
MAPMARK_DOLLAR = 13
MAPMARK_REDNORTH = 14
MAPMARK_REDSOUTH = 15
MAPMARK_REDEAST = 16
MAPMARK_REDWEST = 17
MAPMARK_GREENNORTH = 18
MAPMARK_GREENSOUTH = 19

local GUIDES = {}
GUIDES["Tangelo"] = { -- Guide Cary
    {position = {x = 2745, y = 2829, z = 6}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 2756, y = 2819, z = 5}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 2764, y = 2831, z = 6}, type = MAPMARK_BAG, description = "Food Shop"},
    {position = {x = 2724, y = 2857, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
}

GUIDES["Mandarin North"] = { -- Guide Ross
    {position = {x = 2985, y = 2251, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 2939, y = 2231, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 2956, y = 2253, z = 5}, type = MAPMARK_BAG, description = "Food Shop"},
    {position = {x = 2967, y = 2294, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
}

GUIDES["Kumquat"] = { -- Guide Jay
    {position = {x = 3527, y = 1667, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 3516, y = 1694, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 3490, y = 1717, z = 6}, type = MAPMARK_BAG, description = "Food Shop"},
    {position = {x = 3466, y = 1762, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
}

GUIDES["Mikan"] = { -- Guide Everitt
    {position = {x = 2710, y = 2451, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 2758, y = 2437, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 2678, y = 2502, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
}

GUIDES["Pummelo"] = { -- Guide Jocelyn
    {position = {x = 3050, y = 1697, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 3066, y = 1664, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 3087, y = 1666, z = 7}, type = MAPMARK_BAG, description = "Food Shop"},
    {position = {x = 3083, y = 1744, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
}

GUIDES["Ascorbia"] = { -- Guide David
    {position = {x = 4410, y = 1745, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 4434, y = 1716, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 4420, y = 1728, z = 7}, type = MAPMARK_BAG, description = "Food Shop"},
    {position = {x = 4427, y = 1783, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
}

GUIDES["Trovitopolis"] = { -- Guide Emmerson
    {position = {x = 3494, y = 3244, z = 6}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 3490, y = 3213, z = 6}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 3468, y = 3221, z = 6}, type = MAPMARK_BAG, description = "Food Shop"},
    {position = {x = 3425, y = 3228, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
}

GUIDES["Moro"] = { -- Guide Thurstan
    {position = {x = 4159, y = 2970, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 4164, y = 2955, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 4221, y = 2933, z = 7}, type = MAPMARK_BAG, description = "Food Shop"},
    {position = {x = 4261, y = 2927, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
}

GUIDES["Sunburst"] = { -- Guide Brendan
    {position = {x = 3039, y = 2542, z = 5}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 3037, y = 2641, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
}

GUIDES["Viridian"] = { -- Guide Chesley
    {position = {x = 3309, y = 538, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart and Bank"},
    {position = {x = 3295, y = 564, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 3332, y = 550, z = 7}, type = MAPMARK_BAG, description = "Food Shop"},
    {position = {x = 3267, y = 571, z = 7}, type = MAPMARK_BAG, description = "Berries Shop and Furniture Shop"},
    {position = {x = 3254, y = 565, z = 7}, type = MAPMARK_SWORD, description = "GYM"},
    {position = {x = 3270, y = 528, z = 7}, type = MAPMARK_STAR, description = "Guild House"},
    {position = {x = 3265, y = 600, z = 7}, type = MAPMARK_STAR, description = "Travel Balloon"},
    {position = {x = 3299, y = 551, z = 7}, type = MAPMARK_STAR, description = "Ranger Club"},
}

GUIDES["Pewter"] = { -- Guide Emil
    {position = {x = 3336, y = 276, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart and Bank"},
    {position = {x = 3307, y = 296, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 3257, y = 293, z = 7}, type = MAPMARK_BAG, description = "Food Shop"},
    {position = {x = 3276, y = 254, z = 7}, type = MAPMARK_BAG, description = "Berries Shop"},
    {position = {x = 3292, y = 253, z = 7}, type = MAPMARK_SWORD, description = "GYM"},
    {position = {x = 3263, y = 281, z = 7}, type = MAPMARK_STAR, description = "Museum"},
    {position = {x = 3272, y = 316, z = 7}, type = MAPMARK_BAG, description = "Furniture Shop"},
    {position = {x = 3326, y = 246, z = 7}, type = MAPMARK_STAR, description = "Guild House"},
    {position = {x = 3290, y = 291, z = 7}, type = MAPMARK_STAR, description = "Ranger Club"},
    {position = {x = 3336, y = 310, z = 7}, type = MAPMARK_STAR, description = "Travel Train"},
}

GUIDES["Cerulean"] = { -- Guide Maddox
    {position = {x = 3859, y = 295, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart and Bank"},
    {position = {x = 3884, y = 314, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 3872, y = 331, z = 7}, type = MAPMARK_BAG, description = "Food Shop"},
    {position = {x = 3919, y = 303, z = 7}, type = MAPMARK_BAG, description = "Bike Shop"},
    {position = {x = 3866, y = 339, z = 7}, type = MAPMARK_BAG, description = "Furniture Shop"},
    {position = {x = 3919, y = 265, z = 7}, type = MAPMARK_SWORD, description = "GYM"},
    {position = {x = 3864, y = 261, z = 7}, type = MAPMARK_STAR, description = "Daycare"},
    {position = {x = 3883, y = 249, z = 7}, type = MAPMARK_STAR, description = "Guild House"},
    {position = {x = 3874, y = 308, z = 7}, type = MAPMARK_STAR, description = "Ranger Club"},
    {position = {x = 3939, y = 268, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
    {position = {x = 3884, y = 273, z = 7}, type = MAPMARK_STAR, description = "Travel Train"},
    {position = {x = 3868, y = 271, z = 7}, type = MAPMARK_BAG, description = "Berry Shop"},
}

GUIDES["Saffron"] = { -- Guide Andie
    {position = {x = 3955, y = 482, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart and Bank"},
    {position = {x = 3942, y = 471, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 3964, y = 448, z = 7}, type = MAPMARK_BAG, description = "Food Shop and Furniture Shop"},
    {position = {x = 3969, y = 462, z = 7}, type = MAPMARK_SWORD, description = "GYM"},
    {position = {x = 3876, y = 487, z = 7}, type = MAPMARK_STAR, description = "Silph Co."},
    {position = {x = 4006, y = 464, z = 7}, type = MAPMARK_STAR, description = "Guild House"},
    {position = {x = 3895, y = 464, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
    {position = {x = 3886, y = 464, z = 7}, type = MAPMARK_STAR, description = "Travel Balloon"},
    {position = {x = 3945, y = 454, z = 7}, type = MAPMARK_BAG, description = "Berry Shop"},
}

GUIDES["Celadon"] = { -- Guide Augustine
    {position = {x = 3677, y = 423, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart, Bank and Berries Shop"},
    {position = {x = 3701, y = 436, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 3672, y = 415, z = 7}, type = MAPMARK_BAG, description = "Food Shop"},
    {position = {x = 3662, y = 405, z = 7}, type = MAPMARK_SWORD, description = "GYM"},
    {position = {x = 3688, y = 405, z = 7}, type = MAPMARK_STAR, description = "Shopping"},
    {position = {x = 3729, y = 466, z = 7}, type = MAPMARK_STAR, description = "Guild House"},
    {position = {x = 3689, y = 450, z = 7}, type = MAPMARK_STAR, description = "Ranger Club"},
    {position = {x = 3657, y = 476, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
    {position = {x = 3630, y = 443, z = 7}, type = MAPMARK_STAR, description = "Casino"},
}

GUIDES["Vermilion"] = { -- Guide Ron
    {position = {x = 3925, y = 636, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 3968, y = 640, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 3902, y = 643, z = 7}, type = MAPMARK_BAG, description = "Food Shop"},
    {position = {x = 3965, y = 660, z = 7}, type = MAPMARK_BAG, description = "Berries Shop"},
    {position = {x = 3965, y = 627, z = 7}, type = MAPMARK_BAG, description = "Furniture Shop"},
    {position = {x = 3929, y = 661, z = 7}, type = MAPMARK_SWORD, description = "GYM"},
    {position = {x = 3865, y = 637, z = 7}, type = MAPMARK_STAR, description = "S. S. Anne"},
    {position = {x = 4007, y = 639, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
    {position = {x = 3902, y = 593, z = 7}, type = MAPMARK_STAR, description = "Guild House"},
    {position = {x = 3941, y = 591, z = 7}, type = MAPMARK_STAR, description = "Ranger Club"},
}

GUIDES["Fuchsia"] = { -- Guide Weldon
    {position = {x = 3893, y = 842, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart and Bank"},
    {position = {x = 3860, y = 844, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 3847, y = 841, z = 7}, type = MAPMARK_BAG, description = "Food Shop"},
    {position = {x = 3828, y = 846, z = 7}, type = MAPMARK_BAG, description = "Berries Shop"},
    {position = {x = 3922, y = 794, z = 7}, type = MAPMARK_STAR, description = "Safari Zone Center"},
    {position = {x = 3857, y = 808, z = 7}, type = MAPMARK_SWORD, description = "GYM"},
    {position = {x = 3824, y = 802, z = 7}, type = MAPMARK_STAR, description = "Guild House"},
    {position = {x = 3879, y = 854, z = 7}, type = MAPMARK_STAR, description = "Ranger Club"},
    {position = {x = 3841, y = 873, z = 7}, type = MAPMARK_BAG, description = "Furniture Shop"},
}

GUIDES["Cinnabar"] = { -- Guide Fran
    {position = {x = 3348, y = 1049, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart and Bank"},
    {position = {x = 3370, y = 1048, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 3336, y = 1015, z = 7}, type = MAPMARK_BAG, description = "Food Shop"},
    {position = {x = 3384, y = 1030, z = 7}, type = MAPMARK_BAG, description = "Berries Shop"},
    {position = {x = 3366, y = 1006, z = 7}, type = MAPMARK_SWORD, description = "GYM"},
    {position = {x = 3373, y = 1075, z = 7}, type = MAPMARK_STAR, description = "S. S. Anne"},
    {position = {x = 3398, y = 1000, z = 7}, type = MAPMARK_STAR, description = "Guild House"},
}

GUIDES["Lavender"] = { -- Guide Darby
    {position = {x = 4170, y = 572, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart and Bank"},
    {position = {x = 4188, y = 554, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 4215, y = 574, z = 7}, type = MAPMARK_BAG, description = "Food Shop"},
    {position = {x = 4136, y = 553, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
    {position = {x = 4179, y = 552, z = 7}, type = MAPMARK_STAR, description = "Ranger Club"},
    {position = {x = 4210, y = 551, z = 7}, type = MAPMARK_BAG, description = "Berries Shop"},
}

GUIDES["Tutorial"] = {
    {position = {x = 5018, y = 758, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 5033, y = 741, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 5020, y = 788, z = 7}, type = MAPMARK_STAR, description = "Professor Oak Lab"},
}

-- generated town marks (scripts/mapper/build_town_marks.py): begin
-- the Pokemon Center, Poke Mart, fly taxi and ships of the towns of Johto, Hoenn, Sinnoh and Unova
GUIDES["Azalea"] = { -- Johto
    {position = {x = 2391, y = 1038, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 2376, y = 1029, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Blackthorn"] = { -- Johto
    {position = {x = 2727, y = 385, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 2760, y = 342, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Cherrygrove"] = { -- Johto
    {position = {x = 2542, y = 834, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 2561, y = 824, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Cianwood"] = { -- Johto
    {position = {x = 1908, y = 638, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1915, y = 658, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Ecruteak"] = { -- Johto
    {position = {x = 2294, y = 407, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 2317, y = 384, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 2260, y = 401, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["Goldenrod"] = { -- Johto
    {position = {x = 2286, y = 726, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 2252, y = 714, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 2260, y = 718, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["Mahogany"] = { -- Johto
    {position = {x = 2532, y = 391, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 2543, y = 382, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 2517, y = 383, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["New Bark"] = { -- Johto
    {position = {x = 2717, y = 805, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
}
GUIDES["Olivine"] = { -- Johto
    {position = {x = 2113, y = 497, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 2131, y = 466, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 2125, y = 480, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
    {position = {x = 2135, y = 566, z = 5}, type = MAPMARK_FLAG, description = "Travel Ship"},
}
GUIDES["Violet"] = { -- Johto
    {position = {x = 2518, y = 563, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 2538, y = 553, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 2546, y = 555, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["Accumula"] = { -- Unova
    {position = {x = 1213, y = 681, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1229, y = 668, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Aspertia"] = { -- Unova
    {position = {x = 238, y = 719, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 256, y = 725, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 219, y = 683, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["Black"] = { -- Unova
    {position = {x = 1025, y = 517, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1040, y = 521, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Castelia"] = { -- Unova
    {position = {x = 761, y = 765, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 755, y = 726, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 721, y = 838, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
    {position = {x = 811, y = 722, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["Driftveil"] = { -- Unova
    {position = {x = 487, y = 566, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 494, y = 587, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 471, y = 522, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["Floccesy"] = { -- Unova
    {position = {x = 286, y = 626, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 302, y = 627, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Humilau"] = { -- Unova
    {position = {x = 1307, y = 308, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1290, y = 309, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Icirrus"] = { -- Unova
    {position = {x = 489, y = 249, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 472, y = 242, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Lacunosa"] = { -- Unova
    {position = {x = 1107, y = 294, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1124, y = 295, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Lentimas"] = { -- Unova
    {position = {x = 1131, y = 494, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1147, y = 494, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Mistralton"] = { -- Unova
    {position = {x = 234, y = 417, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 258, y = 418, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Nacrene"] = { -- Unova
    {position = {x = 1077, y = 635, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1065, y = 622, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Nimbasa"] = { -- Unova
    {position = {x = 751, y = 533, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 773, y = 516, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 785, y = 592, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["Nuvema"] = { -- Unova
    {position = {x = 1256, y = 858, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
}
GUIDES["Opelucid"] = { -- Unova
    {position = {x = 716, y = 290, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 731, y = 304, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 728, y = 259, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["Striaton"] = { -- Unova
    {position = {x = 1218, y = 595, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1211, y = 602, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Undella"] = { -- Unova
    {position = {x = 1176, y = 442, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1175, y = 448, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 1222, y = 484, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
}
GUIDES["Virbank"] = { -- Unova
    {position = {x = 407, y = 765, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 394, y = 773, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Canalave"] = { -- Sinnoh
    {position = {x = 675, y = 3120, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 695, y = 3102, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 727, y = 3096, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
}
GUIDES["Celestic"] = { -- Sinnoh
    {position = {x = 1242, y = 2878, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
}
GUIDES["Eterna"] = { -- Sinnoh
    {position = {x = 1034, y = 2873, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1021, y = 2890, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 1012, y = 2830, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["Fight Area"] = { -- Sinnoh
    {position = {x = 1448, y = 2808, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1447, y = 2846, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
}
GUIDES["Floaroma"] = { -- Sinnoh
    {position = {x = 862, y = 3033, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 855, y = 3044, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Hearthome"] = { -- Sinnoh
    {position = {x = 1274, y = 3071, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1284, y = 3097, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 1297, y = 3012, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["Jubilife"] = { -- Sinnoh
    {position = {x = 826, y = 3155, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 811, y = 3133, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 772, y = 3109, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["Oreburgh"] = { -- Sinnoh
    {position = {x = 1052, y = 3131, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1057, y = 3146, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Pastoria"] = { -- Sinnoh
    {position = {x = 1345, y = 3252, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1364, y = 3265, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Resort Area"] = { -- Sinnoh
    {position = {x = 1652, y = 2835, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
}
GUIDES["Sandgem"] = { -- Sinnoh
    {position = {x = 825, y = 3305, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 846, y = 3304, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Snowpoint"] = { -- Sinnoh
    {position = {x = 1138, y = 2569, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1150, y = 2578, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 1194, y = 2548, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
}
GUIDES["Solaceon"] = { -- Sinnoh
    {position = {x = 1378, y = 2985, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1393, y = 2990, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Sunyshore"] = { -- Sinnoh
    {position = {x = 1816, y = 3195, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1805, y = 3217, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 1831, y = 3155, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["Survival Area"] = { -- Sinnoh
    {position = {x = 1602, y = 2709, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
}
GUIDES["Twinleaf"] = { -- Sinnoh
    {position = {x = 737, y = 3376, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
}
GUIDES["Valor Lakefront"] = { -- Sinnoh
    {position = {x = 1567, y = 3233, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
}
GUIDES["Veilstone"] = { -- Sinnoh
    {position = {x = 1580, y = 2975, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1567, y = 2960, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 1525, y = 2946, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["Dewford"] = { -- Hoenn
    {position = {x = 408, y = 2005, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 412, y = 1997, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 453, y = 1992, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
}
GUIDES["Fallarbor"] = { -- Hoenn
    {position = {x = 475, y = 1143, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 479, y = 1135, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 486, y = 1213, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["Fortree"] = { -- Hoenn
    {position = {x = 996, y = 1151, z = 5}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1000, y = 1143, z = 5}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Lavaridge"] = { -- Hoenn
    {position = {x = 572, y = 1326, z = 5}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 576, y = 1318, z = 5}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Lilycove"] = { -- Hoenn
    {position = {x = 1354, y = 1313, z = 6}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1358, y = 1305, z = 6}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 1197, y = 1359, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
    {position = {x = 1304, y = 1313, z = 6}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["Littleroot"] = { -- Hoenn
    {position = {x = 513, y = 1832, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
}
GUIDES["Mauville"] = { -- Hoenn
    {position = {x = 777, y = 1451, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 781, y = 1443, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 807, y = 1427, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["Mossdeep"] = { -- Hoenn
    {position = {x = 1732, y = 1429, z = 6}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1736, y = 1421, z = 6}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 1757, y = 1405, z = 6}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["Oldale"] = { -- Hoenn
    {position = {x = 519, y = 1709, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 523, y = 1701, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Pacifidlog"] = { -- Hoenn
    {position = {x = 1311, y = 1762, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1315, y = 1754, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Petalburg"] = { -- Hoenn
    {position = {x = 396, y = 1689, z = 6}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 400, y = 1681, z = 6}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 294, y = 1699, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
}
GUIDES["Rustboro"] = { -- Hoenn
    {position = {x = 256, y = 1506, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 260, y = 1498, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 298, y = 1470, z = 7}, type = MAPMARK_STAR, description = "Travel Fly"},
}
GUIDES["Slateport"] = { -- Hoenn
    {position = {x = 728, y = 1787, z = 6}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 732, y = 1779, z = 6}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
    {position = {x = 750, y = 1737, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
    {position = {x = 658, y = 1905, z = 6}, type = MAPMARK_FLAG, description = "Travel Ship"},
}
GUIDES["Sootopolis"] = { -- Hoenn
    {position = {x = 1576, y = 1547, z = 5}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 1580, y = 1539, z = 5}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
GUIDES["Verdanturf"] = { -- Hoenn
    {position = {x = 544, y = 1510, z = 7}, type = MAPMARK_TEMPLE, description = "Pokemon Center"},
    {position = {x = 548, y = 1502, z = 7}, type = MAPMARK_DOLLAR, description = "Poke Mart"},
}
-- generated town marks: end

-- the guide marks' icons (scripts/mapper/make_mark_icons.py), from the first words in a mark's name
-- that have one; a gym shows its town's badge
local MARKS = '/modules/game_minimap/images/marks/'
local MARK_SIZE = { width = 14, height = 14 }
local MARK_WORDS = {
    { 'pokemon center', 'center' }, { 'poke mart', 'mart' }, { 'gym', 'gym' }, { 'food', 'food' },
    { 'berr', 'berry' }, { 'furniture', 'furniture' }, { 'bike', 'bike' }, { 'shopping', 'shopping' },
    { 'guild', 'guild' }, { 'ranger', 'ranger' }, { 'daycare', 'daycare' }, { 'casino', 'casino' },
    { 'museum', 'museum' }, { 'safari', 'safari' }, { 'silph', 'silph' }, { 'oak', 'lab' },
    { 'travel ship', 'ship' }, { 's. s. anne', 'ship' }, { 'travel fly', 'fly' }, { 'travel train', 'train' },
    { 'travel balloon', 'balloon' },
}
local GYM_BADGES = {
    Pewter = 'boulder', Cerulean = 'cascade', Vermilion = 'thunder', Celadon = 'rainbow', Fuchsia = 'soul',
    Saffron = 'marsh', Cinnabar = 'volcano', Viridian = 'earth',
}

local function markIcon(town, description)
    local name = description:lower()
    local icon, at
    for _, entry in ipairs(MARK_WORDS) do
        local found = name:find(entry[1], 1, true)
        if found and (not at or found < at) then
            icon, at = entry[2], found
        end
    end
    if icon == 'gym' and GYM_BADGES[town] then
        icon = 'gym_' .. GYM_BADGES[town]
    end
    return MARKS .. (icon or 'place')
end

for town, marks in pairs(GUIDES) do
    for _, mark in ipairs(marks) do
        mark.icon = markIcon(town, mark.description)
    end
end

-- Create Map Mark offers the guide marks' icons first, then the classic flags (0-19, saved as numbers)
local PLAYER_MARKS = {
    { 'center', 'Pokemon Center' }, { 'mart', 'Poke Mart' }, { 'gym', 'Gym' }, { 'gym_boulder', 'Boulder Badge' },
    { 'gym_cascade', 'Cascade Badge' }, { 'gym_thunder', 'Thunder Badge' }, { 'gym_rainbow', 'Rainbow Badge' },
    { 'gym_soul', 'Soul Badge' }, { 'gym_marsh', 'Marsh Badge' }, { 'gym_volcano', 'Volcano Badge' },
    { 'gym_earth', 'Earth Badge' }, { 'lab', 'Lab' }, { 'daycare', 'Day Care' }, { 'ranger', 'Ranger Club' },
    { 'guild', 'Guild' }, { 'food', 'Food' }, { 'berry', 'Berries' }, { 'shopping', 'Shopping' },
    { 'furniture', 'Furniture' }, { 'bike', 'Bike Shop' }, { 'casino', 'Casino' }, { 'museum', 'Museum' },
    { 'safari', 'Safari Zone' }, { 'silph', 'Silph Co.' }, { 'ship', 'Boat' }, { 'fly', 'Flying taxi' },
    { 'train', 'Train' }, { 'balloon', 'Balloon' }, { 'place', 'Place' },
}
local CLASSIC_FLAGS = { 'Tick', 'Question', 'Exclamation', 'Star', 'Cross', 'Temple', 'Kiss', 'Shovel', 'Sword',
    'Flag', 'Lock', 'Bag', 'Skull', 'Dollar', 'Red north', 'Red south', 'Red east', 'Red west', 'Green north',
    'Green south' }
local markStyleLoaded = false

local baseAddFlag = UIMinimap.addFlag
function UIMinimap:addFlag(pos, icon, description, temporary)
    baseAddFlag(self, pos, icon, description, temporary)
    local flag = pos and self:getFlag(pos)
    if flag and type(icon) == 'string' and flag.icon == icon and icon:find(MARKS, 1, true) == 1 then
        flag:setSize(MARK_SIZE)
    end
end

function UIMinimap:createFlagWindow(pos)
    if self.flagWindow or not pos then
        return
    end
    if not markStyleLoaded then
        g_ui.importStyle('/modules/game_minimap/marks')
        markStyleLoaded = true
    end
    local window = g_ui.createWidget('PokeverseMarkWindow', rootWidget)
    self.flagWindow = window
    window:getChildById('position'):setText(string.format('%i, %i, %i', pos.x, pos.y, pos.z))
    local description = window:getChildById('description')
    local grid = window:getChildById('marks')

    local group = UIRadioGroup.create()
    local function addChoice(icon, image, size, tooltip)
        local box = g_ui.createWidget('PokeverseMarkCheckBox', grid)
        box.icon = icon
        box:setIcon(image)
        box:setIconSize(size)
        box:setIconOffset({ x = math.floor((20 - size.width) / 2), y = math.floor((20 - size.height) / 2) })
        box:setTooltip(tr(tooltip))
        group:addWidget(box)
    end
    for _, mark in ipairs(PLAYER_MARKS) do
        addChoice(MARKS .. mark[1], MARKS .. mark[1], MARK_SIZE, mark[2])
    end
    for i, name in ipairs(CLASSIC_FLAGS) do
        addChoice(i - 1, '/images/game/minimap/flag' .. (i - 1), { width = 11, height = 11 }, name)
    end
    group:selectWidget(group:getFirstWidget())

    local function accept()
        self:addFlag(pos, group:getSelectedWidget().icon, description:getText())
        self:destroyFlagWindow()
    end
    local function cancel()
        self:destroyFlagWindow()
    end
    window:getChildById('okButton').onClick = accept
    window:getChildById('cancelButton').onClick = cancel
    window.onEnter = accept
    window.onEscape = cancel
    window.onDestroy = function()
        group:destroy()
    end
    description:focus()
end

local cityLabels = {}
local guidesEnabled = true

local function removeGuides(minimap)
    for _, city in pairs(GUIDES) do
        for _, mark in pairs(city) do
            local flag = minimap:getFlag(mark.position, mark.type, tr(mark.description))
            if flag then
                flag:destroy()
            end
        end
    end
end

local function addGuides(minimap)
    for _, city in pairs(GUIDES) do
        for _, mark in pairs(city) do
            minimap:addFlag(mark.position, mark.icon, tr(mark.description), true)
            local flag = minimap:getFlag(mark.position)
            if flag and flag.icon == mark.icon then
                flag:setSize(MARK_SIZE)
            end
        end
    end
end

-- Position readout at the bottom of the minimap (and the full map): the player's position,
-- or the tile under the mouse while hovering the map. A click on it copies the text.
local coordsLabel = nil

local function formatPosition(pos)
    return string.format('%d, %d, %d', pos.x, pos.y, pos.z)
end

local function showPlayerPosition()
    if not coordsLabel then
        return
    end
    local player = g_game.getLocalPlayer()
    local pos = player and player:getPosition()
    coordsLabel:setText(pos and formatPosition(pos) or '')
end

local function createCoordsLabel(minimap)
    coordsLabel = g_ui.createWidget('UILabel', minimap)
    coordsLabel:setId('coordsLabel')
    coordsLabel:addAnchor(AnchorLeft, 'parent', AnchorLeft)
    coordsLabel:addAnchor(AnchorBottom, 'parent', AnchorBottom)
    coordsLabel:setMarginLeft(1)
    coordsLabel:setMarginBottom(1)
    coordsLabel:setFont('verdana-11px-rounded')
    coordsLabel:setColor('#ffffff')
    coordsLabel:setBackgroundColor('#000000aa')
    coordsLabel:setPaddingLeft(3)
    coordsLabel:setPaddingRight(3)
    coordsLabel:setTextAutoResize(true)
    coordsLabel:setPhantom(false)
    coordsLabel:setTooltip(tr('Click to copy the position'))
    coordsLabel.onClick = function(widget)
        local text = widget:getText()
        if text ~= '' then
            g_window.setClipboardText(text)
            modules.game_textmessage.displayStatusMessage(tr('Position copied: %s', text))
        end
        return true
    end

    minimap.onMouseMove = function(widget, mousePos)
        -- the map keeps receiving moves over the label, which copies the player's position
        if coordsLabel:containsPoint(mousePos) then
            showPlayerPosition()
            return false
        end
        local pos = widget:getTilePosition(mousePos)
        if pos and pos.x > 0 and pos.x < 65535 then
            coordsLabel:setText(formatPosition(pos))
        end
        return false
    end
    minimap.onHoverChange = function(widget, hovered)
        if not hovered then
            showPlayerPosition()
        end
    end
end

-- Quest marks: the marks the server puts on the map (doPlayerAddMapMark: Gary Oak's search spot, Officer
-- Jenny's posters, the Nest Trees...). The minimap gets them as ordinary flags; they are also kept here, per
-- character, for the Pokepedia's world map (QuestMarks.list) and so the minimap can show the ones on other
-- floors: faded, at their spot on the floor in view, with an arrow up or down.
QuestMarks = {}
local questMarkListeners = {}
local floorGhosts = {}
local ghostFloor

local function questMarksKey()
    return ((g_game.getCharacterName() or ''):gsub('[^%w]', '_'))
end

function QuestMarks.list()
    local node = g_settings.getNode('QuestMarks') or {}
    local mine = node[questMarksKey()]
    return type(mine) == 'table' and mine or {}
end

local function saveQuestMarks(list)
    local node = g_settings.getNode('QuestMarks') or {}
    node[questMarksKey()] = list
    g_settings.setNode('QuestMarks', node)
end

local function questMarksChanged()
    for _, listener in ipairs(questMarkListeners) do
        pcall(listener)
    end
end

-- fn() runs whenever a quest mark comes or goes (the world map redraws its layer)
function QuestMarks.listen(fn)
    table.insert(questMarkListeners, fn)
end

function QuestMarks.unlisten(fn)
    table.removevalue(questMarkListeners, fn)
end

local function samePos(a, b)
    return a.x == b.x and a.y == b.y and a.z == b.z
end

function QuestMarks.remove(pos)
    local list, kept = QuestMarks.list(), {}
    for _, mark in ipairs(list) do
        if not samePos(mark, pos) then
            kept[#kept + 1] = mark
        end
    end
    saveQuestMarks(kept)
    local minimap = getMiniMapUi()
    if minimap then
        minimap:removeFlag(pos)
    end
    QuestMarks.refreshFloors(true)
    questMarksChanged()
end

local function onServerMark(pos, icon, description)
    if not pos or not g_game.isOnline() then
        return
    end
    local list = QuestMarks.list()
    for i, mark in ipairs(list) do
        if samePos(mark, pos) then
            table.remove(list, i)
            break
        end
    end
    list[#list + 1] = { x = pos.x, y = pos.y, z = pos.z, icon = icon, description = description or '' }
    saveQuestMarks(list)
    QuestMarks.refreshFloors(true)
    questMarksChanged()
end

local function onServerMarkRemoved(pos)
    if pos then
        QuestMarks.remove(pos)
    end
end

-- the quest marks on other floors, drawn faded on the floor in view with an arrow towards theirs
function QuestMarks.refreshFloors(force)
    local minimap = getMiniMapUi()
    if not minimap or minimap:isDestroyed() then
        return
    end
    local camera = minimap:getCameraPosition()
    if not camera or (camera.z == ghostFloor and not force) then
        return
    end
    ghostFloor = camera.z
    for _, ghost in ipairs(floorGhosts) do
        if not ghost:isDestroyed() then
            ghost:destroy()
        end
    end
    floorGhosts = {}
    for _, mark in ipairs(QuestMarks.list()) do
        if mark.z ~= camera.z then
            local up = mark.z < camera.z -- a smaller z is a floor higher up
            local ghost = g_ui.createWidget('MinimapFlag')
            minimap:insertChild(1, ghost)
            ghost.pos = { x = mark.x, y = mark.y, z = camera.z }
            ghost.questMark = true
            if type(tonumber(mark.icon)) == 'number' then
                ghost:setIcon('/images/game/minimap/flag' .. mark.icon)
            else
                ghost:setIcon(resolvepath(mark.icon, 1))
            end
            ghost:setOpacity(0.5)
            ghost:setTooltip(string.format('%s\n%s', mark.description or '',
                up and tr('On a floor above') or tr('On a floor below')))
            local arrow = g_ui.createWidget('UIWidget', ghost)
            arrow:setImageSource('/modules/game_pokepedia/images/' .. (up and 'icon_floor_up' or 'icon_floor_down'))
            arrow:setSize({ width = 9, height = 9 })
            arrow:setPhantom(true)
            arrow:addAnchor(AnchorLeft, 'parent', AnchorRight)
            arrow:addAnchor(AnchorBottom, 'parent', AnchorTop)
            arrow:setMarginLeft(-3)
            arrow:setMarginBottom(-3)
            minimap:centerInPosition(ghost, ghost.pos)
            floorGhosts[#floorGhosts + 1] = ghost
        end
    end
end

local questMarksAttached
local function attachQuestMarks(minimap)
    if not questMarksAttached then
        questMarksAttached = true
        connect(g_game, { onAddAutomapFlag = onServerMark, onRemoveAutomapFlag = onServerMarkRemoved })
    end
    if minimap and not minimap.questMarksHooked then
        minimap.questMarksHooked = true
        connect(minimap, { onCameraPositionChange = function() QuestMarks.refreshFloors() end })
    end
    QuestMarks.refreshFloors(true)
end

PokeverseMap = {}

function PokeverseMap.load(minimap)
    g_minimap.loadImage('/images/map', { x = 0, y = 0, z = 7 }, 0.5)

    if not coordsLabel or coordsLabel:isDestroyed() then
        createCoordsLabel(minimap)
    end
    mapController:registerEvents(LocalPlayer, {
        onPositionChange = showPlayerPosition
    })
    showPlayerPosition()

    for _, label in pairs(cityLabels) do
        label:destroy()
    end
    cityLabels = {}
    for _, city in ipairs(MAP_LABELS) do
        if city.kind == 'city' then
            local label = g_ui.createWidget('MinimapFlag')
            minimap:insertChild(1, label)
            label.pos = city.position
            label:setText(city.name)
            label:setFont('sans-bold-16px')
            label:setTextAutoResize(true)
            label:setVisible(minimap.fullMapView == true)
            minimap:centerInPosition(label, label.pos)
            cityLabels[#cityLabels + 1] = label
        end
    end

    if modules.client_options and modules.client_options.getOption then
        guidesEnabled = modules.client_options.getOption('displayMapGuides') ~= false
    end
    removeGuides(minimap)
    if guidesEnabled then
        addGuides(minimap)
    end
    attachQuestMarks(minimap)
end

-- The order the boxes are tried in where they overlap, as the sounds' and the server's weather
-- boxes go (sounds_pokeverse.lua): Johto over Hoenn's sea, Unova over Hoenn's north (Nuvema is at
-- y 863, inside both), Sinnoh over Hoenn's south. MAP_REGIONS' own order is the Places list's.
local REGION_LOOKUP = { 'johto', 'orange', 'unova', 'sinnoh', 'hoenn', 'other' }

-- the region a position is in: the first box in REGION_LOOKUP's order, the rest is Kanto
function PokeverseMap.regionAt(pos)
    local byId = {}
    for _, region in ipairs(MAP_REGIONS) do
        byId[region.id] = region
    end
    for _, id in ipairs(REGION_LOOKUP) do
        local region = byId[id]
        if region and region.from and pos.x >= region.from.x and pos.x <= region.to.x and pos.y >= region.from.y and
            pos.y <= region.to.y then
            return region.id
        end
    end
    return 'kanto'
end

function PokeverseMap.getRegions()
    return MAP_REGIONS
end

function PokeverseMap.getLabels()
    return MAP_LABELS
end

-- the Pokepedia map's Places list: { { name, town, region, kind, position, type, icon } }. Towns
-- (kind 'town'), routes and landmarks have no type; a route's or landmark's town is its group's name.
function PokeverseMap.getPlaces()
    local places = {}
    local townRegion = {}
    for _, label in ipairs(MAP_LABELS) do
        local place = { name = label.name, region = label.region, kind = label.kind, position = label.position }
        if label.kind == 'city' then
            place.kind = 'town'
            place.town = label.name
            townRegion[label.name] = label.region
        elseif label.kind == 'route' then
            place.town = tr('Routes')
        else
            place.town = tr('Landmarks')
        end
        places[#places + 1] = place
    end
    for town, marks in pairs(GUIDES) do
        local region = townRegion[town] or (marks[1] and PokeverseMap.regionAt(marks[1].position)) or 'kanto'
        for _, mark in ipairs(marks) do
            places[#places + 1] = { name = tr(mark.description), town = town, region = region, position = mark.position,
                type = mark.type, icon = mark.icon }
        end
    end
    return places
end

function PokeverseMap.setFullMapView(fullMapView)
    for _, label in pairs(cityLabels) do
        label:setVisible(fullMapView)
    end
end

function setGuidesDisplay(enabled)
    guidesEnabled = enabled
    local minimap = getMiniMapUi()
    if not minimap then
        return
    end
    removeGuides(minimap)
    if enabled and g_game.isOnline() then
        addGuides(minimap)
    end
end
