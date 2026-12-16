-- Written by scripts/mapper/make_quest_hubs.py from the map (the labs build_labs.py copied, the
-- Marts, nest trees and water near them). Don't edit: run it again. Used by config/questAliases.lua.

QUEST_HUBS.johto = {
    marks = {
        order = { { pos = { x = 2559, y = 826, z = 7 }, text = "Cherrygrove PokeMart" } },
        assistant = { { pos = { x = 2755, y = 840, z = 7 }, text = "Assistant Corwin" } },
        nest = { { pos = { x = 2760, y = 841, z = 7 }, text = "Nest Tree" }, { pos = { x = 2765, y = 840, z = 7 }, text = "Nest Tree" }, { pos = { x = 2775, y = 829, z = 7 }, text = "Nest Tree" }, { pos = { x = 2736, y = 829, z = 7 }, text = "Nest Tree" }, { pos = { x = 2739, y = 863, z = 7 }, text = "Nest Tree" } },
        water = { { pos = { x = 2780, y = 847, z = 7 }, text = "Water to fish in" } },
    },
    -- johto: its Old Rod hooks Magikarp first, its nest trees drop Caterpie first
    words = {
        { "Pallet PokeMart", "Cherrygrove PokeMart" },
        { "Oak's pupil", "Professor Elm's pupil" },
        { "my assistant, Jofrey. He is just outside the lab, by the pond to the east", "my assistant, Corwin. He is just outside the lab" },
        { "inside the Oak Lab", "inside the Elm Lab" },
        { "go east, you will find some Nest Trees", "look around the lab, you will find some Nest Trees (I marked them on your map)" },
        { "hook 5 Magikarp", "hook 5 Magikarp" },
        { "Jofrey", "Corwin" },
        { "Doroty", "Mabel" },
        { "Patton", "Clerk Hollis" },
    },
}

QUEST_HUBS.hoenn = {
    marks = {
        order = { { pos = { x = 521, y = 1703, z = 7 }, text = "Oldale PokeMart" } },
        assistant = { { pos = { x = 535, y = 1864, z = 7 }, text = "Assistant Tobin" } },
        nest = { { pos = { x = 527, y = 1872, z = 7 }, text = "Nest Tree" }, { pos = { x = 517, y = 1869, z = 7 }, text = "Nest Tree" }, { pos = { x = 546, y = 1875, z = 7 }, text = "Nest Tree" }, { pos = { x = 551, y = 1858, z = 7 }, text = "Nest Tree" }, { pos = { x = 515, y = 1872, z = 7 }, text = "Nest Tree" } },
        water = { { pos = { x = 487, y = 1860, z = 7 }, text = "Water to fish in" } },
    },
    -- hoenn: its Old Rod hooks Lotad first, its nest trees drop Wurmple first
    words = {
        { "Pallet PokeMart", "Oldale PokeMart" },
        { "Oak's pupil", "Professor Birch's pupil" },
        { "my assistant, Jofrey. He is just outside the lab, by the pond to the east", "my assistant, Tobin. He is just outside the lab" },
        { "inside the Oak Lab", "inside the Birch Lab" },
        { "go east, you will find some Nest Trees", "look around the lab, you will find some Nest Trees (I marked them on your map)" },
        { "hook 5 Magikarp", "hook 5 Lotad" },
        { "Jofrey", "Tobin" },
        { "Doroty", "Lucette" },
        { "Patton", "Clerk Dara" },
    },
}

QUEST_HUBS.sinnoh = {
    marks = {
        order = { { pos = { x = 844, y = 3306, z = 7 }, text = "Sandgem PokeMart" } },
        assistant = { { pos = { x = 789, y = 3282, z = 7 }, text = "Assistant Pell" } },
        nest = { { pos = { x = 786, y = 3288, z = 7 }, text = "Nest Tree" }, { pos = { x = 783, y = 3273, z = 7 }, text = "Nest Tree" }, { pos = { x = 783, y = 3272, z = 7 }, text = "Nest Tree" }, { pos = { x = 778, y = 3286, z = 7 }, text = "Nest Tree" }, { pos = { x = 794, y = 3266, z = 7 }, text = "Nest Tree" } },
        water = { { pos = { x = 836, y = 3349, z = 7 }, text = "Water to fish in" } },
    },
    -- sinnoh: its Old Rod hooks Mantyke first, its nest trees drop Starly first
    words = {
        { "Pallet PokeMart", "Sandgem PokeMart" },
        { "Oak's pupil", "Professor Rowan's pupil" },
        { "my assistant, Jofrey. He is just outside the lab, by the pond to the east", "my assistant, Pell. He is just outside the lab" },
        { "inside the Oak Lab", "inside the Rowan Lab" },
        { "go east, you will find some Nest Trees", "look around the lab, you will find some Nest Trees (I marked them on your map)" },
        { "hook 5 Magikarp", "hook 5 Mantyke" },
        { "Jofrey", "Pell" },
        { "Doroty", "Nadine" },
        { "Patton", "Clerk Ostin" },
    },
}

QUEST_HUBS.unova = {
    marks = {
        order = { { pos = { x = 1227, y = 670, z = 7 }, text = "Accumula PokeMart" } },
        assistant = { { pos = { x = 1248, y = 825, z = 7 }, text = "Assistant Fenn" } },
        nest = { { pos = { x = 1264, y = 830, z = 7 }, text = "Nest Tree" }, { pos = { x = 1263, y = 833, z = 7 }, text = "Nest Tree" }, { pos = { x = 1266, y = 829, z = 7 }, text = "Nest Tree" }, { pos = { x = 1268, y = 835, z = 7 }, text = "Nest Tree" }, { pos = { x = 1242, y = 844, z = 7 }, text = "Nest Tree" } },
        water = { { pos = { x = 1273, y = 855, z = 7 }, text = "Water to fish in" } },
    },
    -- unova: its Old Rod hooks Tympole first, its nest trees drop Sewaddle first
    words = {
        { "Pallet PokeMart", "Accumula PokeMart" },
        { "Oak's pupil", "Professor Juniper's pupil" },
        { "my assistant, Jofrey. He is just outside the lab, by the pond to the east", "my assistant, Fenn. He is just outside the lab" },
        { "inside the Oak Lab", "inside the Juniper Lab" },
        { "go east, you will find some Nest Trees", "look around the lab, you will find some Nest Trees (I marked them on your map)" },
        { "hook 5 Magikarp", "hook 5 Tympole" },
        { "Jofrey", "Fenn" },
        { "Doroty", "Coralie" },
        { "Patton", "Clerk Wilda" },
    },
}
