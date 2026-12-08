ITEMS = {
    FIRE_STONE = 18083,
    LEAF_STONE = 18086,
    MOON_STONE = 18084,
    SUN_STONE = 18085,
    THUNDERSTONE = 18087,
    WATER_STONE = 18088,
    UPGRADE = 18089,
    DRAGON_SCALE = 18090,
    KINGS_ROCK = 18091,
    METAL_COAT = 18092,
    SOOTHE_BELL = 18093,
    KICK_MACHINE = 18095,
    PUNCH_MACHINE = 18094,
    SPIN_MACHINE = 18096,
    DEEPSEATOOTH = 28893,
    DEEPSEASCALE = 28892,
    PRISM_SCALE = 28914,
    SHINY_STONE = 31083,
    DUSK_STONE = 31084,
    DAWN_STONE = 31085,
    ICE_STONE = 31086,
    OVAL_STONE = 31087,
    RAZOR_CLAW = 31088,
    RAZOR_FANG = 31089,
    ELECTIRIZER = 31090,
    MAGMARIZER = 31091,
    PROTECTOR = 31092,
    REAPER_CLOTH = 31093,
    DUBIOUS_DISC = 31094,
}

POKEMON = {}
dodirectory(PS_LIB_CONFIG_DIR .. "pokemon/")

local POKEMONS = {}
for name, pokemon in pairs(POKEMON) do
    local number = getPokemonNumberByName(pokemon.megaOf or name) -- a Mega form shares its Pokemon's number

    -- Automatic set
    if (pokemon.catchStorage == -1) then
        pokemon.catchStorage = 16000 + number
    end

    -- Automatic set
    if (pokemon.portrait == -1) then
        pokemon.portrait = 28149 + number
    end

    -- Automatic set
    if (pokemon.dexPortrait == -1) then
        pokemon.dexPortrait = 28013 + number
    end

    POKEMONS[name] = pokemon

    if (isString(name)) then
        local shiny = "Shiny " .. name
        POKEMONS[shiny] = table.deepcopy(pokemon)
        POKEMONS[shiny].energy = 200
        POKEMONS[shiny].portrait = 0
        POKEMONS[shiny].fastcallPortrait = 0

        for _, evolution in pairs(POKEMONS[shiny].evolutions) do
            evolution.name = "Shiny " .. evolution.name
        end
    end
end

--[[local out = {}
for name, pokemon in pairs(POKEMONS) do
    if (string.find(tostring(name), "Shiny")) then
        out[#out + 1] = "POKEMONS[\"" .. name .. "\"].portrait = " .. pokemon.portrait .. "\n"
        out[#out + 1] = "POKEMONS[\"" .. name .. "\"].fastcallPortrait = " .. pokemon.fastcallPortrait .. "\n"
    end
end
out[#out + 1] = "\n\n\n"

local file = io.open("afile", "w+")
if (file) then
    file:write(table.concat(out))
    file:close()
end]]

table.clear(POKEMON)
POKEMON = nil

table.clear(ITEMS)
ITEMS = nil

POKEMONS["Shiny Raticate"].portrait = 13940
POKEMONS["Shiny Raticate"].fastcallPortrait = 12266
POKEMONS["Shiny Hypno"].portrait = 14202
POKEMONS["Shiny Hypno"].fastcallPortrait = 12528
POKEMONS["Shiny Farfetchd"].portrait = 14188
POKEMONS["Shiny Farfetchd"].fastcallPortrait = 12514
POKEMONS["Shiny Horsea"].portrait = 14323
POKEMONS["Shiny Horsea"].fastcallPortrait = 12649
POKEMONS["Shiny Kangaskhan"].portrait = 14322
POKEMONS["Shiny Kangaskhan"].fastcallPortrait = 12648
POKEMONS["Shiny Pinsir"].portrait = 14334
POKEMONS["Shiny Pinsir"].fastcallPortrait = 12660
POKEMONS["Shiny Flareon"].portrait = 14343
POKEMONS["Shiny Flareon"].fastcallPortrait = 12669
POKEMONS["Shiny Nidorana"].portrait = 13949
POKEMONS["Shiny Nidorana"].fastcallPortrait = 12275
POKEMONS["Shiny Geodude"].portrait = 14179
POKEMONS["Shiny Geodude"].fastcallPortrait = 12505
POKEMONS["Shiny Diglett"].portrait = 13970
POKEMONS["Shiny Diglett"].fastcallPortrait = 12296
POKEMONS["Shiny Spearow"].portrait = 13941
POKEMONS["Shiny Spearow"].fastcallPortrait = 12267
POKEMONS["Shiny Umbreon"].portrait = 18789
POKEMONS["Shiny Umbreon"].fastcallPortrait = 17420
POKEMONS["Shiny Kakuna"].portrait = 13934
POKEMONS["Shiny Kakuna"].fastcallPortrait = 12260
POKEMONS["Shiny Lapras"].portrait = 14338
POKEMONS["Shiny Lapras"].fastcallPortrait = 12664
POKEMONS["Shiny Magnemite"].portrait = 14186
POKEMONS["Shiny Magnemite"].fastcallPortrait = 12512
POKEMONS["Shiny Marowak"].portrait = 14312
POKEMONS["Shiny Marowak"].fastcallPortrait = 12638
POKEMONS["Shiny Muk"].portrait = 14194
POKEMONS["Shiny Muk"].fastcallPortrait = 12520
POKEMONS["Shiny Shellder"].portrait = 14195
POKEMONS["Shiny Shellder"].fastcallPortrait = 12521
POKEMONS["Shiny Ivysaur"].portrait = 13922
POKEMONS["Shiny Ivysaur"].fastcallPortrait = 12248
POKEMONS["Shiny Gastly"].portrait = 14197
POKEMONS["Shiny Gastly"].fastcallPortrait = 12523
POKEMONS["Shiny Krabby"].portrait = 14203
POKEMONS["Shiny Krabby"].fastcallPortrait = 12529
POKEMONS["Shiny Onix"].portrait = 14200
POKEMONS["Shiny Onix"].fastcallPortrait = 12526
POKEMONS["Shiny Golem"].portrait = 14181
POKEMONS["Shiny Golem"].fastcallPortrait = 12507
POKEMONS["Shiny Steelix"].portrait = 18791
POKEMONS["Shiny Steelix"].fastcallPortrait = 17422
POKEMONS["Shiny Kadabra"].portrait = 14169
POKEMONS["Shiny Kadabra"].fastcallPortrait = 12495
POKEMONS["Shiny Nidoking"].portrait = 13954
POKEMONS["Shiny Nidoking"].fastcallPortrait = 12280
POKEMONS["Shiny Victreebel"].portrait = 14176
POKEMONS["Shiny Victreebel"].fastcallPortrait = 12502
POKEMONS["Shiny Vileplume"].portrait = 13965
POKEMONS["Shiny Vileplume"].fastcallPortrait = 12291
POKEMONS["Shiny Rhyhorn"].portrait = 14318
POKEMONS["Shiny Rhyhorn"].fastcallPortrait = 12644
POKEMONS["Shiny Rattata"].portrait = 13939
POKEMONS["Shiny Rattata"].fastcallPortrait = 12265
POKEMONS["Shiny Crobat"].portrait = 18785
POKEMONS["Shiny Crobat"].fastcallPortrait = 17416
POKEMONS["Shiny Machoke"].portrait = 14172
POKEMONS["Shiny Machoke"].fastcallPortrait = 12498
POKEMONS["Shiny Mewtwo"].portrait = 14357
POKEMONS["Shiny Mewtwo"].fastcallPortrait = 12683
POKEMONS["Shiny Omanyte"].portrait = 14345
POKEMONS["Shiny Omanyte"].fastcallPortrait = 12671
POKEMONS["Shiny Espeon"].portrait = 18788
POKEMONS["Shiny Espeon"].fastcallPortrait = 17419
POKEMONS["Shiny Vulpix"].portrait = 13957
POKEMONS["Shiny Vulpix"].fastcallPortrait = 12283
POKEMONS["Shiny Voltorb"].portrait = 14205
POKEMONS["Shiny Voltorb"].fastcallPortrait = 12531
POKEMONS["Shiny Weedle"].portrait = 13933
POKEMONS["Shiny Weedle"].fastcallPortrait = 12259
POKEMONS["Shiny Jolteon"].portrait = 14342
POKEMONS["Shiny Jolteon"].fastcallPortrait = 12668
POKEMONS["Shiny Venusaur"].portrait = 13923
POKEMONS["Shiny Venusaur"].fastcallPortrait = 12249
POKEMONS["Shiny Primeape"].portrait = 14162
POKEMONS["Shiny Primeape"].fastcallPortrait = 12488
POKEMONS["Shiny Pidgeotto"].portrait = 13937
POKEMONS["Shiny Pidgeotto"].fastcallPortrait = 12263
POKEMONS["Shiny Jynx"].portrait = 14331
POKEMONS["Shiny Jynx"].fastcallPortrait = 12657
POKEMONS["Shiny Ninetales"].portrait = 13958
POKEMONS["Shiny Ninetales"].fastcallPortrait = 12284
POKEMONS["Shiny Bulbasaur"].portrait = 13921
POKEMONS["Shiny Bulbasaur"].fastcallPortrait = 12247
POKEMONS["Shiny Tauros"].portrait = 14335
POKEMONS["Shiny Tauros"].fastcallPortrait = 12661
POKEMONS["Shiny Nidorano"].portrait = 13952
POKEMONS["Shiny Nidorano"].fastcallPortrait = 12278
POKEMONS["Shiny Magikarp"].portrait = 14336
POKEMONS["Shiny Magikarp"].fastcallPortrait = 12662
POKEMONS["Shiny Dragonair"].portrait = 14355
POKEMONS["Shiny Dragonair"].fastcallPortrait = 12681
POKEMONS["Shiny Alakazam"].portrait = 14170
POKEMONS["Shiny Alakazam"].fastcallPortrait = 12496
POKEMONS["Shiny Starmie"].portrait = 14328
POKEMONS["Shiny Starmie"].fastcallPortrait = 12654
POKEMONS["Shiny Meowth"].portrait = 14157
POKEMONS["Shiny Meowth"].fastcallPortrait = 12483
POKEMONS["Shiny Scizor"].portrait = 18792
POKEMONS["Shiny Scizor"].fastcallPortrait = 17423
POKEMONS["Shiny Exeggutor"].portrait = 14310
POKEMONS["Shiny Exeggutor"].fastcallPortrait = 12636
POKEMONS["Shiny Gyarados"].portrait = 14337
POKEMONS["Shiny Gyarados"].fastcallPortrait = 12663
POKEMONS["Shiny Growlithe"].portrait = 14163
POKEMONS["Shiny Growlithe"].fastcallPortrait = 12489
POKEMONS["Shiny Clefable"].portrait = 13956
POKEMONS["Shiny Clefable"].fastcallPortrait = 12282
POKEMONS["Shiny Gengar"].portrait = 14199
POKEMONS["Shiny Gengar"].fastcallPortrait = 12525
POKEMONS["Shiny Tangela"].portrait = 14321
POKEMONS["Shiny Tangela"].fastcallPortrait = 12647
POKEMONS["Shiny Oddish"].portrait = 13963
POKEMONS["Shiny Oddish"].fastcallPortrait = 12289
POKEMONS["Shiny Politoed"].portrait = 18787
POKEMONS["Shiny Politoed"].fastcallPortrait = 17418
POKEMONS["Shiny Moltres"].portrait = 14353
POKEMONS["Shiny Moltres"].fastcallPortrait = 12679
POKEMONS["Shiny Rapidash"].portrait = 14183
POKEMONS["Shiny Rapidash"].fastcallPortrait = 12509
POKEMONS["Shiny Pidgey"].portrait = 13936
POKEMONS["Shiny Pidgey"].fastcallPortrait = 12262
POKEMONS["Shiny Psyduck"].portrait = 14159
POKEMONS["Shiny Psyduck"].fastcallPortrait = 12485
POKEMONS["Shiny Raichu"].portrait = 13946
POKEMONS["Shiny Raichu"].fastcallPortrait = 12272
POKEMONS["Shiny Surfing Raichu"].portrait = 13946
POKEMONS["Shiny Surfing Raichu"].fastcallPortrait = 12272
POKEMONS["Shiny Ekans"].portrait = 13943
POKEMONS["Shiny Ekans"].fastcallPortrait = 12269
POKEMONS["Shiny Arcanine"].portrait = 14164
POKEMONS["Shiny Arcanine"].fastcallPortrait = 12490
POKEMONS["Shiny Bellossom"].portrait = 18786
POKEMONS["Shiny Bellossom"].fastcallPortrait = 17417
POKEMONS["Shiny Wartortle"].portrait = 13928
POKEMONS["Shiny Wartortle"].fastcallPortrait = 12254
POKEMONS["Shiny Bellsprout"].portrait = 14174
POKEMONS["Shiny Bellsprout"].fastcallPortrait = 12500
POKEMONS["Shiny Eevee"].portrait = 14340
POKEMONS["Shiny Eevee"].fastcallPortrait = 12666
POKEMONS["Shiny Golduck"].portrait = 14160
POKEMONS["Shiny Golduck"].fastcallPortrait = 12486
POKEMONS["Shiny Sandslash"].portrait = 13948
POKEMONS["Shiny Sandslash"].fastcallPortrait = 12274
POKEMONS["Shiny Persian"].portrait = 14158
POKEMONS["Shiny Persian"].fastcallPortrait = 12484
POKEMONS["Shiny Poliwhirl"].portrait = 14166
POKEMONS["Shiny Poliwhirl"].fastcallPortrait = 12492
POKEMONS["Shiny Doduo"].portrait = 14189
POKEMONS["Shiny Doduo"].fastcallPortrait = 12515
POKEMONS["Shiny Mew"].portrait = 14358
POKEMONS["Shiny Mew"].fastcallPortrait = 12684
POKEMONS["Shiny Mankey"].portrait = 14161
POKEMONS["Shiny Mankey"].fastcallPortrait = 12487
POKEMONS["Shiny Hitmonlee"].portrait = 14313
POKEMONS["Shiny Hitmonlee"].fastcallPortrait = 12639
POKEMONS["Shiny Arbok"].portrait = 13944
POKEMONS["Shiny Arbok"].fastcallPortrait = 12270
POKEMONS["Shiny Articuno"].portrait = 14351
POKEMONS["Shiny Articuno"].fastcallPortrait = 12677
POKEMONS["Shiny Parasect"].portrait = 13967
POKEMONS["Shiny Parasect"].fastcallPortrait = 12293
POKEMONS["Shiny Venomoth"].portrait = 13969
POKEMONS["Shiny Venomoth"].fastcallPortrait = 12295
POKEMONS["Shiny Koffing"].portrait = 14316
POKEMONS["Shiny Koffing"].fastcallPortrait = 12642
POKEMONS["Shiny Charmander"].portrait = 13924
POKEMONS["Shiny Charmander"].fastcallPortrait = 12250
POKEMONS["Shiny Pikachu"].portrait = 13945
POKEMONS["Shiny Pikachu"].fastcallPortrait = 12271
POKEMONS["Shiny Surfing Pikachu"].portrait = 13945
POKEMONS["Shiny Surfing Pikachu"].fastcallPortrait = 12271
POKEMONS["Shiny Nidoqueen"].portrait = 13951
POKEMONS["Shiny Nidoqueen"].fastcallPortrait = 12277
POKEMONS["Shiny Tentacool"].portrait = 14177
POKEMONS["Shiny Tentacool"].fastcallPortrait = 12503
POKEMONS["Shiny Cloyster"].portrait = 14196
POKEMONS["Shiny Cloyster"].fastcallPortrait = 12522
POKEMONS["Shiny Machop"].portrait = 14171
POKEMONS["Shiny Machop"].fastcallPortrait = 12497
POKEMONS["Shiny Charmeleon"].portrait = 13925
POKEMONS["Shiny Charmeleon"].fastcallPortrait = 12251
POKEMONS["Shiny Scyther"].portrait = 14330
POKEMONS["Shiny Scyther"].fastcallPortrait = 12656
POKEMONS["Shiny Abra"].portrait = 14168
POKEMONS["Shiny Abra"].fastcallPortrait = 12494
POKEMONS["Shiny Goldeen"].portrait = 14325
POKEMONS["Shiny Goldeen"].fastcallPortrait = 12651
POKEMONS["Shiny Seel"].portrait = 14191
POKEMONS["Shiny Seel"].fastcallPortrait = 12517
POKEMONS["Shiny Electabuzz"].portrait = 14332
POKEMONS["Shiny Electabuzz"].fastcallPortrait = 12658
POKEMONS["Shiny Ditto"].portrait = 14339
POKEMONS["Shiny Ditto"].fastcallPortrait = 12665
POKEMONS["Shiny Cubone"].portrait = 14311
POKEMONS["Shiny Cubone"].fastcallPortrait = 12637
POKEMONS["Shiny Dodrio"].portrait = 14190
POKEMONS["Shiny Dodrio"].fastcallPortrait = 12516
POKEMONS["Shiny Gloom"].portrait = 13964
POKEMONS["Shiny Gloom"].fastcallPortrait = 12290
POKEMONS["Shiny Golbat"].portrait = 13962
POKEMONS["Shiny Golbat"].fastcallPortrait = 12288
POKEMONS["Shiny Electrode"].portrait = 14308
POKEMONS["Shiny Electrode"].fastcallPortrait = 12634
POKEMONS["Shiny Poliwag"].portrait = 14165
POKEMONS["Shiny Poliwag"].fastcallPortrait = 12491
POKEMONS["Shiny Magmar"].portrait = 14333
POKEMONS["Shiny Magmar"].fastcallPortrait = 12659
POKEMONS["Shiny Paras"].portrait = 13966
POKEMONS["Shiny Paras"].fastcallPortrait = 12292
POKEMONS["Shiny Rhydon"].portrait = 14319
POKEMONS["Shiny Rhydon"].fastcallPortrait = 12645
POKEMONS["Shiny Grimer"].portrait = 14193
POKEMONS["Shiny Grimer"].fastcallPortrait = 12519
POKEMONS["Shiny Magneton"].portrait = 14187
POKEMONS["Shiny Magneton"].fastcallPortrait = 12513
POKEMONS["Shiny Omastar"].portrait = 14346
POKEMONS["Shiny Omastar"].fastcallPortrait = 12672
POKEMONS["Shiny Kingdra"].portrait = 18793
POKEMONS["Shiny Kingdra"].fastcallPortrait = 17424
POKEMONS["Shiny Aerodactyl"].portrait = 14349
POKEMONS["Shiny Aerodactyl"].fastcallPortrait = 12675
POKEMONS["Shiny Kabutops"].portrait = 14348
POKEMONS["Shiny Kabutops"].fastcallPortrait = 12674
POKEMONS["Shiny Tentacruel"].portrait = 14178
POKEMONS["Shiny Tentacruel"].fastcallPortrait = 12504
POKEMONS["Shiny Porygon"].portrait = 14344
POKEMONS["Shiny Porygon"].fastcallPortrait = 12670
POKEMONS["Shiny Machamp"].portrait = 14173
POKEMONS["Shiny Machamp"].fastcallPortrait = 12499
POKEMONS["Shiny Kabuto"].portrait = 14347
POKEMONS["Shiny Kabuto"].fastcallPortrait = 12673
POKEMONS["Shiny Poliwrath"].portrait = 14167
POKEMONS["Shiny Poliwrath"].fastcallPortrait = 12493
POKEMONS["Shiny Seadra"].portrait = 14324
POKEMONS["Shiny Seadra"].fastcallPortrait = 12650
POKEMONS["Shiny Snorlax"].portrait = 14350
POKEMONS["Shiny Snorlax"].fastcallPortrait = 12676
POKEMONS["Shiny Fearow"].portrait = 13942
POKEMONS["Shiny Fearow"].fastcallPortrait = 12268
POKEMONS["Shiny Dragonite"].portrait = 14356
POKEMONS["Shiny Dragonite"].fastcallPortrait = 12682
POKEMONS["Shiny Nidorina"].portrait = 13950
POKEMONS["Shiny Nidorina"].fastcallPortrait = 12276
POKEMONS["Shiny Nidorino"].portrait = 13953
POKEMONS["Shiny Nidorino"].fastcallPortrait = 12279
POKEMONS["Shiny Hitmonchan"].portrait = 14314
POKEMONS["Shiny Hitmonchan"].fastcallPortrait = 12640
POKEMONS["Shiny Venonat"].portrait = 13968
POKEMONS["Shiny Venonat"].fastcallPortrait = 12294
POKEMONS["Shiny Zubat"].portrait = 13961
POKEMONS["Shiny Zubat"].fastcallPortrait = 12287
POKEMONS["Shiny Exeggcute"].portrait = 14309
POKEMONS["Shiny Exeggcute"].fastcallPortrait = 12635
POKEMONS["Shiny Lickitung"].portrait = 14315
POKEMONS["Shiny Lickitung"].fastcallPortrait = 12641
POKEMONS["Shiny Ponyta"].portrait = 14182
POKEMONS["Shiny Ponyta"].fastcallPortrait = 12508
POKEMONS["Shiny Weezing"].portrait = 14317
POKEMONS["Shiny Weezing"].fastcallPortrait = 12643
POKEMONS["Shiny Vaporeon"].portrait = 14341
POKEMONS["Shiny Vaporeon"].fastcallPortrait = 12667
POKEMONS["Shiny Sandshrew"].portrait = 13947
POKEMONS["Shiny Sandshrew"].fastcallPortrait = 12273
POKEMONS["Shiny Dratini"].portrait = 14354
POKEMONS["Shiny Dratini"].fastcallPortrait = 12680
POKEMONS["Shiny Slowpoke"].portrait = 14184
POKEMONS["Shiny Slowpoke"].fastcallPortrait = 12510
POKEMONS["Shiny Dugtrio"].portrait = 14156
POKEMONS["Shiny Dugtrio"].fastcallPortrait = 12482
POKEMONS["Shiny Pidgeot"].portrait = 13938
POKEMONS["Shiny Pidgeot"].fastcallPortrait = 12264
POKEMONS["Shiny Beedrill"].portrait = 13935
POKEMONS["Shiny Beedrill"].fastcallPortrait = 12261
POKEMONS["Shiny Staryu"].portrait = 14327
POKEMONS["Shiny Staryu"].fastcallPortrait = 12653
POKEMONS["Shiny Mr. Mime"].portrait = 14329
POKEMONS["Shiny Mr. Mime"].fastcallPortrait = 12655
POKEMONS["Shiny Charizard"].portrait = 13926
POKEMONS["Shiny Charizard"].fastcallPortrait = 12252
POKEMONS["Shiny Weepinbell"].portrait = 14175
POKEMONS["Shiny Weepinbell"].fastcallPortrait = 12501
POKEMONS["Shiny Blastoise"].portrait = 13929
POKEMONS["Shiny Blastoise"].fastcallPortrait = 12255
POKEMONS["Shiny Leonardo Blastoise"].portrait = 13929
POKEMONS["Shiny Leonardo Blastoise"].fastcallPortrait = 12255
POKEMONS["Shiny Raphael Blastoise"].portrait = 13929
POKEMONS["Shiny Raphael Blastoise"].fastcallPortrait = 12255
POKEMONS["Shiny Michelangelo Blastoise"].portrait = 13929
POKEMONS["Shiny Michelangelo Blastoise"].fastcallPortrait = 12255
POKEMONS["Shiny Donatello Blastoise"].portrait = 13929
POKEMONS["Shiny Donatello Blastoise"].fastcallPortrait = 12255
POKEMONS["Shiny Wigglytuff"].portrait = 13960
POKEMONS["Shiny Wigglytuff"].fastcallPortrait = 12286
POKEMONS["Shiny Zapdos"].portrait = 14352
POKEMONS["Shiny Zapdos"].fastcallPortrait = 12678
POKEMONS["Shiny Clefairy"].portrait = 13955
POKEMONS["Shiny Clefairy"].fastcallPortrait = 12281
POKEMONS["Shiny Squirtle"].portrait = 13927
POKEMONS["Shiny Squirtle"].fastcallPortrait = 12253
POKEMONS["Shiny Slowking"].portrait = 18790
POKEMONS["Shiny Slowking"].fastcallPortrait = 17421
POKEMONS["Shiny Seaking"].portrait = 14326
POKEMONS["Shiny Seaking"].fastcallPortrait = 12652
POKEMONS["Shiny Jigglypuff"].portrait = 13959
POKEMONS["Shiny Jigglypuff"].fastcallPortrait = 12285
POKEMONS["Shiny Caterpie"].portrait = 13930
POKEMONS["Shiny Caterpie"].fastcallPortrait = 12256
POKEMONS["Shiny Slowbro"].portrait = 14185
POKEMONS["Shiny Slowbro"].fastcallPortrait = 12511
POKEMONS["Shiny Dewgong"].portrait = 14192
POKEMONS["Shiny Dewgong"].fastcallPortrait = 12518
POKEMONS["Shiny Metapod"].portrait = 13931
POKEMONS["Shiny Metapod"].fastcallPortrait = 12257
POKEMONS["Shiny Graveler"].portrait = 14180
POKEMONS["Shiny Graveler"].fastcallPortrait = 12506
POKEMONS["Shiny Chansey"].portrait = 14320
POKEMONS["Shiny Chansey"].fastcallPortrait = 12646
POKEMONS["Shiny Butterfree"].portrait = 13932
POKEMONS["Shiny Butterfree"].fastcallPortrait = 12258
POKEMONS["Shiny Haunter"].portrait = 14198
POKEMONS["Shiny Haunter"].fastcallPortrait = 12524
POKEMONS["Shiny Kingler"].portrait = 14204
POKEMONS["Shiny Kingler"].fastcallPortrait = 12530
POKEMONS["Shiny Drowzee"].portrait = 14201
POKEMONS["Shiny Drowzee"].fastcallPortrait = 12527

POKEMONS["Shiny Chikorita"].portrait = 18946
POKEMONS["Shiny Chikorita"].fastcallPortrait = 17604

POKEMONS["Shiny Bayleef"].portrait = 18947
POKEMONS["Shiny Bayleef"].fastcallPortrait = 17605

POKEMONS["Shiny Meganium"].portrait = 18948
POKEMONS["Shiny Meganium"].fastcallPortrait = 17606

POKEMONS["Shiny Cyndaquil"].portrait = 18949
POKEMONS["Shiny Cyndaquil"].fastcallPortrait = 17607

POKEMONS["Shiny Quilava"].portrait = 18950
POKEMONS["Shiny Quilava"].fastcallPortrait = 17608

POKEMONS["Shiny Typhlosion"].portrait = 18951
POKEMONS["Shiny Typhlosion"].fastcallPortrait = 17609

POKEMONS["Shiny Totodile"].portrait = 18952
POKEMONS["Shiny Totodile"].fastcallPortrait = 17610

POKEMONS["Shiny Croconaw"].portrait = 18953
POKEMONS["Shiny Croconaw"].fastcallPortrait = 17611

POKEMONS["Shiny Feraligatr"].portrait = 18954
POKEMONS["Shiny Feraligatr"].fastcallPortrait = 17612

POKEMONS["Shiny Mareep"].portrait = 18955
POKEMONS["Shiny Mareep"].fastcallPortrait = 17613

POKEMONS["Shiny Flaaffy"].portrait = 18956
POKEMONS["Shiny Flaaffy"].fastcallPortrait = 17614

POKEMONS["Shiny Ampharos"].portrait = 18957
POKEMONS["Shiny Ampharos"].fastcallPortrait = 17615

POKEMONS["Shiny Marill"].portrait = 18958
POKEMONS["Shiny Marill"].fastcallPortrait = 17616

POKEMONS["Shiny Azumarill"].portrait = 18959
POKEMONS["Shiny Azumarill"].fastcallPortrait = 17617

POKEMONS["Shiny Hoppip"].portrait = 18960
POKEMONS["Shiny Hoppip"].fastcallPortrait = 17618

POKEMONS["Shiny Skiploom"].portrait = 18961
POKEMONS["Shiny Skiploom"].fastcallPortrait = 17619

POKEMONS["Shiny Jumpluff"].portrait = 18962
POKEMONS["Shiny Jumpluff"].fastcallPortrait = 17620

POKEMONS["Shiny Sunkern"].portrait = 18963
POKEMONS["Shiny Sunkern"].fastcallPortrait = 17621

POKEMONS["Shiny Sunflora"].portrait = 18964
POKEMONS["Shiny Sunflora"].fastcallPortrait = 17622

POKEMONS["Shiny Houndour"].portrait = 18965
POKEMONS["Shiny Houndour"].fastcallPortrait = 17623

POKEMONS["Shiny Houndoom"].portrait = 18966
POKEMONS["Shiny Houndoom"].fastcallPortrait = 17624

POKEMONS["Shiny Sentret"].portrait = 27568
POKEMONS["Shiny Sentret"].fastcallPortrait = 26071

POKEMONS["Shiny Furret"].portrait = 27569
POKEMONS["Shiny Furret"].fastcallPortrait = 26072

POKEMONS["Shiny Hoothoot"].portrait = 27570
POKEMONS["Shiny Hoothoot"].fastcallPortrait = 26073

POKEMONS["Shiny Noctowl"].portrait = 27571
POKEMONS["Shiny Noctowl"].fastcallPortrait = 26074

POKEMONS["Shiny Ledyba"].portrait = 27572
POKEMONS["Shiny Ledyba"].fastcallPortrait = 26075

POKEMONS["Shiny Ledian"].portrait = 27573
POKEMONS["Shiny Ledian"].fastcallPortrait = 26076

POKEMONS["Shiny Spinarak"].portrait = 27574
POKEMONS["Shiny Spinarak"].fastcallPortrait = 26077

POKEMONS["Shiny Ariados"].portrait = 27575
POKEMONS["Shiny Ariados"].fastcallPortrait = 26078

POKEMONS["Shiny Chinchou"].portrait = 27576
POKEMONS["Shiny Chinchou"].fastcallPortrait = 26079

POKEMONS["Shiny Lanturn"].portrait = 27577
POKEMONS["Shiny Lanturn"].fastcallPortrait = 26080

POKEMONS["Shiny Pichu"].portrait = 27578
POKEMONS["Shiny Pichu"].fastcallPortrait = 26081

POKEMONS["Shiny Cleffa"].portrait = 27579
POKEMONS["Shiny Cleffa"].fastcallPortrait = 26082

POKEMONS["Shiny Igglybuff"].portrait = 27580
POKEMONS["Shiny Igglybuff"].fastcallPortrait = 26083

POKEMONS["Shiny Togepi"].portrait = 27581
POKEMONS["Shiny Togepi"].fastcallPortrait = 26084

POKEMONS["Shiny Togetic"].portrait = 27582
POKEMONS["Shiny Togetic"].fastcallPortrait = 26085

POKEMONS["Shiny Natu"].portrait = 27583
POKEMONS["Shiny Natu"].fastcallPortrait = 26086

POKEMONS["Shiny Xatu"].portrait = 27584
POKEMONS["Shiny Xatu"].fastcallPortrait = 26087

POKEMONS["Shiny Sudowoodo"].portrait = 27585
POKEMONS["Shiny Sudowoodo"].fastcallPortrait = 26088

POKEMONS["Shiny Aipom"].portrait = 27586
POKEMONS["Shiny Aipom"].fastcallPortrait = 26089

POKEMONS["Shiny Yanma"].portrait = 27587
POKEMONS["Shiny Yanma"].fastcallPortrait = 26090

POKEMONS["Shiny Wooper"].portrait = 27588
POKEMONS["Shiny Wooper"].fastcallPortrait = 26091

POKEMONS["Shiny Quagsire"].portrait = 27589
POKEMONS["Shiny Quagsire"].fastcallPortrait = 26092

POKEMONS["Shiny Murkrow"].portrait = 27590
POKEMONS["Shiny Murkrow"].fastcallPortrait = 26093

POKEMONS["Shiny Misdreavus"].portrait = 27591
POKEMONS["Shiny Misdreavus"].fastcallPortrait = 26094

POKEMONS["Shiny Wobbuffet"].portrait = 27592
POKEMONS["Shiny Wobbuffet"].fastcallPortrait = 26095

POKEMONS["Shiny Girafarig"].portrait = 27593
POKEMONS["Shiny Girafarig"].fastcallPortrait = 26096

POKEMONS["Shiny Pineco"].portrait = 27594
POKEMONS["Shiny Pineco"].fastcallPortrait = 26097

POKEMONS["Shiny Forretress"].portrait = 27595
POKEMONS["Shiny Forretress"].fastcallPortrait = 26098

POKEMONS["Shiny Dunsparce"].portrait = 27597
POKEMONS["Shiny Dunsparce"].fastcallPortrait = 26100

POKEMONS["Shiny Gligar"].portrait = 27598
POKEMONS["Shiny Gligar"].fastcallPortrait = 26101

POKEMONS["Shiny Snubbull"].portrait = 27599
POKEMONS["Shiny Snubbull"].fastcallPortrait = 26102

POKEMONS["Shiny Granbull"].portrait = 27600
POKEMONS["Shiny Granbull"].fastcallPortrait = 26103

POKEMONS["Shiny Qwilfish"].portrait = 27601
POKEMONS["Shiny Qwilfish"].fastcallPortrait = 26104

POKEMONS["Shiny Shuckle"].portrait = 27602
POKEMONS["Shiny Shuckle"].fastcallPortrait = 26105

POKEMONS["Shiny Heracross"].portrait = 27603
POKEMONS["Shiny Heracross"].fastcallPortrait = 26106

POKEMONS["Shiny Sneasel"].portrait = 27604
POKEMONS["Shiny Sneasel"].fastcallPortrait = 26107

POKEMONS["Shiny Teddiursa"].portrait = 27605
POKEMONS["Shiny Teddiursa"].fastcallPortrait = 26108

POKEMONS["Shiny Ursaring"].portrait = 27606
POKEMONS["Shiny Ursaring"].fastcallPortrait = 26109

POKEMONS["Shiny Slugma"].portrait = 27607
POKEMONS["Shiny Slugma"].fastcallPortrait = 26110

POKEMONS["Shiny Magcargo"].portrait = 27608
POKEMONS["Shiny Magcargo"].fastcallPortrait = 26111

POKEMONS["Shiny Swinub"].portrait = 27609
POKEMONS["Shiny Swinub"].fastcallPortrait = 26112

POKEMONS["Shiny Piloswine"].portrait = 27610
POKEMONS["Shiny Piloswine"].fastcallPortrait = 26113

POKEMONS["Shiny Corsola"].portrait = 27611
POKEMONS["Shiny Corsola"].fastcallPortrait = 26114

POKEMONS["Shiny Remoraid"].portrait = 27612
POKEMONS["Shiny Remoraid"].fastcallPortrait = 26115

POKEMONS["Shiny Octillery"].portrait = 27613
POKEMONS["Shiny Octillery"].fastcallPortrait = 26116

POKEMONS["Shiny Delibird"].portrait = 27614
POKEMONS["Shiny Delibird"].fastcallPortrait = 26117

POKEMONS["Shiny Mantine"].portrait = 27615
POKEMONS["Shiny Mantine"].fastcallPortrait = 26118

POKEMONS["Shiny Skarmory"].portrait = 27616
POKEMONS["Shiny Skarmory"].fastcallPortrait = 26119

POKEMONS["Shiny Phanpy"].portrait = 27763
POKEMONS["Shiny Phanpy"].fastcallPortrait = 26393

POKEMONS["Shiny Donphan"].portrait = 27617
POKEMONS["Shiny Donphan"].fastcallPortrait = 26120

POKEMONS["Shiny Porygon2"].portrait = 27618
POKEMONS["Shiny Porygon2"].fastcallPortrait = 26121

POKEMONS["Shiny Stantler"].portrait = 27619
POKEMONS["Shiny Stantler"].fastcallPortrait = 26122

POKEMONS["Shiny Smeargle"].portrait = 27620
POKEMONS["Shiny Smeargle"].fastcallPortrait = 26123

POKEMONS["Shiny Tyrogue"].portrait = 27621
POKEMONS["Shiny Tyrogue"].fastcallPortrait = 26124

POKEMONS["Shiny Hitmontop"].portrait = 27622
POKEMONS["Shiny Hitmontop"].fastcallPortrait = 26125

POKEMONS["Shiny Smoochum"].portrait = 27623
POKEMONS["Shiny Smoochum"].fastcallPortrait = 26126

POKEMONS["Shiny Elekid"].portrait = 27624
POKEMONS["Shiny Elekid"].fastcallPortrait = 26127

POKEMONS["Shiny Magby"].portrait = 27625
POKEMONS["Shiny Magby"].fastcallPortrait = 26128

POKEMONS["Shiny Miltank"].portrait = 27626
POKEMONS["Shiny Miltank"].fastcallPortrait = 26129

POKEMONS["Shiny Blissey"].portrait = 27627
POKEMONS["Shiny Blissey"].fastcallPortrait = 26130

POKEMONS["Shiny Larvitar"].portrait = 27628
POKEMONS["Shiny Larvitar"].fastcallPortrait = 26131

POKEMONS["Shiny Pupitar"].portrait = 27629
POKEMONS["Shiny Pupitar"].fastcallPortrait = 26132

POKEMONS["Shiny Tyranitar"].portrait = 27630
POKEMONS["Shiny Tyranitar"].fastcallPortrait = 26133

-- 3rd gen
POKEMONS["Shiny Shelgon"].portrait = 29419
POKEMONS["Shiny Shelgon"].fastcallPortrait = 28175

POKEMONS["Shiny Meditite"].portrait = 29355
POKEMONS["Shiny Meditite"].fastcallPortrait = 28111

POKEMONS["Shiny Shroomish"].portrait = 29332
POKEMONS["Shiny Shroomish"].fastcallPortrait = 28088

POKEMONS["Shiny Whismur"].portrait = 29340
POKEMONS["Shiny Whismur"].fastcallPortrait = 28096

POKEMONS["Shiny Azurill"].portrait = 29345
POKEMONS["Shiny Azurill"].fastcallPortrait = 28101

POKEMONS["Shiny Marshtomp"].portrait = 29305
POKEMONS["Shiny Marshtomp"].fastcallPortrait = 28061

POKEMONS["Shiny Sableye"].portrait = 29349
POKEMONS["Shiny Sableye"].fastcallPortrait = 28105

POKEMONS["Shiny Armaldo"].portrait = 29395
POKEMONS["Shiny Armaldo"].fastcallPortrait = 28151

POKEMONS["Shiny Solrock"].portrait = 29385
POKEMONS["Shiny Solrock"].fastcallPortrait = 28141

POKEMONS["Shiny Minun"].portrait = 29360
POKEMONS["Shiny Minun"].fastcallPortrait = 28116

POKEMONS["Shiny Torchic"].portrait = 29301
POKEMONS["Shiny Torchic"].fastcallPortrait = 28057

POKEMONS["Shiny Zangoose"].portrait = 29382
POKEMONS["Shiny Zangoose"].fastcallPortrait = 28138

POKEMONS["Shiny Skitty"].portrait = 29347
POKEMONS["Shiny Skitty"].fastcallPortrait = 28103

POKEMONS["Shiny Seedot"].portrait = 29320
POKEMONS["Shiny Seedot"].fastcallPortrait = 28076

POKEMONS["Shiny Swablu"].portrait = 29380
POKEMONS["Shiny Swablu"].fastcallPortrait = 28136

POKEMONS["Shiny Salamence"].portrait = 29420
POKEMONS["Shiny Salamence"].fastcallPortrait = 28176

POKEMONS["Shiny Ludicolo"].portrait = 29318
POKEMONS["Shiny Ludicolo"].fastcallPortrait = 28074

POKEMONS["Shiny Metagross"].portrait = 29423
POKEMONS["Shiny Metagross"].fastcallPortrait = 28179

POKEMONS["Shiny Spheal"].portrait = 29410
POKEMONS["Shiny Spheal"].fastcallPortrait = 28166

POKEMONS["Shiny Silcoon"].portrait = 29312
POKEMONS["Shiny Silcoon"].fastcallPortrait = 28068

POKEMONS["Shiny Tropius"].portrait = 29404
POKEMONS["Shiny Tropius"].fastcallPortrait = 28160

POKEMONS["Shiny Shedinja"].portrait = 29339
POKEMONS["Shiny Shedinja"].fastcallPortrait = 28095

POKEMONS["Shiny Ninjask"].portrait = 29338
POKEMONS["Shiny Ninjask"].fastcallPortrait = 28094

POKEMONS["Shiny Relicanth"].portrait = 29416
POKEMONS["Shiny Relicanth"].fastcallPortrait = 28172

POKEMONS["Shiny Barboach"].portrait = 29386
POKEMONS["Shiny Barboach"].fastcallPortrait = 28142

POKEMONS["Shiny Feebas"].portrait = 29396
POKEMONS["Shiny Feebas"].fastcallPortrait = 28152

POKEMONS["Shiny Metang"].portrait = 29422
POKEMONS["Shiny Metang"].fastcallPortrait = 28178

POKEMONS["Shiny Sealeo"].portrait = 29411
POKEMONS["Shiny Sealeo"].fastcallPortrait = 28167

POKEMONS["Shiny Nincada"].portrait = 29337
POKEMONS["Shiny Nincada"].fastcallPortrait = 28093

POKEMONS["Shiny Delcatty"].portrait = 29348
POKEMONS["Shiny Delcatty"].fastcallPortrait = 28104

--POKEMONS["Shiny Groudon"].portrait = 29430
--POKEMONS["Shiny Groudon"].fastcallPortrait = 28186

POKEMONS["Shiny Chimecho"].portrait = 29405
POKEMONS["Shiny Chimecho"].fastcallPortrait = 28161

POKEMONS["Shiny Vigoroth"].portrait = 29335
POKEMONS["Shiny Vigoroth"].fastcallPortrait = 28091

POKEMONS["Shiny Volbeat"].portrait = 29361
POKEMONS["Shiny Volbeat"].fastcallPortrait = 28117

POKEMONS["Shiny Altaria"].portrait = 29381
POKEMONS["Shiny Altaria"].fastcallPortrait = 28137

POKEMONS["Shiny Kecleon"].portrait = 29399
POKEMONS["Shiny Kecleon"].fastcallPortrait = 28155

POKEMONS["Shiny Wailord"].portrait = 29369
POKEMONS["Shiny Wailord"].fastcallPortrait = 28125

POKEMONS["Shiny Medicham"].portrait = 29356
POKEMONS["Shiny Medicham"].fastcallPortrait = 28112

POKEMONS["Shiny Sceptile"].portrait = 29300
POKEMONS["Shiny Sceptile"].fastcallPortrait = 28056

POKEMONS["Shiny Wingull"].portrait = 29325
POKEMONS["Shiny Wingull"].fastcallPortrait = 28081

POKEMONS["Shiny Latias"].portrait = 29427
POKEMONS["Shiny Latias"].fastcallPortrait = 28183

POKEMONS["Shiny Combusken"].portrait = 29302
POKEMONS["Shiny Combusken"].fastcallPortrait = 28058

POKEMONS["Shiny Zigzagoon"].portrait = 29309
POKEMONS["Shiny Zigzagoon"].fastcallPortrait = 28065

--POKEMONS["Shiny Deoxys"].portrait = 29433
--POKEMONS["Shiny Deoxys"].fastcallPortrait = 28189

POKEMONS["Shiny Dusclops"].portrait = 29403
POKEMONS["Shiny Dusclops"].fastcallPortrait = 28159

--POKEMONS["Shiny Regirock"].portrait = 29424
--POKEMONS["Shiny Regirock"].fastcallPortrait = 28180

POKEMONS["Shiny Vibrava"].portrait = 29376
POKEMONS["Shiny Vibrava"].fastcallPortrait = 28132

POKEMONS["Shiny Bagon"].portrait = 29418
POKEMONS["Shiny Bagon"].fastcallPortrait = 28174

POKEMONS["Shiny Mudkip"].portrait = 29304
POKEMONS["Shiny Mudkip"].fastcallPortrait = 28060

POKEMONS["Shiny Cradily"].portrait = 29393
POKEMONS["Shiny Cradily"].fastcallPortrait = 28149

POKEMONS["Shiny Luvdisc"].portrait = 29417
POKEMONS["Shiny Luvdisc"].fastcallPortrait = 28173

POKEMONS["Shiny Carvanha"].portrait = 29366
POKEMONS["Shiny Carvanha"].fastcallPortrait = 28122

POKEMONS["Shiny Seviper"].portrait = 29383
POKEMONS["Shiny Seviper"].fastcallPortrait = 28139

POKEMONS["Shiny Slaking"].portrait = 29336
POKEMONS["Shiny Slaking"].fastcallPortrait = 28092

POKEMONS["Shiny Torkoal"].portrait = 29372
POKEMONS["Shiny Torkoal"].fastcallPortrait = 28128

POKEMONS["Shiny Numel"].portrait = 29370
POKEMONS["Shiny Numel"].fastcallPortrait = 28126

POKEMONS["Shiny Slakoth"].portrait = 29334
POKEMONS["Shiny Slakoth"].fastcallPortrait = 28090

POKEMONS["Shiny Ralts"].portrait = 29327
POKEMONS["Shiny Ralts"].fastcallPortrait = 28083

POKEMONS["Shiny Grovyle"].portrait = 29299
POKEMONS["Shiny Grovyle"].fastcallPortrait = 28055

POKEMONS["Shiny Taillow"].portrait = 29323
POKEMONS["Shiny Taillow"].fastcallPortrait = 28079

POKEMONS["Shiny Nuzleaf"].portrait = 29321
POKEMONS["Shiny Nuzleaf"].fastcallPortrait = 28077

POKEMONS["Shiny Nosepass"].portrait = 29346
POKEMONS["Shiny Nosepass"].fastcallPortrait = 28102

POKEMONS["Shiny Aron"].portrait = 29351
POKEMONS["Shiny Aron"].fastcallPortrait = 28107

POKEMONS["Shiny Wailmer"].portrait = 29368
POKEMONS["Shiny Wailmer"].fastcallPortrait = 28124

POKEMONS["Shiny Gorebyss"].portrait = 29415
POKEMONS["Shiny Gorebyss"].fastcallPortrait = 28171

POKEMONS["Shiny Shuppet"].portrait = 29400
POKEMONS["Shiny Shuppet"].fastcallPortrait = 28156

POKEMONS["Shiny Walrein"].portrait = 29412
POKEMONS["Shiny Walrein"].fastcallPortrait = 28168

POKEMONS["Shiny Manectric"].portrait = 29358
POKEMONS["Shiny Manectric"].fastcallPortrait = 28114

POKEMONS["Shiny Corphish"].portrait = 29388
POKEMONS["Shiny Corphish"].fastcallPortrait = 28144

POKEMONS["Shiny Cacturne"].portrait = 29379
POKEMONS["Shiny Cacturne"].fastcallPortrait = 28135

POKEMONS["Shiny Shiftry"].portrait = 29322
POKEMONS["Shiny Shiftry"].fastcallPortrait = 28078

POKEMONS["Shiny Swalot"].portrait = 29365
POKEMONS["Shiny Swalot"].fastcallPortrait = 28121

POKEMONS["Shiny Aggron"].portrait = 29354
POKEMONS["Shiny Aggron"].fastcallPortrait = 28110

POKEMONS["Shiny Kirlia"].portrait = 29328
POKEMONS["Shiny Kirlia"].fastcallPortrait = 28084

POKEMONS["Shiny Linoone"].portrait = 29310
POKEMONS["Shiny Linoone"].fastcallPortrait = 28066

POKEMONS["Shiny Lunatone"].portrait = 29384
POKEMONS["Shiny Lunatone"].fastcallPortrait = 28140

POKEMONS["Shiny Castform"].portrait = 29398
POKEMONS["Shiny Castform"].fastcallPortrait = 28154

POKEMONS["Shiny Camerupt"].portrait = 29371
POKEMONS["Shiny Camerupt"].fastcallPortrait = 28127

POKEMONS["Shiny Banette"].portrait = 29401
POKEMONS["Shiny Banette"].fastcallPortrait = 28157

--POKEMONS["Shiny Registeel"].portrait = 29426
--POKEMONS["Shiny Registeel"].fastcallPortrait = 28182

POKEMONS["Shiny Baltoy"].portrait = 29390
POKEMONS["Shiny Baltoy"].fastcallPortrait = 28146

POKEMONS["Shiny Lileep"].portrait = 29392
POKEMONS["Shiny Lileep"].fastcallPortrait = 28148

POKEMONS["Shiny Cascoon"].portrait = 29314
POKEMONS["Shiny Cascoon"].fastcallPortrait = 28070

POKEMONS["Shiny Illumise"].portrait = 29362
POKEMONS["Shiny Illumise"].fastcallPortrait = 28118

POKEMONS["Shiny Spoink"].portrait = 29373
POKEMONS["Shiny Spoink"].fastcallPortrait = 28129

POKEMONS["Shiny Exploud"].portrait = 29342
POKEMONS["Shiny Exploud"].fastcallPortrait = 28098

POKEMONS["Shiny Plusle"].portrait = 29359
POKEMONS["Shiny Plusle"].fastcallPortrait = 28115

--POKEMONS["Shiny Jirachi"].portrait = 29432
--POKEMONS["Shiny Jirachi"].fastcallPortrait = 28188

POKEMONS["Shiny Sharpedo"].portrait = 29367
POKEMONS["Shiny Sharpedo"].fastcallPortrait = 28123

POKEMONS["Shiny Breloom"].portrait = 29333
POKEMONS["Shiny Breloom"].fastcallPortrait = 28089

POKEMONS["Shiny Poochyena"].portrait = 29307
POKEMONS["Shiny Poochyena"].fastcallPortrait = 28063

--POKEMONS["Shiny Kyogre"].portrait = 29429
--POKEMONS["Shiny Kyogre"].fastcallPortrait = 28185

POKEMONS["Shiny Pelipper"].portrait = 29326
POKEMONS["Shiny Pelipper"].fastcallPortrait = 28082

POKEMONS["Shiny Hariyama"].portrait = 29344
POKEMONS["Shiny Hariyama"].fastcallPortrait = 28100

POKEMONS["Shiny Wynaut"].portrait = 29407
POKEMONS["Shiny Wynaut"].fastcallPortrait = 28163

POKEMONS["Shiny Absol"].portrait = 29406
POKEMONS["Shiny Absol"].fastcallPortrait = 28162

POKEMONS["Shiny Duskull"].portrait = 29402
POKEMONS["Shiny Duskull"].fastcallPortrait = 28158

POKEMONS["Shiny Spinda"].portrait = 29374
POKEMONS["Shiny Spinda"].fastcallPortrait = 28130

POKEMONS["Shiny Electrike"].portrait = 29357
POKEMONS["Shiny Electrike"].fastcallPortrait = 28113

POKEMONS["Shiny Treecko"].portrait = 29298
POKEMONS["Shiny Treecko"].fastcallPortrait = 28054

POKEMONS["Shiny Gardevoir"].portrait = 29329
POKEMONS["Shiny Gardevoir"].fastcallPortrait = 28085

POKEMONS["Shiny Swampert"].portrait = 29306
POKEMONS["Shiny Swampert"].fastcallPortrait = 28062

POKEMONS["Shiny Clamperl"].portrait = 29413
POKEMONS["Shiny Clamperl"].fastcallPortrait = 28169

POKEMONS["Shiny Glalie"].portrait = 29409
POKEMONS["Shiny Glalie"].fastcallPortrait = 28165

--POKEMONS["Shiny Rayquaza"].portrait = 29431
--POKEMONS["Shiny Rayquaza"].fastcallPortrait = 28187

POKEMONS["Shiny Loudred"].portrait = 29341
POKEMONS["Shiny Loudred"].fastcallPortrait = 28097

POKEMONS["Shiny Lairon"].portrait = 29352
POKEMONS["Shiny Lairon"].fastcallPortrait = 28108

POKEMONS["Shiny Beautifly"].portrait = 29313
POKEMONS["Shiny Beautifly"].fastcallPortrait = 28069

--POKEMONS["Shiny Latios"].portrait = 29428
--POKEMONS["Shiny Latios"].fastcallPortrait = 28184

POKEMONS["Shiny Mawile"].portrait = 29350
POKEMONS["Shiny Mawile"].fastcallPortrait = 28106

POKEMONS["Shiny Mightyena"].portrait = 29308
POKEMONS["Shiny Mightyena"].fastcallPortrait = 28064

POKEMONS["Shiny Grumpig"].portrait = 29353
POKEMONS["Shiny Grumpig"].fastcallPortrait = 28109

POKEMONS["Shiny Flygon"].portrait = 29377
POKEMONS["Shiny Flygon"].fastcallPortrait = 28133

POKEMONS["Shiny Blaziken"].portrait = 29303
POKEMONS["Shiny Blaziken"].fastcallPortrait = 28059

POKEMONS["Shiny Snorunt"].portrait = 29408
POKEMONS["Shiny Snorunt"].fastcallPortrait = 28164

POKEMONS["Shiny Wurmple"].portrait = 29311
POKEMONS["Shiny Wurmple"].fastcallPortrait = 28067

POKEMONS["Shiny Gulpin"].portrait = 29364
POKEMONS["Shiny Gulpin"].fastcallPortrait = 28120

POKEMONS["Shiny Roselia"].portrait = 29363
POKEMONS["Shiny Roselia"].fastcallPortrait = 28119

POKEMONS["Shiny Swellow"].portrait = 29324
POKEMONS["Shiny Swellow"].fastcallPortrait = 28080

--POKEMONS["Shiny Regice"].portrait = 29425
--POKEMONS["Shiny Regice"].fastcallPortrait = 28181

POKEMONS["Shiny Lotad"].portrait = 29316
POKEMONS["Shiny Lotad"].fastcallPortrait = 28072

POKEMONS["Shiny Dustox"].portrait = 29315
POKEMONS["Shiny Dustox"].fastcallPortrait = 28071

POKEMONS["Shiny Trapinch"].portrait = 29375
POKEMONS["Shiny Trapinch"].fastcallPortrait = 28131

POKEMONS["Shiny Lombre"].portrait = 29317
POKEMONS["Shiny Lombre"].fastcallPortrait = 28073

POKEMONS["Shiny Masquerain"].portrait = 29331
POKEMONS["Shiny Masquerain"].fastcallPortrait = 28087

POKEMONS["Shiny Makuhita"].portrait = 29343
POKEMONS["Shiny Makuhita"].fastcallPortrait = 28099

POKEMONS["Shiny Beldum"].portrait = 29421
POKEMONS["Shiny Beldum"].fastcallPortrait = 28177

POKEMONS["Shiny Claydol"].portrait = 29391
POKEMONS["Shiny Claydol"].fastcallPortrait = 28147

POKEMONS["Shiny Whiscash"].portrait = 29387
POKEMONS["Shiny Whiscash"].fastcallPortrait = 28143

POKEMONS["Shiny Cacnea"].portrait = 29378
POKEMONS["Shiny Cacnea"].fastcallPortrait = 28134

POKEMONS["Shiny Surskit"].portrait = 29330
POKEMONS["Shiny Surskit"].fastcallPortrait = 28086

POKEMONS["Shiny Anorith"].portrait = 29394
POKEMONS["Shiny Anorith"].fastcallPortrait = 28150

POKEMONS["Shiny Huntail"].portrait = 29414
POKEMONS["Shiny Huntail"].fastcallPortrait = 28170

POKEMONS["Shiny Crawdaunt"].portrait = 29389
POKEMONS["Shiny Crawdaunt"].fastcallPortrait = 28145

POKEMONS["Shiny Milotic"].portrait = 29397
POKEMONS["Shiny Milotic"].fastcallPortrait = 28153

POKEMONS["Shiny Mega Venusaur"].portrait = 30273
POKEMONS["Shiny Mega Venusaur"].fastcallPortrait = 28916
POKEMONS["Shiny Mega Charizard X"].portrait = 30275
POKEMONS["Shiny Mega Charizard X"].fastcallPortrait = 28918
POKEMONS["Shiny Mega Charizard Y"].portrait = 30277
POKEMONS["Shiny Mega Charizard Y"].fastcallPortrait = 28920
POKEMONS["Shiny Mega Blastoise"].portrait = 30279
POKEMONS["Shiny Mega Blastoise"].fastcallPortrait = 28922
POKEMONS["Shiny Mega Beedrill"].portrait = 30281
POKEMONS["Shiny Mega Beedrill"].fastcallPortrait = 28924
POKEMONS["Shiny Mega Pidgeot"].portrait = 30283
POKEMONS["Shiny Mega Pidgeot"].fastcallPortrait = 28926
POKEMONS["Shiny Mega Alakazam"].portrait = 30285
POKEMONS["Shiny Mega Alakazam"].fastcallPortrait = 28928
POKEMONS["Shiny Mega Slowbro"].portrait = 30287
POKEMONS["Shiny Mega Slowbro"].fastcallPortrait = 28930
POKEMONS["Shiny Mega Gengar"].portrait = 30289
POKEMONS["Shiny Mega Gengar"].fastcallPortrait = 28932
POKEMONS["Shiny Mega Kangaskhan"].portrait = 30291
POKEMONS["Shiny Mega Kangaskhan"].fastcallPortrait = 28934
POKEMONS["Shiny Mega Gyarados"].portrait = 30293
POKEMONS["Shiny Mega Gyarados"].fastcallPortrait = 28936
POKEMONS["Shiny Mega Aerodactyl"].portrait = 30295
POKEMONS["Shiny Mega Aerodactyl"].fastcallPortrait = 28938
POKEMONS["Shiny Mega Ampharos"].portrait = 30297
POKEMONS["Shiny Mega Ampharos"].fastcallPortrait = 28940
POKEMONS["Shiny Mega Steelix"].portrait = 30299
POKEMONS["Shiny Mega Steelix"].fastcallPortrait = 28942
POKEMONS["Shiny Mega Scizor"].portrait = 30301
POKEMONS["Shiny Mega Scizor"].fastcallPortrait = 28944
POKEMONS["Shiny Mega Tyranitar"].portrait = 30303
POKEMONS["Shiny Mega Tyranitar"].fastcallPortrait = 28946
POKEMONS["Shiny Mega Sceptile"].portrait = 30305
POKEMONS["Shiny Mega Sceptile"].fastcallPortrait = 28948
POKEMONS["Shiny Mega Blaziken"].portrait = 30307
POKEMONS["Shiny Mega Blaziken"].fastcallPortrait = 28950
POKEMONS["Shiny Mega Swampert"].portrait = 30309
POKEMONS["Shiny Mega Swampert"].fastcallPortrait = 28952
POKEMONS["Shiny Mega Sableye"].portrait = 30311
POKEMONS["Shiny Mega Sableye"].fastcallPortrait = 28954
POKEMONS["Shiny Mega Mawile"].portrait = 30313
POKEMONS["Shiny Mega Mawile"].fastcallPortrait = 28956
POKEMONS["Shiny Mega Sharpedo"].portrait = 30315
POKEMONS["Shiny Mega Sharpedo"].fastcallPortrait = 28958
POKEMONS["Shiny Mega Camerupt"].portrait = 30317
POKEMONS["Shiny Mega Camerupt"].fastcallPortrait = 28960
POKEMONS["Shiny Mega Altaria"].portrait = 30319
POKEMONS["Shiny Mega Altaria"].fastcallPortrait = 28962
POKEMONS["Shiny Mega Absol"].portrait = 30321
POKEMONS["Shiny Mega Absol"].fastcallPortrait = 28964
POKEMONS["Shiny Mega Glalie"].portrait = 30323
POKEMONS["Shiny Mega Glalie"].fastcallPortrait = 28966
POKEMONS["Shiny Mega Mewtwo Y"].portrait = 30329
POKEMONS["Shiny Mega Mewtwo Y"].fastcallPortrait = 28972
POKEMONS["Shiny Mega Gardevoir"].portrait = 30331
POKEMONS["Shiny Mega Gardevoir"].fastcallPortrait = 28974
POKEMONS["Shiny Mega Banette"].portrait = 30333
POKEMONS["Shiny Mega Banette"].fastcallPortrait = 28976
POKEMONS["Shiny Mega Salamence"].portrait = 30335
POKEMONS["Shiny Mega Salamence"].fastcallPortrait = 28978
POKEMONS["Shiny Mega Metagross"].portrait = 30337
POKEMONS["Shiny Mega Metagross"].fastcallPortrait = 28980
POKEMONS["Shiny Mega Abomasnow"].portrait = 34849
POKEMONS["Shiny Mega Abomasnow"].fastcallPortrait = 34131
POKEMONS["Shiny Mega Audino"].portrait = 34850
POKEMONS["Shiny Mega Audino"].fastcallPortrait = 34132
POKEMONS["Shiny Mega Dragonite"].portrait = 34851
POKEMONS["Shiny Mega Dragonite"].fastcallPortrait = 34133
POKEMONS["Shiny Mega Lucario"].portrait = 34852
POKEMONS["Shiny Mega Lucario"].fastcallPortrait = 34134
POKEMONS["Shiny Mega Medicham"].portrait = 34853
POKEMONS["Shiny Mega Medicham"].fastcallPortrait = 34135
POKEMONS["Shiny Mega Dragalge"].portrait = 34854
POKEMONS["Shiny Mega Dragalge"].fastcallPortrait = 34136
POKEMONS["Shiny Mega Drampa"].portrait = 34855
POKEMONS["Shiny Mega Drampa"].fastcallPortrait = 34137
POKEMONS["Shiny Mega Eelektross"].portrait = 34856
POKEMONS["Shiny Mega Eelektross"].fastcallPortrait = 34138
POKEMONS["Shiny Mega Excadrill"].portrait = 34857
POKEMONS["Shiny Mega Excadrill"].fastcallPortrait = 34139
POKEMONS["Shiny Mega Floette"].portrait = 34858
POKEMONS["Shiny Mega Floette"].fastcallPortrait = 34140
POKEMONS["Shiny Mega Gallade"].portrait = 34859
POKEMONS["Shiny Mega Gallade"].fastcallPortrait = 34141
POKEMONS["Shiny Mega Hawlucha"].portrait = 34860
POKEMONS["Shiny Mega Hawlucha"].fastcallPortrait = 34142
POKEMONS["Shiny Mega Houndoom"].portrait = 34861
POKEMONS["Shiny Mega Houndoom"].fastcallPortrait = 34143
POKEMONS["Shiny Mega Lopunny"].portrait = 34862
POKEMONS["Shiny Mega Lopunny"].fastcallPortrait = 34144
POKEMONS["Shiny Mega Manectric"].portrait = 34863
POKEMONS["Shiny Mega Manectric"].fastcallPortrait = 34145
POKEMONS["Shiny Mega Scrafty"].portrait = 34864
POKEMONS["Shiny Mega Scrafty"].fastcallPortrait = 34146
POKEMONS["Shiny Mega Skarmory"].portrait = 34865
POKEMONS["Shiny Mega Skarmory"].fastcallPortrait = 34147
POKEMONS["Shiny Mega Tatsugiri"].portrait = 34866
POKEMONS["Shiny Mega Tatsugiri"].fastcallPortrait = 34148

POKEMONS["Shiny Turtwig"].portrait = 30445
POKEMONS["Shiny Turtwig"].fastcallPortrait = 29113

POKEMONS["Shiny Grotle"].portrait = 30446
POKEMONS["Shiny Grotle"].fastcallPortrait = 29114

POKEMONS["Shiny Torterra"].portrait = 30447
POKEMONS["Shiny Torterra"].fastcallPortrait = 29115

POKEMONS["Shiny Chimchar"].portrait = 30448
POKEMONS["Shiny Chimchar"].fastcallPortrait = 29116

POKEMONS["Shiny Monferno"].portrait = 30449
POKEMONS["Shiny Monferno"].fastcallPortrait = 29117

POKEMONS["Shiny Infernape"].portrait = 30450
POKEMONS["Shiny Infernape"].fastcallPortrait = 29118

POKEMONS["Shiny Piplup"].portrait = 30451
POKEMONS["Shiny Piplup"].fastcallPortrait = 29119

POKEMONS["Shiny Prinplup"].portrait = 30452
POKEMONS["Shiny Prinplup"].fastcallPortrait = 29120

POKEMONS["Shiny Empoleon"].portrait = 30453
POKEMONS["Shiny Empoleon"].fastcallPortrait = 29121

POKEMONS["Shiny Starly"].portrait = 30454
POKEMONS["Shiny Starly"].fastcallPortrait = 29122

POKEMONS["Shiny Staravia"].portrait = 30455
POKEMONS["Shiny Staravia"].fastcallPortrait = 29123

POKEMONS["Shiny Staraptor"].portrait = 30456
POKEMONS["Shiny Staraptor"].fastcallPortrait = 29124

POKEMONS["Shiny Bidoof"].portrait = 30457
POKEMONS["Shiny Bidoof"].fastcallPortrait = 29125

POKEMONS["Shiny Bibarel"].portrait = 30458
POKEMONS["Shiny Bibarel"].fastcallPortrait = 29126

POKEMONS["Shiny Kricketot"].portrait = 30459
POKEMONS["Shiny Kricketot"].fastcallPortrait = 29127

POKEMONS["Shiny Kricketune"].portrait = 30460
POKEMONS["Shiny Kricketune"].fastcallPortrait = 29128

POKEMONS["Shiny Shinx"].portrait = 30461
POKEMONS["Shiny Shinx"].fastcallPortrait = 29129

POKEMONS["Shiny Luxio"].portrait = 30462
POKEMONS["Shiny Luxio"].fastcallPortrait = 29130

POKEMONS["Shiny Luxray"].portrait = 30463
POKEMONS["Shiny Luxray"].fastcallPortrait = 29131

POKEMONS["Shiny Budew"].portrait = 30464
POKEMONS["Shiny Budew"].fastcallPortrait = 29132

POKEMONS["Shiny Roserade"].portrait = 30465
POKEMONS["Shiny Roserade"].fastcallPortrait = 29133

POKEMONS["Shiny Cranidos"].portrait = 30466
POKEMONS["Shiny Cranidos"].fastcallPortrait = 29134

POKEMONS["Shiny Rampardos"].portrait = 30467
POKEMONS["Shiny Rampardos"].fastcallPortrait = 29135

POKEMONS["Shiny Shieldon"].portrait = 30468
POKEMONS["Shiny Shieldon"].fastcallPortrait = 29136

POKEMONS["Shiny Bastiodon"].portrait = 30469
POKEMONS["Shiny Bastiodon"].fastcallPortrait = 29137

POKEMONS["Shiny Burmy"].portrait = 30470
POKEMONS["Shiny Burmy"].fastcallPortrait = 29138

POKEMONS["Shiny Wormadam"].portrait = 30471
POKEMONS["Shiny Wormadam"].fastcallPortrait = 29139

POKEMONS["Shiny Mothim"].portrait = 30472
POKEMONS["Shiny Mothim"].fastcallPortrait = 29140

POKEMONS["Shiny Combee"].portrait = 30473
POKEMONS["Shiny Combee"].fastcallPortrait = 29141

POKEMONS["Shiny Vespiquen"].portrait = 30474
POKEMONS["Shiny Vespiquen"].fastcallPortrait = 29142

POKEMONS["Shiny Pachirisu"].portrait = 30475
POKEMONS["Shiny Pachirisu"].fastcallPortrait = 29143

POKEMONS["Shiny Buizel"].portrait = 30476
POKEMONS["Shiny Buizel"].fastcallPortrait = 29144

POKEMONS["Shiny Floatzel"].portrait = 30477
POKEMONS["Shiny Floatzel"].fastcallPortrait = 29145

POKEMONS["Shiny Cherubi"].portrait = 30478
POKEMONS["Shiny Cherubi"].fastcallPortrait = 29146

POKEMONS["Shiny Cherrim"].portrait = 30479
POKEMONS["Shiny Cherrim"].fastcallPortrait = 29147

POKEMONS["Shiny Shellos"].portrait = 30480
POKEMONS["Shiny Shellos"].fastcallPortrait = 29148

POKEMONS["Shiny Gastrodon"].portrait = 30481
POKEMONS["Shiny Gastrodon"].fastcallPortrait = 29149

POKEMONS["Shiny Ambipom"].portrait = 30482
POKEMONS["Shiny Ambipom"].fastcallPortrait = 29150

POKEMONS["Shiny Drifloon"].portrait = 30483
POKEMONS["Shiny Drifloon"].fastcallPortrait = 29151

POKEMONS["Shiny Drifblim"].portrait = 30484
POKEMONS["Shiny Drifblim"].fastcallPortrait = 29152

POKEMONS["Shiny Buneary"].portrait = 30485
POKEMONS["Shiny Buneary"].fastcallPortrait = 29153

POKEMONS["Shiny Lopunny"].portrait = 30486
POKEMONS["Shiny Lopunny"].fastcallPortrait = 29154

POKEMONS["Shiny Mismagius"].portrait = 30487
POKEMONS["Shiny Mismagius"].fastcallPortrait = 29155

POKEMONS["Shiny Honchkrow"].portrait = 30488
POKEMONS["Shiny Honchkrow"].fastcallPortrait = 29156

POKEMONS["Shiny Glameow"].portrait = 30489
POKEMONS["Shiny Glameow"].fastcallPortrait = 29157

POKEMONS["Shiny Purugly"].portrait = 30490
POKEMONS["Shiny Purugly"].fastcallPortrait = 29158

POKEMONS["Shiny Chingling"].portrait = 30491
POKEMONS["Shiny Chingling"].fastcallPortrait = 29159

POKEMONS["Shiny Stunky"].portrait = 30492
POKEMONS["Shiny Stunky"].fastcallPortrait = 29160

POKEMONS["Shiny Skuntank"].portrait = 30493
POKEMONS["Shiny Skuntank"].fastcallPortrait = 29161

POKEMONS["Shiny Bronzor"].portrait = 30494
POKEMONS["Shiny Bronzor"].fastcallPortrait = 29162

POKEMONS["Shiny Bronzong"].portrait = 30495
POKEMONS["Shiny Bronzong"].fastcallPortrait = 29163

POKEMONS["Shiny Bonsly"].portrait = 30496
POKEMONS["Shiny Bonsly"].fastcallPortrait = 29164

POKEMONS["Shiny Mime Jr."].portrait = 30497
POKEMONS["Shiny Mime Jr."].fastcallPortrait = 29165

POKEMONS["Shiny Happiny"].portrait = 30498
POKEMONS["Shiny Happiny"].fastcallPortrait = 29166

POKEMONS["Shiny Chatot"].portrait = 30499
POKEMONS["Shiny Chatot"].fastcallPortrait = 29167

POKEMONS["Shiny Spiritomb"].portrait = 30500
POKEMONS["Shiny Spiritomb"].fastcallPortrait = 29168

POKEMONS["Shiny Gible"].portrait = 30501
POKEMONS["Shiny Gible"].fastcallPortrait = 29169

POKEMONS["Shiny Gabite"].portrait = 30502
POKEMONS["Shiny Gabite"].fastcallPortrait = 29170

POKEMONS["Shiny Garchomp"].portrait = 30503
POKEMONS["Shiny Garchomp"].fastcallPortrait = 29171

POKEMONS["Shiny Munchlax"].portrait = 30504
POKEMONS["Shiny Munchlax"].fastcallPortrait = 29172

POKEMONS["Shiny Riolu"].portrait = 30505
POKEMONS["Shiny Riolu"].fastcallPortrait = 29173

POKEMONS["Shiny Lucario"].portrait = 30506
POKEMONS["Shiny Lucario"].fastcallPortrait = 29174

POKEMONS["Shiny Hippopotas"].portrait = 30507
POKEMONS["Shiny Hippopotas"].fastcallPortrait = 29175

POKEMONS["Shiny Hippowdon"].portrait = 30508
POKEMONS["Shiny Hippowdon"].fastcallPortrait = 29176

POKEMONS["Shiny Skorupi"].portrait = 30509
POKEMONS["Shiny Skorupi"].fastcallPortrait = 29177

POKEMONS["Shiny Drapion"].portrait = 30510
POKEMONS["Shiny Drapion"].fastcallPortrait = 29178

POKEMONS["Shiny Croagunk"].portrait = 30511
POKEMONS["Shiny Croagunk"].fastcallPortrait = 29179

POKEMONS["Shiny Toxicroak"].portrait = 30512
POKEMONS["Shiny Toxicroak"].fastcallPortrait = 29180

POKEMONS["Shiny Carnivine"].portrait = 30513
POKEMONS["Shiny Carnivine"].fastcallPortrait = 29181

POKEMONS["Shiny Finneon"].portrait = 30514
POKEMONS["Shiny Finneon"].fastcallPortrait = 29182

POKEMONS["Shiny Lumineon"].portrait = 30515
POKEMONS["Shiny Lumineon"].fastcallPortrait = 29183

POKEMONS["Shiny Mantyke"].portrait = 30516
POKEMONS["Shiny Mantyke"].fastcallPortrait = 29184

POKEMONS["Shiny Snover"].portrait = 30517
POKEMONS["Shiny Snover"].fastcallPortrait = 29185

POKEMONS["Shiny Abomasnow"].portrait = 30518
POKEMONS["Shiny Abomasnow"].fastcallPortrait = 29186

POKEMONS["Shiny Weavile"].portrait = 30519
POKEMONS["Shiny Weavile"].fastcallPortrait = 29187

POKEMONS["Shiny Magnezone"].portrait = 30520
POKEMONS["Shiny Magnezone"].fastcallPortrait = 29188

POKEMONS["Shiny Lickilicky"].portrait = 30521
POKEMONS["Shiny Lickilicky"].fastcallPortrait = 29189

POKEMONS["Shiny Rhyperior"].portrait = 30522
POKEMONS["Shiny Rhyperior"].fastcallPortrait = 29190

POKEMONS["Shiny Tangrowth"].portrait = 30523
POKEMONS["Shiny Tangrowth"].fastcallPortrait = 29191

POKEMONS["Shiny Electivire"].portrait = 30524
POKEMONS["Shiny Electivire"].fastcallPortrait = 29192

POKEMONS["Shiny Magmortar"].portrait = 30525
POKEMONS["Shiny Magmortar"].fastcallPortrait = 29193

POKEMONS["Shiny Togekiss"].portrait = 30526
POKEMONS["Shiny Togekiss"].fastcallPortrait = 29194

POKEMONS["Shiny Yanmega"].portrait = 30527
POKEMONS["Shiny Yanmega"].fastcallPortrait = 29195

POKEMONS["Shiny Leafeon"].portrait = 30528
POKEMONS["Shiny Leafeon"].fastcallPortrait = 29196

POKEMONS["Shiny Glaceon"].portrait = 30529
POKEMONS["Shiny Glaceon"].fastcallPortrait = 29197

POKEMONS["Shiny Gliscor"].portrait = 30530
POKEMONS["Shiny Gliscor"].fastcallPortrait = 29198

POKEMONS["Shiny Mamoswine"].portrait = 30531
POKEMONS["Shiny Mamoswine"].fastcallPortrait = 29199

POKEMONS["Shiny Porygon-Z"].portrait = 30532
POKEMONS["Shiny Porygon-Z"].fastcallPortrait = 29200

POKEMONS["Shiny Gallade"].portrait = 30533
POKEMONS["Shiny Gallade"].fastcallPortrait = 29201

POKEMONS["Shiny Probopass"].portrait = 30534
POKEMONS["Shiny Probopass"].fastcallPortrait = 29202

POKEMONS["Shiny Dusknoir"].portrait = 30535
POKEMONS["Shiny Dusknoir"].fastcallPortrait = 29203

POKEMONS["Shiny Froslass"].portrait = 30536
POKEMONS["Shiny Froslass"].fastcallPortrait = 29204

POKEMONS["Shiny Rotom"].portrait = 30537
POKEMONS["Shiny Rotom"].fastcallPortrait = 29205

POKEMONS["Shiny Snivy"].portrait = 31767
POKEMONS["Shiny Snivy"].fastcallPortrait = 30554

POKEMONS["Shiny Servine"].portrait = 31768
POKEMONS["Shiny Servine"].fastcallPortrait = 30555

POKEMONS["Shiny Serperior"].portrait = 31769
POKEMONS["Shiny Serperior"].fastcallPortrait = 30556

POKEMONS["Shiny Tepig"].portrait = 31770
POKEMONS["Shiny Tepig"].fastcallPortrait = 30557

POKEMONS["Shiny Pignite"].portrait = 31771
POKEMONS["Shiny Pignite"].fastcallPortrait = 30558

POKEMONS["Shiny Emboar"].portrait = 31772
POKEMONS["Shiny Emboar"].fastcallPortrait = 30559

POKEMONS["Shiny Oshawott"].portrait = 31773
POKEMONS["Shiny Oshawott"].fastcallPortrait = 30560

POKEMONS["Shiny Dewott"].portrait = 31774
POKEMONS["Shiny Dewott"].fastcallPortrait = 30561

POKEMONS["Shiny Samurott"].portrait = 31775
POKEMONS["Shiny Samurott"].fastcallPortrait = 30562

POKEMONS["Shiny Patrat"].portrait = 31776
POKEMONS["Shiny Patrat"].fastcallPortrait = 30563

POKEMONS["Shiny Watchog"].portrait = 31777
POKEMONS["Shiny Watchog"].fastcallPortrait = 30564

POKEMONS["Shiny Lillipup"].portrait = 31778
POKEMONS["Shiny Lillipup"].fastcallPortrait = 30565

POKEMONS["Shiny Herdier"].portrait = 31779
POKEMONS["Shiny Herdier"].fastcallPortrait = 30566

POKEMONS["Shiny Stoutland"].portrait = 31780
POKEMONS["Shiny Stoutland"].fastcallPortrait = 30567

POKEMONS["Shiny Purrloin"].portrait = 31781
POKEMONS["Shiny Purrloin"].fastcallPortrait = 30568

POKEMONS["Shiny Liepard"].portrait = 31782
POKEMONS["Shiny Liepard"].fastcallPortrait = 30569

POKEMONS["Shiny Pansage"].portrait = 31783
POKEMONS["Shiny Pansage"].fastcallPortrait = 30570

POKEMONS["Shiny Simisage"].portrait = 31784
POKEMONS["Shiny Simisage"].fastcallPortrait = 30571

POKEMONS["Shiny Pansear"].portrait = 31785
POKEMONS["Shiny Pansear"].fastcallPortrait = 30572

POKEMONS["Shiny Simisear"].portrait = 31786
POKEMONS["Shiny Simisear"].fastcallPortrait = 30573

POKEMONS["Shiny Panpour"].portrait = 31787
POKEMONS["Shiny Panpour"].fastcallPortrait = 30574

POKEMONS["Shiny Simipour"].portrait = 31788
POKEMONS["Shiny Simipour"].fastcallPortrait = 30575

POKEMONS["Shiny Munna"].portrait = 31789
POKEMONS["Shiny Munna"].fastcallPortrait = 30576

POKEMONS["Shiny Musharna"].portrait = 31790
POKEMONS["Shiny Musharna"].fastcallPortrait = 30577

POKEMONS["Shiny Pidove"].portrait = 31791
POKEMONS["Shiny Pidove"].fastcallPortrait = 30578

POKEMONS["Shiny Unfezant"].portrait = 31792
POKEMONS["Shiny Unfezant"].fastcallPortrait = 30579

POKEMONS["Shiny Blitzle"].portrait = 31793
POKEMONS["Shiny Blitzle"].fastcallPortrait = 30580

POKEMONS["Shiny Zebstrika"].portrait = 31794
POKEMONS["Shiny Zebstrika"].fastcallPortrait = 30581

POKEMONS["Shiny Roggenrola"].portrait = 31795
POKEMONS["Shiny Roggenrola"].fastcallPortrait = 30582

POKEMONS["Shiny Boldore"].portrait = 31796
POKEMONS["Shiny Boldore"].fastcallPortrait = 30583

POKEMONS["Shiny Gigalith"].portrait = 31797
POKEMONS["Shiny Gigalith"].fastcallPortrait = 30584

POKEMONS["Shiny Woobat"].portrait = 31798
POKEMONS["Shiny Woobat"].fastcallPortrait = 30585

POKEMONS["Shiny Swoobat"].portrait = 31799
POKEMONS["Shiny Swoobat"].fastcallPortrait = 30586

POKEMONS["Shiny Drilbur"].portrait = 31800
POKEMONS["Shiny Drilbur"].fastcallPortrait = 30587

POKEMONS["Shiny Excadrill"].portrait = 31801
POKEMONS["Shiny Excadrill"].fastcallPortrait = 30588

POKEMONS["Shiny Audino"].portrait = 31802
POKEMONS["Shiny Audino"].fastcallPortrait = 30589

POKEMONS["Shiny Timburr"].portrait = 31803
POKEMONS["Shiny Timburr"].fastcallPortrait = 30590

POKEMONS["Shiny Gurdurr"].portrait = 31804
POKEMONS["Shiny Gurdurr"].fastcallPortrait = 30591

POKEMONS["Shiny Conkeldurr"].portrait = 31805
POKEMONS["Shiny Conkeldurr"].fastcallPortrait = 30592

POKEMONS["Shiny Tympole"].portrait = 31806
POKEMONS["Shiny Tympole"].fastcallPortrait = 30593

POKEMONS["Shiny Palpitoad"].portrait = 31807
POKEMONS["Shiny Palpitoad"].fastcallPortrait = 30594

POKEMONS["Shiny Seismitoad"].portrait = 31808
POKEMONS["Shiny Seismitoad"].fastcallPortrait = 30595

POKEMONS["Shiny Throh"].portrait = 31809
POKEMONS["Shiny Throh"].fastcallPortrait = 30596

POKEMONS["Shiny Sawk"].portrait = 31810
POKEMONS["Shiny Sawk"].fastcallPortrait = 30597

POKEMONS["Shiny Sewaddle"].portrait = 31811
POKEMONS["Shiny Sewaddle"].fastcallPortrait = 30598

POKEMONS["Shiny Swadloon"].portrait = 31812
POKEMONS["Shiny Swadloon"].fastcallPortrait = 30599

POKEMONS["Shiny Leavanny"].portrait = 31813
POKEMONS["Shiny Leavanny"].fastcallPortrait = 30600

POKEMONS["Shiny Venipede"].portrait = 31814
POKEMONS["Shiny Venipede"].fastcallPortrait = 30601

POKEMONS["Shiny Whirlipede"].portrait = 31815
POKEMONS["Shiny Whirlipede"].fastcallPortrait = 30602

POKEMONS["Shiny Scolipede"].portrait = 31816
POKEMONS["Shiny Scolipede"].fastcallPortrait = 30603

POKEMONS["Shiny Cottonee"].portrait = 31817
POKEMONS["Shiny Cottonee"].fastcallPortrait = 30604

POKEMONS["Shiny Whimsicott"].portrait = 31818
POKEMONS["Shiny Whimsicott"].fastcallPortrait = 30605

POKEMONS["Shiny Petilil"].portrait = 31819
POKEMONS["Shiny Petilil"].fastcallPortrait = 30606

POKEMONS["Shiny Lilligant"].portrait = 31820
POKEMONS["Shiny Lilligant"].fastcallPortrait = 30607

POKEMONS["Shiny Basculin"].portrait = 31821
POKEMONS["Shiny Basculin"].fastcallPortrait = 30608

POKEMONS["Shiny Sandile"].portrait = 31822
POKEMONS["Shiny Sandile"].fastcallPortrait = 30609

POKEMONS["Shiny Krokorok"].portrait = 31823
POKEMONS["Shiny Krokorok"].fastcallPortrait = 30610

POKEMONS["Shiny Krookodile"].portrait = 31824
POKEMONS["Shiny Krookodile"].fastcallPortrait = 30611

POKEMONS["Shiny Darumaka"].portrait = 31825
POKEMONS["Shiny Darumaka"].fastcallPortrait = 30612

POKEMONS["Shiny Darmanitan"].portrait = 31826
POKEMONS["Shiny Darmanitan"].fastcallPortrait = 30613

POKEMONS["Shiny Maractus"].portrait = 31827
POKEMONS["Shiny Maractus"].fastcallPortrait = 30614

POKEMONS["Shiny Dwebble"].portrait = 31828
POKEMONS["Shiny Dwebble"].fastcallPortrait = 30615

POKEMONS["Shiny Crustle"].portrait = 31829
POKEMONS["Shiny Crustle"].fastcallPortrait = 30616

POKEMONS["Shiny Scraggy"].portrait = 31830
POKEMONS["Shiny Scraggy"].fastcallPortrait = 30617

POKEMONS["Shiny Scrafty"].portrait = 31831
POKEMONS["Shiny Scrafty"].fastcallPortrait = 30618

POKEMONS["Shiny Sigilyph"].portrait = 31832
POKEMONS["Shiny Sigilyph"].fastcallPortrait = 30619

POKEMONS["Shiny Yamask"].portrait = 31833
POKEMONS["Shiny Yamask"].fastcallPortrait = 30620

POKEMONS["Shiny Cofagrigus"].portrait = 31834
POKEMONS["Shiny Cofagrigus"].fastcallPortrait = 30621

POKEMONS["Shiny Tirtouga"].portrait = 31835
POKEMONS["Shiny Tirtouga"].fastcallPortrait = 30622

POKEMONS["Shiny Carracosta"].portrait = 31836
POKEMONS["Shiny Carracosta"].fastcallPortrait = 30623

POKEMONS["Shiny Archen"].portrait = 31837
POKEMONS["Shiny Archen"].fastcallPortrait = 30624

POKEMONS["Shiny Archeops"].portrait = 31838
POKEMONS["Shiny Archeops"].fastcallPortrait = 30625

POKEMONS["Shiny Trubbish"].portrait = 31839
POKEMONS["Shiny Trubbish"].fastcallPortrait = 30626

POKEMONS["Shiny Garbodor"].portrait = 31840
POKEMONS["Shiny Garbodor"].fastcallPortrait = 30627

POKEMONS["Shiny Zorua"].portrait = 31841
POKEMONS["Shiny Zorua"].fastcallPortrait = 30628

POKEMONS["Shiny Zoroark"].portrait = 31842
POKEMONS["Shiny Zoroark"].fastcallPortrait = 30629

POKEMONS["Shiny Minccino"].portrait = 31843
POKEMONS["Shiny Minccino"].fastcallPortrait = 30630

POKEMONS["Shiny Cinccino"].portrait = 31844
POKEMONS["Shiny Cinccino"].fastcallPortrait = 30631

POKEMONS["Shiny Gothita"].portrait = 31845
POKEMONS["Shiny Gothita"].fastcallPortrait = 30632

POKEMONS["Shiny Gothorita"].portrait = 31846
POKEMONS["Shiny Gothorita"].fastcallPortrait = 30633

POKEMONS["Shiny Gothitelle"].portrait = 31847
POKEMONS["Shiny Gothitelle"].fastcallPortrait = 30634

POKEMONS["Shiny Solosis"].portrait = 31848
POKEMONS["Shiny Solosis"].fastcallPortrait = 30635

POKEMONS["Shiny Duosion"].portrait = 31849
POKEMONS["Shiny Duosion"].fastcallPortrait = 30636

POKEMONS["Shiny Reuniclus"].portrait = 31850
POKEMONS["Shiny Reuniclus"].fastcallPortrait = 30637

POKEMONS["Shiny Ducklett"].portrait = 31851
POKEMONS["Shiny Ducklett"].fastcallPortrait = 30638

POKEMONS["Shiny Swanna"].portrait = 31852
POKEMONS["Shiny Swanna"].fastcallPortrait = 30639

POKEMONS["Shiny Vanillite"].portrait = 31853
POKEMONS["Shiny Vanillite"].fastcallPortrait = 30640

POKEMONS["Shiny Vanillish"].portrait = 31854
POKEMONS["Shiny Vanillish"].fastcallPortrait = 30641

POKEMONS["Shiny Vanilluxe"].portrait = 31855
POKEMONS["Shiny Vanilluxe"].fastcallPortrait = 30642

POKEMONS["Shiny Deerling"].portrait = 31856
POKEMONS["Shiny Deerling"].fastcallPortrait = 30643

POKEMONS["Shiny Sawsbuck"].portrait = 31857
POKEMONS["Shiny Sawsbuck"].fastcallPortrait = 30644

POKEMONS["Shiny Emolga"].portrait = 31858
POKEMONS["Shiny Emolga"].fastcallPortrait = 30645

POKEMONS["Shiny Karrablast"].portrait = 31859
POKEMONS["Shiny Karrablast"].fastcallPortrait = 30646

POKEMONS["Shiny Escavalier"].portrait = 31860
POKEMONS["Shiny Escavalier"].fastcallPortrait = 30647

POKEMONS["Shiny Foongus"].portrait = 31861
POKEMONS["Shiny Foongus"].fastcallPortrait = 30648

POKEMONS["Shiny Amoonguss"].portrait = 31862
POKEMONS["Shiny Amoonguss"].fastcallPortrait = 30649

POKEMONS["Shiny Frillish"].portrait = 31863
POKEMONS["Shiny Frillish"].fastcallPortrait = 30650

POKEMONS["Shiny Jellicent"].portrait = 31864
POKEMONS["Shiny Jellicent"].fastcallPortrait = 30651

POKEMONS["Shiny Alomomola"].portrait = 31865
POKEMONS["Shiny Alomomola"].fastcallPortrait = 30652

POKEMONS["Shiny Joltik"].portrait = 31866
POKEMONS["Shiny Joltik"].fastcallPortrait = 30653

POKEMONS["Shiny Galvantula"].portrait = 31867
POKEMONS["Shiny Galvantula"].fastcallPortrait = 30654

POKEMONS["Shiny Ferroseed"].portrait = 31868
POKEMONS["Shiny Ferroseed"].fastcallPortrait = 30655

POKEMONS["Shiny Ferrothorn"].portrait = 31869
POKEMONS["Shiny Ferrothorn"].fastcallPortrait = 30656

POKEMONS["Shiny Klink"].portrait = 31870
POKEMONS["Shiny Klink"].fastcallPortrait = 30657

POKEMONS["Shiny Klang"].portrait = 31871
POKEMONS["Shiny Klang"].fastcallPortrait = 30658

POKEMONS["Shiny Klinklang"].portrait = 31872
POKEMONS["Shiny Klinklang"].fastcallPortrait = 30659

POKEMONS["Shiny Tynamo"].portrait = 31873
POKEMONS["Shiny Tynamo"].fastcallPortrait = 30660

POKEMONS["Shiny Eelektrik"].portrait = 31874
POKEMONS["Shiny Eelektrik"].fastcallPortrait = 30661

POKEMONS["Shiny Eelektross"].portrait = 31875
POKEMONS["Shiny Eelektross"].fastcallPortrait = 30662

POKEMONS["Shiny Elgyem"].portrait = 31876
POKEMONS["Shiny Elgyem"].fastcallPortrait = 30663

POKEMONS["Shiny Beheeyem"].portrait = 31877
POKEMONS["Shiny Beheeyem"].fastcallPortrait = 30664

POKEMONS["Shiny Litwick"].portrait = 31878
POKEMONS["Shiny Litwick"].fastcallPortrait = 30665

POKEMONS["Shiny Lampent"].portrait = 31879
POKEMONS["Shiny Lampent"].fastcallPortrait = 30666

POKEMONS["Shiny Chandelure"].portrait = 31880
POKEMONS["Shiny Chandelure"].fastcallPortrait = 30667

POKEMONS["Shiny Axew"].portrait = 31881
POKEMONS["Shiny Axew"].fastcallPortrait = 30668

POKEMONS["Shiny Fraxure"].portrait = 31882
POKEMONS["Shiny Fraxure"].fastcallPortrait = 30669

POKEMONS["Shiny Haxorus"].portrait = 31883
POKEMONS["Shiny Haxorus"].fastcallPortrait = 30670

POKEMONS["Shiny Cubchoo"].portrait = 31884
POKEMONS["Shiny Cubchoo"].fastcallPortrait = 30671

POKEMONS["Shiny Beartic"].portrait = 31885
POKEMONS["Shiny Beartic"].fastcallPortrait = 30672

POKEMONS["Shiny Cryogonal"].portrait = 31886
POKEMONS["Shiny Cryogonal"].fastcallPortrait = 30673

POKEMONS["Shiny Shelmet"].portrait = 31887
POKEMONS["Shiny Shelmet"].fastcallPortrait = 30674

POKEMONS["Shiny Accelgor"].portrait = 31888
POKEMONS["Shiny Accelgor"].fastcallPortrait = 30675

POKEMONS["Shiny Stunfisk"].portrait = 31889
POKEMONS["Shiny Stunfisk"].fastcallPortrait = 30676

POKEMONS["Shiny Mienfoo"].portrait = 31890
POKEMONS["Shiny Mienfoo"].fastcallPortrait = 30677

POKEMONS["Shiny Mienshao"].portrait = 31891
POKEMONS["Shiny Mienshao"].fastcallPortrait = 30678

POKEMONS["Shiny Druddigon"].portrait = 31892
POKEMONS["Shiny Druddigon"].fastcallPortrait = 30679

POKEMONS["Shiny Golett"].portrait = 31893
POKEMONS["Shiny Golett"].fastcallPortrait = 30680

POKEMONS["Shiny Golurk"].portrait = 31894
POKEMONS["Shiny Golurk"].fastcallPortrait = 30681

POKEMONS["Shiny Pawniard"].portrait = 31895
POKEMONS["Shiny Pawniard"].fastcallPortrait = 30682

POKEMONS["Shiny Bisharp"].portrait = 31896
POKEMONS["Shiny Bisharp"].fastcallPortrait = 30683

POKEMONS["Shiny Bouffalant"].portrait = 31897
POKEMONS["Shiny Bouffalant"].fastcallPortrait = 30684

POKEMONS["Shiny Rufflet"].portrait = 31898
POKEMONS["Shiny Rufflet"].fastcallPortrait = 30685

POKEMONS["Shiny Braviary"].portrait = 31899
POKEMONS["Shiny Braviary"].fastcallPortrait = 30686

POKEMONS["Shiny Vullaby"].portrait = 31900
POKEMONS["Shiny Vullaby"].fastcallPortrait = 30687

POKEMONS["Shiny Mandibuzz"].portrait = 31901
POKEMONS["Shiny Mandibuzz"].fastcallPortrait = 30688

POKEMONS["Shiny Heatmor"].portrait = 31902
POKEMONS["Shiny Heatmor"].fastcallPortrait = 30689

POKEMONS["Shiny Durant"].portrait = 31903
POKEMONS["Shiny Durant"].fastcallPortrait = 30690

POKEMONS["Shiny Deino"].portrait = 31904
POKEMONS["Shiny Deino"].fastcallPortrait = 30691

POKEMONS["Shiny Zweilous"].portrait = 31905
POKEMONS["Shiny Zweilous"].fastcallPortrait = 30692

POKEMONS["Shiny Hydreigon"].portrait = 31906
POKEMONS["Shiny Hydreigon"].fastcallPortrait = 30693

POKEMONS["Shiny Larvesta"].portrait = 31907
POKEMONS["Shiny Larvesta"].fastcallPortrait = 30694

POKEMONS["Shiny Volcarona"].portrait = 31908
POKEMONS["Shiny Volcarona"].fastcallPortrait = 30695

POKEMONS["Shiny Chespin"].portrait = 31909
POKEMONS["Shiny Chespin"].fastcallPortrait = 30696

POKEMONS["Shiny Quilladin"].portrait = 31910
POKEMONS["Shiny Quilladin"].fastcallPortrait = 30697

POKEMONS["Shiny Chesnaught"].portrait = 31911
POKEMONS["Shiny Chesnaught"].fastcallPortrait = 30698

POKEMONS["Shiny Fennekin"].portrait = 31912
POKEMONS["Shiny Fennekin"].fastcallPortrait = 30699

POKEMONS["Shiny Braixen"].portrait = 31913
POKEMONS["Shiny Braixen"].fastcallPortrait = 30700

POKEMONS["Shiny Delphox"].portrait = 31914
POKEMONS["Shiny Delphox"].fastcallPortrait = 30701

POKEMONS["Shiny Froakie"].portrait = 31915
POKEMONS["Shiny Froakie"].fastcallPortrait = 30702

POKEMONS["Shiny Frogadier"].portrait = 31916
POKEMONS["Shiny Frogadier"].fastcallPortrait = 30703

POKEMONS["Shiny Greninja"].portrait = 31917
POKEMONS["Shiny Greninja"].fastcallPortrait = 30704

POKEMONS["Shiny Bunnelby"].portrait = 31918
POKEMONS["Shiny Bunnelby"].fastcallPortrait = 30705

POKEMONS["Shiny Diggersby"].portrait = 31919
POKEMONS["Shiny Diggersby"].fastcallPortrait = 30706

POKEMONS["Shiny Fletchling"].portrait = 31920
POKEMONS["Shiny Fletchling"].fastcallPortrait = 30707

POKEMONS["Shiny Fletchinder"].portrait = 31921
POKEMONS["Shiny Fletchinder"].fastcallPortrait = 30708

POKEMONS["Shiny Talonflame"].portrait = 31922
POKEMONS["Shiny Talonflame"].fastcallPortrait = 30709

POKEMONS["Shiny Scatterbug"].portrait = 31923
POKEMONS["Shiny Scatterbug"].fastcallPortrait = 30710

POKEMONS["Shiny Spewpa"].portrait = 31924
POKEMONS["Shiny Spewpa"].fastcallPortrait = 30711

POKEMONS["Shiny Vivillon"].portrait = 31925
POKEMONS["Shiny Vivillon"].fastcallPortrait = 30712

POKEMONS["Shiny Litleo"].portrait = 31926
POKEMONS["Shiny Litleo"].fastcallPortrait = 30713

POKEMONS["Shiny Pyroar"].portrait = 31927
POKEMONS["Shiny Pyroar"].fastcallPortrait = 30714

POKEMONS["Shiny Flabebe"].portrait = 31928
POKEMONS["Shiny Flabebe"].fastcallPortrait = 30715

POKEMONS["Shiny Floette"].portrait = 31929
POKEMONS["Shiny Floette"].fastcallPortrait = 30716

POKEMONS["Shiny Florges"].portrait = 31930
POKEMONS["Shiny Florges"].fastcallPortrait = 30717

POKEMONS["Shiny Skiddo"].portrait = 31931
POKEMONS["Shiny Skiddo"].fastcallPortrait = 30718

POKEMONS["Shiny Gogoat"].portrait = 31932
POKEMONS["Shiny Gogoat"].fastcallPortrait = 30719

POKEMONS["Shiny Pancham"].portrait = 31933
POKEMONS["Shiny Pancham"].fastcallPortrait = 30720

POKEMONS["Shiny Pangoro"].portrait = 31934
POKEMONS["Shiny Pangoro"].fastcallPortrait = 30721

POKEMONS["Shiny Furfrou"].portrait = 31935
POKEMONS["Shiny Furfrou"].fastcallPortrait = 30722

POKEMONS["Shiny Espurr"].portrait = 31936
POKEMONS["Shiny Espurr"].fastcallPortrait = 30723

POKEMONS["Shiny Meowstic"].portrait = 31937
POKEMONS["Shiny Meowstic"].fastcallPortrait = 30724

POKEMONS["Shiny Honedge"].portrait = 31938
POKEMONS["Shiny Honedge"].fastcallPortrait = 30725

POKEMONS["Shiny Doublade"].portrait = 31939
POKEMONS["Shiny Doublade"].fastcallPortrait = 30726

POKEMONS["Shiny Aegislash"].portrait = 31940
POKEMONS["Shiny Aegislash"].fastcallPortrait = 30727

POKEMONS["Shiny Spritzee"].portrait = 31941
POKEMONS["Shiny Spritzee"].fastcallPortrait = 30728

POKEMONS["Shiny Swirlix"].portrait = 31942
POKEMONS["Shiny Swirlix"].fastcallPortrait = 30729

POKEMONS["Shiny Slurpuff"].portrait = 31943
POKEMONS["Shiny Slurpuff"].fastcallPortrait = 30730

POKEMONS["Shiny Inkay"].portrait = 31944
POKEMONS["Shiny Inkay"].fastcallPortrait = 30731

POKEMONS["Shiny Malamar"].portrait = 31945
POKEMONS["Shiny Malamar"].fastcallPortrait = 30732

POKEMONS["Shiny Binacle"].portrait = 31946
POKEMONS["Shiny Binacle"].fastcallPortrait = 30733

POKEMONS["Shiny Barbaracle"].portrait = 31947
POKEMONS["Shiny Barbaracle"].fastcallPortrait = 30734

POKEMONS["Shiny Skrelp"].portrait = 31948
POKEMONS["Shiny Skrelp"].fastcallPortrait = 30735

POKEMONS["Shiny Dragalge"].portrait = 31949
POKEMONS["Shiny Dragalge"].fastcallPortrait = 30736

POKEMONS["Shiny Clauncher"].portrait = 31950
POKEMONS["Shiny Clauncher"].fastcallPortrait = 30737

POKEMONS["Shiny Clawitzer"].portrait = 31951
POKEMONS["Shiny Clawitzer"].fastcallPortrait = 30738

POKEMONS["Shiny Helioptile"].portrait = 31952
POKEMONS["Shiny Helioptile"].fastcallPortrait = 30739

POKEMONS["Shiny Heliolisk"].portrait = 31953
POKEMONS["Shiny Heliolisk"].fastcallPortrait = 30740

POKEMONS["Shiny Tyrunt"].portrait = 31954
POKEMONS["Shiny Tyrunt"].fastcallPortrait = 30741

POKEMONS["Shiny Tyrantrum"].portrait = 31955
POKEMONS["Shiny Tyrantrum"].fastcallPortrait = 30742

POKEMONS["Shiny Amaura"].portrait = 31956
POKEMONS["Shiny Amaura"].fastcallPortrait = 30743

POKEMONS["Shiny Aurorus"].portrait = 31957
POKEMONS["Shiny Aurorus"].fastcallPortrait = 30744

POKEMONS["Shiny Sylveon"].portrait = 31958
POKEMONS["Shiny Sylveon"].fastcallPortrait = 30745

POKEMONS["Shiny Hawlucha"].portrait = 31959
POKEMONS["Shiny Hawlucha"].fastcallPortrait = 30746

POKEMONS["Shiny Dedenne"].portrait = 31960
POKEMONS["Shiny Dedenne"].fastcallPortrait = 30747

POKEMONS["Shiny Carbink"].portrait = 31961
POKEMONS["Shiny Carbink"].fastcallPortrait = 30748

POKEMONS["Shiny Goomy"].portrait = 31962
POKEMONS["Shiny Goomy"].fastcallPortrait = 30749

POKEMONS["Shiny Sliggoo"].portrait = 31963
POKEMONS["Shiny Sliggoo"].fastcallPortrait = 30750

POKEMONS["Shiny Goodra"].portrait = 31964
POKEMONS["Shiny Goodra"].fastcallPortrait = 30751

POKEMONS["Shiny Klefki"].portrait = 31965
POKEMONS["Shiny Klefki"].fastcallPortrait = 30752

POKEMONS["Shiny Phantump"].portrait = 31966
POKEMONS["Shiny Phantump"].fastcallPortrait = 30753

POKEMONS["Shiny Trevenant"].portrait = 31967
POKEMONS["Shiny Trevenant"].fastcallPortrait = 30754

POKEMONS["Shiny Pumpkaboo"].portrait = 31968
POKEMONS["Shiny Pumpkaboo"].fastcallPortrait = 30755

POKEMONS["Shiny Gourgeist"].portrait = 31969
POKEMONS["Shiny Gourgeist"].fastcallPortrait = 30756

POKEMONS["Shiny Bergmite"].portrait = 31970
POKEMONS["Shiny Bergmite"].fastcallPortrait = 30757

POKEMONS["Shiny Avalugg"].portrait = 31971
POKEMONS["Shiny Avalugg"].fastcallPortrait = 30758

POKEMONS["Shiny Noibat"].portrait = 31972
POKEMONS["Shiny Noibat"].fastcallPortrait = 30759

POKEMONS["Shiny Noivern"].portrait = 31973
POKEMONS["Shiny Noivern"].fastcallPortrait = 30760

POKEMONS["Shiny Rowlet"].portrait = 31974
POKEMONS["Shiny Rowlet"].fastcallPortrait = 30761

POKEMONS["Shiny Dartrix"].portrait = 31975
POKEMONS["Shiny Dartrix"].fastcallPortrait = 30762

POKEMONS["Shiny Decidueye"].portrait = 31976
POKEMONS["Shiny Decidueye"].fastcallPortrait = 30763

POKEMONS["Shiny Litten"].portrait = 31977
POKEMONS["Shiny Litten"].fastcallPortrait = 30764

POKEMONS["Shiny Torracat"].portrait = 31978
POKEMONS["Shiny Torracat"].fastcallPortrait = 30765

POKEMONS["Shiny Incineroar"].portrait = 31979
POKEMONS["Shiny Incineroar"].fastcallPortrait = 30766

POKEMONS["Shiny Popplio"].portrait = 31980
POKEMONS["Shiny Popplio"].fastcallPortrait = 30767

POKEMONS["Shiny Brionne"].portrait = 31981
POKEMONS["Shiny Brionne"].fastcallPortrait = 30768

POKEMONS["Shiny Primarina"].portrait = 31982
POKEMONS["Shiny Primarina"].fastcallPortrait = 30769

POKEMONS["Shiny Pikipek"].portrait = 31983
POKEMONS["Shiny Pikipek"].fastcallPortrait = 30770

POKEMONS["Shiny Yungoos"].portrait = 31984
POKEMONS["Shiny Yungoos"].fastcallPortrait = 30771

POKEMONS["Shiny Grubbin"].portrait = 31985
POKEMONS["Shiny Grubbin"].fastcallPortrait = 30772

POKEMONS["Shiny Charjabug"].portrait = 31986
POKEMONS["Shiny Charjabug"].fastcallPortrait = 30773

POKEMONS["Shiny Vikavolt"].portrait = 31987
POKEMONS["Shiny Vikavolt"].fastcallPortrait = 30774

POKEMONS["Shiny Crabrawler"].portrait = 31988
POKEMONS["Shiny Crabrawler"].fastcallPortrait = 30775

POKEMONS["Shiny Crabominable"].portrait = 31989
POKEMONS["Shiny Crabominable"].fastcallPortrait = 30776

POKEMONS["Shiny Oricorio"].portrait = 31990
POKEMONS["Shiny Oricorio"].fastcallPortrait = 30777

POKEMONS["Shiny Cutiefly"].portrait = 31991
POKEMONS["Shiny Cutiefly"].fastcallPortrait = 30778

POKEMONS["Shiny Ribombee"].portrait = 31992
POKEMONS["Shiny Ribombee"].fastcallPortrait = 30779

POKEMONS["Shiny Rockruff"].portrait = 31993
POKEMONS["Shiny Rockruff"].fastcallPortrait = 30780

POKEMONS["Shiny Lycanroc"].portrait = 31994
POKEMONS["Shiny Lycanroc"].fastcallPortrait = 30781

POKEMONS["Shiny Wishiwashi"].portrait = 31995
POKEMONS["Shiny Wishiwashi"].fastcallPortrait = 30782

POKEMONS["Shiny Mareanie"].portrait = 31996
POKEMONS["Shiny Mareanie"].fastcallPortrait = 30783

POKEMONS["Shiny Toxapex"].portrait = 31997
POKEMONS["Shiny Toxapex"].fastcallPortrait = 30784

POKEMONS["Shiny Mudbray"].portrait = 31998
POKEMONS["Shiny Mudbray"].fastcallPortrait = 30785

POKEMONS["Shiny Mudsdale"].portrait = 31999
POKEMONS["Shiny Mudsdale"].fastcallPortrait = 30786

POKEMONS["Shiny Dewpider"].portrait = 32000
POKEMONS["Shiny Dewpider"].fastcallPortrait = 30787

POKEMONS["Shiny Araquanid"].portrait = 32001
POKEMONS["Shiny Araquanid"].fastcallPortrait = 30788

POKEMONS["Shiny Fomantis"].portrait = 32002
POKEMONS["Shiny Fomantis"].fastcallPortrait = 30789

POKEMONS["Shiny Lurantis"].portrait = 32003
POKEMONS["Shiny Lurantis"].fastcallPortrait = 30790

POKEMONS["Shiny Morelull"].portrait = 32004
POKEMONS["Shiny Morelull"].fastcallPortrait = 30791

POKEMONS["Shiny Salandit"].portrait = 32005
POKEMONS["Shiny Salandit"].fastcallPortrait = 30792

POKEMONS["Shiny Salazzle"].portrait = 32006
POKEMONS["Shiny Salazzle"].fastcallPortrait = 30793

POKEMONS["Shiny Stufful"].portrait = 32007
POKEMONS["Shiny Stufful"].fastcallPortrait = 30794

POKEMONS["Shiny Bewear"].portrait = 32008
POKEMONS["Shiny Bewear"].fastcallPortrait = 30795

POKEMONS["Shiny Bounsweet"].portrait = 32009
POKEMONS["Shiny Bounsweet"].fastcallPortrait = 30796

POKEMONS["Shiny Steenee"].portrait = 32010
POKEMONS["Shiny Steenee"].fastcallPortrait = 30797

POKEMONS["Shiny Tsareena"].portrait = 32011
POKEMONS["Shiny Tsareena"].fastcallPortrait = 30798

POKEMONS["Shiny Comfey"].portrait = 32012
POKEMONS["Shiny Comfey"].fastcallPortrait = 30799

POKEMONS["Shiny Passimian"].portrait = 32013
POKEMONS["Shiny Passimian"].fastcallPortrait = 30800

POKEMONS["Shiny Wimpod"].portrait = 32014
POKEMONS["Shiny Wimpod"].fastcallPortrait = 30801

POKEMONS["Shiny Golisopod"].portrait = 32015
POKEMONS["Shiny Golisopod"].fastcallPortrait = 30802

POKEMONS["Shiny Sandygast"].portrait = 32016
POKEMONS["Shiny Sandygast"].fastcallPortrait = 30803

POKEMONS["Shiny Palossand"].portrait = 32017
POKEMONS["Shiny Palossand"].fastcallPortrait = 30804

POKEMONS["Shiny Pyukumuku"].portrait = 32018
POKEMONS["Shiny Pyukumuku"].fastcallPortrait = 30805

POKEMONS["Shiny Minior"].portrait = 32019
POKEMONS["Shiny Minior"].fastcallPortrait = 30806

POKEMONS["Shiny Komala"].portrait = 32020
POKEMONS["Shiny Komala"].fastcallPortrait = 30807

POKEMONS["Shiny Turtonator"].portrait = 32021
POKEMONS["Shiny Turtonator"].fastcallPortrait = 30808

POKEMONS["Shiny Togedemaru"].portrait = 32022
POKEMONS["Shiny Togedemaru"].fastcallPortrait = 30809

POKEMONS["Shiny Mimikyu"].portrait = 32023
POKEMONS["Shiny Mimikyu"].fastcallPortrait = 30810

POKEMONS["Shiny Bruxish"].portrait = 32024
POKEMONS["Shiny Bruxish"].fastcallPortrait = 30811

POKEMONS["Shiny Drampa"].portrait = 32025
POKEMONS["Shiny Drampa"].fastcallPortrait = 30812

POKEMONS["Shiny Dhelmise"].portrait = 32026
POKEMONS["Shiny Dhelmise"].fastcallPortrait = 30813

POKEMONS["Shiny Jangmo-o"].portrait = 32027
POKEMONS["Shiny Jangmo-o"].fastcallPortrait = 30814

POKEMONS["Shiny Hakamo-o"].portrait = 32028
POKEMONS["Shiny Hakamo-o"].fastcallPortrait = 30815

POKEMONS["Shiny Kommo-o"].portrait = 32029
POKEMONS["Shiny Kommo-o"].fastcallPortrait = 30816

POKEMONS["Shiny Nihilego"].portrait = 32030
POKEMONS["Shiny Nihilego"].fastcallPortrait = 30817

POKEMONS["Shiny Buzzwole"].portrait = 32031
POKEMONS["Shiny Buzzwole"].fastcallPortrait = 30818

POKEMONS["Shiny Pheromosa"].portrait = 32032
POKEMONS["Shiny Pheromosa"].fastcallPortrait = 30819

POKEMONS["Shiny Xurkitree"].portrait = 32033
POKEMONS["Shiny Xurkitree"].fastcallPortrait = 30820

POKEMONS["Shiny Celesteela"].portrait = 32034
POKEMONS["Shiny Celesteela"].fastcallPortrait = 30821

POKEMONS["Shiny Kartana"].portrait = 32035
POKEMONS["Shiny Kartana"].fastcallPortrait = 30822

POKEMONS["Shiny Guzzlord"].portrait = 32036
POKEMONS["Shiny Guzzlord"].fastcallPortrait = 30823

POKEMONS["Shiny Poipole"].portrait = 32037
POKEMONS["Shiny Poipole"].fastcallPortrait = 30824

POKEMONS["Shiny Naganadel"].portrait = 32038
POKEMONS["Shiny Naganadel"].fastcallPortrait = 30825

POKEMONS["Shiny Stakataka"].portrait = 32039
POKEMONS["Shiny Stakataka"].fastcallPortrait = 30826

POKEMONS["Shiny Blacephalon"].portrait = 32040
POKEMONS["Shiny Blacephalon"].fastcallPortrait = 30827

POKEMONS["Shiny Grookey"].portrait = 32041
POKEMONS["Shiny Grookey"].fastcallPortrait = 30828

POKEMONS["Shiny Thwackey"].portrait = 32042
POKEMONS["Shiny Thwackey"].fastcallPortrait = 30829

POKEMONS["Shiny Rillaboom"].portrait = 32043
POKEMONS["Shiny Rillaboom"].fastcallPortrait = 30830

POKEMONS["Shiny Scorbunny"].portrait = 32044
POKEMONS["Shiny Scorbunny"].fastcallPortrait = 30831

POKEMONS["Shiny Raboot"].portrait = 32045
POKEMONS["Shiny Raboot"].fastcallPortrait = 30832

POKEMONS["Shiny Cinderace"].portrait = 32046
POKEMONS["Shiny Cinderace"].fastcallPortrait = 30833

POKEMONS["Shiny Sobble"].portrait = 32047
POKEMONS["Shiny Sobble"].fastcallPortrait = 30834

POKEMONS["Shiny Drizzile"].portrait = 32048
POKEMONS["Shiny Drizzile"].fastcallPortrait = 30835

POKEMONS["Shiny Inteleon"].portrait = 32049
POKEMONS["Shiny Inteleon"].fastcallPortrait = 30836

POKEMONS["Shiny Skwovet"].portrait = 32050
POKEMONS["Shiny Skwovet"].fastcallPortrait = 30837

POKEMONS["Shiny Greedent"].portrait = 32051
POKEMONS["Shiny Greedent"].fastcallPortrait = 30838

POKEMONS["Shiny Rookidee"].portrait = 32052
POKEMONS["Shiny Rookidee"].fastcallPortrait = 30839

POKEMONS["Shiny Corvisquire"].portrait = 32053
POKEMONS["Shiny Corvisquire"].fastcallPortrait = 30840

POKEMONS["Shiny Corviknight"].portrait = 32054
POKEMONS["Shiny Corviknight"].fastcallPortrait = 30841

POKEMONS["Shiny Blipbug"].portrait = 32055
POKEMONS["Shiny Blipbug"].fastcallPortrait = 30842

POKEMONS["Shiny Dottler"].portrait = 32056
POKEMONS["Shiny Dottler"].fastcallPortrait = 30843

POKEMONS["Shiny Orbeetle"].portrait = 32057
POKEMONS["Shiny Orbeetle"].fastcallPortrait = 30844

POKEMONS["Shiny Nickit"].portrait = 32058
POKEMONS["Shiny Nickit"].fastcallPortrait = 30845

POKEMONS["Shiny Thievul"].portrait = 32059
POKEMONS["Shiny Thievul"].fastcallPortrait = 30846

POKEMONS["Shiny Gossifleur"].portrait = 32060
POKEMONS["Shiny Gossifleur"].fastcallPortrait = 30847

POKEMONS["Shiny Eldegoss"].portrait = 32061
POKEMONS["Shiny Eldegoss"].fastcallPortrait = 30848

POKEMONS["Shiny Wooloo"].portrait = 32062
POKEMONS["Shiny Wooloo"].fastcallPortrait = 30849

POKEMONS["Shiny Dubwool"].portrait = 32063
POKEMONS["Shiny Dubwool"].fastcallPortrait = 30850

POKEMONS["Shiny Chewtle"].portrait = 32064
POKEMONS["Shiny Chewtle"].fastcallPortrait = 30851

POKEMONS["Shiny Drednaw"].portrait = 32065
POKEMONS["Shiny Drednaw"].fastcallPortrait = 30852

POKEMONS["Shiny Yamper"].portrait = 32066
POKEMONS["Shiny Yamper"].fastcallPortrait = 30853

POKEMONS["Shiny Boltund"].portrait = 32067
POKEMONS["Shiny Boltund"].fastcallPortrait = 30854

POKEMONS["Shiny Rolycoly"].portrait = 32068
POKEMONS["Shiny Rolycoly"].fastcallPortrait = 30855

POKEMONS["Shiny Applin"].portrait = 32069
POKEMONS["Shiny Applin"].fastcallPortrait = 30856

POKEMONS["Shiny Flapple"].portrait = 32070
POKEMONS["Shiny Flapple"].fastcallPortrait = 30857

POKEMONS["Shiny Appletun"].portrait = 32071
POKEMONS["Shiny Appletun"].fastcallPortrait = 30858

POKEMONS["Shiny Silicobra"].portrait = 32072
POKEMONS["Shiny Silicobra"].fastcallPortrait = 30859

POKEMONS["Shiny Sandaconda"].portrait = 32073
POKEMONS["Shiny Sandaconda"].fastcallPortrait = 30860

POKEMONS["Shiny Cramorant"].portrait = 32074
POKEMONS["Shiny Cramorant"].fastcallPortrait = 30861

POKEMONS["Shiny Arrokuda"].portrait = 32075
POKEMONS["Shiny Arrokuda"].fastcallPortrait = 30862

POKEMONS["Shiny Barraskewda"].portrait = 32076
POKEMONS["Shiny Barraskewda"].fastcallPortrait = 30863

POKEMONS["Shiny Toxel"].portrait = 32077
POKEMONS["Shiny Toxel"].fastcallPortrait = 30864

POKEMONS["Shiny Toxtricity"].portrait = 32078
POKEMONS["Shiny Toxtricity"].fastcallPortrait = 30865

POKEMONS["Shiny Sizzlipede"].portrait = 32079
POKEMONS["Shiny Sizzlipede"].fastcallPortrait = 30866

POKEMONS["Shiny Centiskorch"].portrait = 32080
POKEMONS["Shiny Centiskorch"].fastcallPortrait = 30867

POKEMONS["Shiny Clobbopus"].portrait = 32081
POKEMONS["Shiny Clobbopus"].fastcallPortrait = 30868

POKEMONS["Shiny Grapploct"].portrait = 32082
POKEMONS["Shiny Grapploct"].fastcallPortrait = 30869

POKEMONS["Shiny Sinistea"].portrait = 32083
POKEMONS["Shiny Sinistea"].fastcallPortrait = 30870

POKEMONS["Shiny Polteageist"].portrait = 32084
POKEMONS["Shiny Polteageist"].fastcallPortrait = 30871

POKEMONS["Shiny Hatenna"].portrait = 32085
POKEMONS["Shiny Hatenna"].fastcallPortrait = 30872

POKEMONS["Shiny Hattrem"].portrait = 32086
POKEMONS["Shiny Hattrem"].fastcallPortrait = 30873

POKEMONS["Shiny Hatterene"].portrait = 32087
POKEMONS["Shiny Hatterene"].fastcallPortrait = 30874

POKEMONS["Shiny Impidimp"].portrait = 32088
POKEMONS["Shiny Impidimp"].fastcallPortrait = 30875

POKEMONS["Shiny Morgrem"].portrait = 32089
POKEMONS["Shiny Morgrem"].fastcallPortrait = 30876

POKEMONS["Shiny Grimmsnarl"].portrait = 32090
POKEMONS["Shiny Grimmsnarl"].fastcallPortrait = 30877

POKEMONS["Shiny Obstagoon"].portrait = 32091
POKEMONS["Shiny Obstagoon"].fastcallPortrait = 30878

POKEMONS["Shiny Perrserker"].portrait = 32092
POKEMONS["Shiny Perrserker"].fastcallPortrait = 30879

POKEMONS["Shiny Cursola"].portrait = 32093
POKEMONS["Shiny Cursola"].fastcallPortrait = 30880

POKEMONS["Shiny Sirfetchd"].portrait = 32094
POKEMONS["Shiny Sirfetchd"].fastcallPortrait = 30881

POKEMONS["Shiny Runerigus"].portrait = 32095
POKEMONS["Shiny Runerigus"].fastcallPortrait = 30882

POKEMONS["Shiny Milcery"].portrait = 32096
POKEMONS["Shiny Milcery"].fastcallPortrait = 30883

POKEMONS["Shiny Alcremie"].portrait = 32097
POKEMONS["Shiny Alcremie"].fastcallPortrait = 30884

POKEMONS["Shiny Pincurchin"].portrait = 32098
POKEMONS["Shiny Pincurchin"].fastcallPortrait = 30885

POKEMONS["Shiny Snom"].portrait = 32099
POKEMONS["Shiny Snom"].fastcallPortrait = 30886

POKEMONS["Shiny Frosmoth"].portrait = 32100
POKEMONS["Shiny Frosmoth"].fastcallPortrait = 30887

POKEMONS["Shiny Stonjourner"].portrait = 32101
POKEMONS["Shiny Stonjourner"].fastcallPortrait = 30888

POKEMONS["Shiny Eiscue"].portrait = 32102
POKEMONS["Shiny Eiscue"].fastcallPortrait = 30889

POKEMONS["Shiny Indeedee"].portrait = 32103
POKEMONS["Shiny Indeedee"].fastcallPortrait = 30890

POKEMONS["Shiny Morpeko"].portrait = 32104
POKEMONS["Shiny Morpeko"].fastcallPortrait = 30891

POKEMONS["Shiny Cufant"].portrait = 32105
POKEMONS["Shiny Cufant"].fastcallPortrait = 30892

POKEMONS["Shiny Copperajah"].portrait = 32106
POKEMONS["Shiny Copperajah"].fastcallPortrait = 30893

POKEMONS["Shiny Dracozolt"].portrait = 32107
POKEMONS["Shiny Dracozolt"].fastcallPortrait = 30894

POKEMONS["Shiny Arctozolt"].portrait = 32108
POKEMONS["Shiny Arctozolt"].fastcallPortrait = 30895

POKEMONS["Shiny Dracovish"].portrait = 32109
POKEMONS["Shiny Dracovish"].fastcallPortrait = 30896

POKEMONS["Shiny Arctovish"].portrait = 32110
POKEMONS["Shiny Arctovish"].fastcallPortrait = 30897

POKEMONS["Shiny Duraludon"].portrait = 32111
POKEMONS["Shiny Duraludon"].fastcallPortrait = 30898

POKEMONS["Shiny Dreepy"].portrait = 32112
POKEMONS["Shiny Dreepy"].fastcallPortrait = 30899

POKEMONS["Shiny Drakloak"].portrait = 32113
POKEMONS["Shiny Drakloak"].fastcallPortrait = 30900

POKEMONS["Shiny Dragapult"].portrait = 32114
POKEMONS["Shiny Dragapult"].fastcallPortrait = 30901

POKEMONS["Shiny Wyrdeer"].portrait = 32115
POKEMONS["Shiny Wyrdeer"].fastcallPortrait = 30902

POKEMONS["Shiny Kleavor"].portrait = 32116
POKEMONS["Shiny Kleavor"].fastcallPortrait = 30903

POKEMONS["Shiny Ursaluna"].portrait = 32117
POKEMONS["Shiny Ursaluna"].fastcallPortrait = 30904

POKEMONS["Shiny Basculegion"].portrait = 32118
POKEMONS["Shiny Basculegion"].fastcallPortrait = 30905

POKEMONS["Shiny Sneasler"].portrait = 32119
POKEMONS["Shiny Sneasler"].fastcallPortrait = 30906

POKEMONS["Shiny Overqwil"].portrait = 32120
POKEMONS["Shiny Overqwil"].fastcallPortrait = 30907

POKEMONS["Shiny Sprigatito"].portrait = 32121
POKEMONS["Shiny Sprigatito"].fastcallPortrait = 30908

POKEMONS["Shiny Floragato"].portrait = 32122
POKEMONS["Shiny Floragato"].fastcallPortrait = 30909

POKEMONS["Shiny Meowscarada"].portrait = 32123
POKEMONS["Shiny Meowscarada"].fastcallPortrait = 30910

POKEMONS["Shiny Fuecoco"].portrait = 32124
POKEMONS["Shiny Fuecoco"].fastcallPortrait = 30911

POKEMONS["Shiny Crocalor"].portrait = 32125
POKEMONS["Shiny Crocalor"].fastcallPortrait = 30912

POKEMONS["Shiny Skeledirge"].portrait = 32126
POKEMONS["Shiny Skeledirge"].fastcallPortrait = 30913

POKEMONS["Shiny Quaxly"].portrait = 32127
POKEMONS["Shiny Quaxly"].fastcallPortrait = 30914

POKEMONS["Shiny Quaxwell"].portrait = 32128
POKEMONS["Shiny Quaxwell"].fastcallPortrait = 30915

POKEMONS["Shiny Quaquaval"].portrait = 32129
POKEMONS["Shiny Quaquaval"].fastcallPortrait = 30916

POKEMONS["Shiny Lechonk"].portrait = 32130
POKEMONS["Shiny Lechonk"].fastcallPortrait = 30917

POKEMONS["Shiny Oinkologne"].portrait = 32131
POKEMONS["Shiny Oinkologne"].fastcallPortrait = 30918

POKEMONS["Shiny Tarountula"].portrait = 32132
POKEMONS["Shiny Tarountula"].fastcallPortrait = 30919

POKEMONS["Shiny Spidops"].portrait = 32133
POKEMONS["Shiny Spidops"].fastcallPortrait = 30920

POKEMONS["Shiny Nymble"].portrait = 32134
POKEMONS["Shiny Nymble"].fastcallPortrait = 30921

POKEMONS["Shiny Lokix"].portrait = 32135
POKEMONS["Shiny Lokix"].fastcallPortrait = 30922

POKEMONS["Shiny Pawmi"].portrait = 32136
POKEMONS["Shiny Pawmi"].fastcallPortrait = 30923

POKEMONS["Shiny Pawmo"].portrait = 32137
POKEMONS["Shiny Pawmo"].fastcallPortrait = 30924

POKEMONS["Shiny Pawmot"].portrait = 32138
POKEMONS["Shiny Pawmot"].fastcallPortrait = 30925

POKEMONS["Shiny Tandemaus"].portrait = 32139
POKEMONS["Shiny Tandemaus"].fastcallPortrait = 30926

POKEMONS["Shiny Maushold"].portrait = 32140
POKEMONS["Shiny Maushold"].fastcallPortrait = 30927

POKEMONS["Shiny Fidough"].portrait = 32141
POKEMONS["Shiny Fidough"].fastcallPortrait = 30928

POKEMONS["Shiny Dachsbun"].portrait = 32142
POKEMONS["Shiny Dachsbun"].fastcallPortrait = 30929

POKEMONS["Shiny Smoliv"].portrait = 32143
POKEMONS["Shiny Smoliv"].fastcallPortrait = 30930

POKEMONS["Shiny Arboliva"].portrait = 32144
POKEMONS["Shiny Arboliva"].fastcallPortrait = 30931

POKEMONS["Shiny Nacli"].portrait = 32145
POKEMONS["Shiny Nacli"].fastcallPortrait = 30932

POKEMONS["Shiny Naclstack"].portrait = 32146
POKEMONS["Shiny Naclstack"].fastcallPortrait = 30933

POKEMONS["Shiny Garganacl"].portrait = 32147
POKEMONS["Shiny Garganacl"].fastcallPortrait = 30934

POKEMONS["Shiny Charcadet"].portrait = 32148
POKEMONS["Shiny Charcadet"].fastcallPortrait = 30935

POKEMONS["Shiny Armarouge"].portrait = 32149
POKEMONS["Shiny Armarouge"].fastcallPortrait = 30936

POKEMONS["Shiny Ceruledge"].portrait = 32150
POKEMONS["Shiny Ceruledge"].fastcallPortrait = 30937

POKEMONS["Shiny Tadbulb"].portrait = 32151
POKEMONS["Shiny Tadbulb"].fastcallPortrait = 30938

POKEMONS["Shiny Bellibolt"].portrait = 32152
POKEMONS["Shiny Bellibolt"].fastcallPortrait = 30939

POKEMONS["Shiny Wattrel"].portrait = 32153
POKEMONS["Shiny Wattrel"].fastcallPortrait = 30940

POKEMONS["Shiny Kilowattrel"].portrait = 32154
POKEMONS["Shiny Kilowattrel"].fastcallPortrait = 30941

POKEMONS["Shiny Bramblin"].portrait = 32155
POKEMONS["Shiny Bramblin"].fastcallPortrait = 30942

POKEMONS["Shiny Toedscool"].portrait = 32156
POKEMONS["Shiny Toedscool"].fastcallPortrait = 30943

POKEMONS["Shiny Capsakid"].portrait = 32157
POKEMONS["Shiny Capsakid"].fastcallPortrait = 30944

POKEMONS["Shiny Scovillain"].portrait = 32158
POKEMONS["Shiny Scovillain"].fastcallPortrait = 30945

POKEMONS["Shiny Rellor"].portrait = 32159
POKEMONS["Shiny Rellor"].fastcallPortrait = 30946

POKEMONS["Shiny Flittle"].portrait = 32160
POKEMONS["Shiny Flittle"].fastcallPortrait = 30947

POKEMONS["Shiny Tinkatink"].portrait = 32161
POKEMONS["Shiny Tinkatink"].fastcallPortrait = 30948

POKEMONS["Shiny Tinkatuff"].portrait = 32162
POKEMONS["Shiny Tinkatuff"].fastcallPortrait = 30949

POKEMONS["Shiny Tinkaton"].portrait = 32163
POKEMONS["Shiny Tinkaton"].fastcallPortrait = 30950

POKEMONS["Shiny Wiglett"].portrait = 32164
POKEMONS["Shiny Wiglett"].fastcallPortrait = 30951

POKEMONS["Shiny Wugtrio"].portrait = 32165
POKEMONS["Shiny Wugtrio"].fastcallPortrait = 30952

POKEMONS["Shiny Bombirdier"].portrait = 32166
POKEMONS["Shiny Bombirdier"].fastcallPortrait = 30953

POKEMONS["Shiny Finizen"].portrait = 32167
POKEMONS["Shiny Finizen"].fastcallPortrait = 30954

POKEMONS["Shiny Palafin"].portrait = 32168
POKEMONS["Shiny Palafin"].fastcallPortrait = 30955

POKEMONS["Shiny Varoom"].portrait = 32169
POKEMONS["Shiny Varoom"].fastcallPortrait = 30956

POKEMONS["Shiny Revavroom"].portrait = 32170
POKEMONS["Shiny Revavroom"].fastcallPortrait = 30957

POKEMONS["Shiny Cyclizar"].portrait = 32171
POKEMONS["Shiny Cyclizar"].fastcallPortrait = 30958

POKEMONS["Shiny Orthworm"].portrait = 32172
POKEMONS["Shiny Orthworm"].fastcallPortrait = 30959

POKEMONS["Shiny Glimmet"].portrait = 32173
POKEMONS["Shiny Glimmet"].fastcallPortrait = 30960

POKEMONS["Shiny Glimmora"].portrait = 32174
POKEMONS["Shiny Glimmora"].fastcallPortrait = 30961

POKEMONS["Shiny Greavard"].portrait = 32175
POKEMONS["Shiny Greavard"].fastcallPortrait = 30962

POKEMONS["Shiny Houndstone"].portrait = 32176
POKEMONS["Shiny Houndstone"].fastcallPortrait = 30963

POKEMONS["Shiny Cetoddle"].portrait = 32177
POKEMONS["Shiny Cetoddle"].fastcallPortrait = 30964

POKEMONS["Shiny Cetitan"].portrait = 32178
POKEMONS["Shiny Cetitan"].fastcallPortrait = 30965

POKEMONS["Shiny Veluza"].portrait = 32179
POKEMONS["Shiny Veluza"].fastcallPortrait = 30966

POKEMONS["Shiny Dondozo"].portrait = 32180
POKEMONS["Shiny Dondozo"].fastcallPortrait = 30967

POKEMONS["Shiny Tatsugiri"].portrait = 32181
POKEMONS["Shiny Tatsugiri"].fastcallPortrait = 30968

POKEMONS["Shiny Annihilape"].portrait = 32182
POKEMONS["Shiny Annihilape"].fastcallPortrait = 30969

POKEMONS["Shiny Clodsire"].portrait = 32183
POKEMONS["Shiny Clodsire"].fastcallPortrait = 30970

POKEMONS["Shiny Farigiraf"].portrait = 32184
POKEMONS["Shiny Farigiraf"].fastcallPortrait = 30971

POKEMONS["Shiny Dudunsparce"].portrait = 32185
POKEMONS["Shiny Dudunsparce"].fastcallPortrait = 30972

POKEMONS["Shiny Kingambit"].portrait = 32186
POKEMONS["Shiny Kingambit"].fastcallPortrait = 30973

POKEMONS["Shiny Great Tusk"].portrait = 32187
POKEMONS["Shiny Great Tusk"].fastcallPortrait = 30974

POKEMONS["Shiny Scream Tail"].portrait = 32188
POKEMONS["Shiny Scream Tail"].fastcallPortrait = 30975

POKEMONS["Shiny Flutter Mane"].portrait = 32189
POKEMONS["Shiny Flutter Mane"].fastcallPortrait = 30976

POKEMONS["Shiny Slither Wing"].portrait = 32190
POKEMONS["Shiny Slither Wing"].fastcallPortrait = 30977

POKEMONS["Shiny Sandy Shocks"].portrait = 32191
POKEMONS["Shiny Sandy Shocks"].fastcallPortrait = 30978

POKEMONS["Shiny Iron Bundle"].portrait = 32192
POKEMONS["Shiny Iron Bundle"].fastcallPortrait = 30979

POKEMONS["Shiny Iron Hands"].portrait = 32193
POKEMONS["Shiny Iron Hands"].fastcallPortrait = 30980

POKEMONS["Shiny Iron Moth"].portrait = 32194
POKEMONS["Shiny Iron Moth"].fastcallPortrait = 30981

POKEMONS["Shiny Iron Thorns"].portrait = 32195
POKEMONS["Shiny Iron Thorns"].fastcallPortrait = 30982

POKEMONS["Shiny Frigibax"].portrait = 32196
POKEMONS["Shiny Frigibax"].fastcallPortrait = 30983

POKEMONS["Shiny Arctibax"].portrait = 32197
POKEMONS["Shiny Arctibax"].fastcallPortrait = 30984

POKEMONS["Shiny Baxcalibur"].portrait = 32198
POKEMONS["Shiny Baxcalibur"].fastcallPortrait = 30985

POKEMONS["Shiny Gholdengo"].portrait = 32199
POKEMONS["Shiny Gholdengo"].fastcallPortrait = 30986

POKEMONS["Shiny Roaring Moon"].portrait = 32200
POKEMONS["Shiny Roaring Moon"].fastcallPortrait = 30987

POKEMONS["Shiny Iron Valiant"].portrait = 32201
POKEMONS["Shiny Iron Valiant"].fastcallPortrait = 30988

POKEMONS["Shiny Walking Wake"].portrait = 32202
POKEMONS["Shiny Walking Wake"].fastcallPortrait = 30989

POKEMONS["Shiny Iron Leaves"].portrait = 32203
POKEMONS["Shiny Iron Leaves"].fastcallPortrait = 30990

POKEMONS["Shiny Dipplin"].portrait = 32204
POKEMONS["Shiny Dipplin"].fastcallPortrait = 30991

POKEMONS["Shiny Poltchageist"].portrait = 32205
POKEMONS["Shiny Poltchageist"].fastcallPortrait = 30992

POKEMONS["Shiny Sinistcha"].portrait = 32206
POKEMONS["Shiny Sinistcha"].fastcallPortrait = 30993

POKEMONS["Shiny Archaludon"].portrait = 32207
POKEMONS["Shiny Archaludon"].fastcallPortrait = 30994

POKEMONS["Shiny Hydrapple"].portrait = 32208
POKEMONS["Shiny Hydrapple"].fastcallPortrait = 30995

for name, pokemon in pairs(POKEMONS) do
    if (pokemon.portrait == 0 and pokemon.fastcallPortrait == 0 and string.find(string.lower(name), "shiny")) then -- This shiny doenst exists yet
        POKEMONS[name] = nil
    end
end

for name, pokemon in pairs(POKEMONS) do
    if (pokemon.evolutions and #pokemon.evolutions > 0) then
        for k, v in pairs(pokemon.evolutions) do
            if (not POKEMONS[v.name]) then -- This shiny doenst exists yet
                pokemon.evolutions[k] = nil
            end
        end
    end
end

local POKEMON_NAME_BY_EGG_ID = {
    -- 1st Gen
    [13978] = "Bulbasaur",
    [13979] = "Charmander",
    [13980] = "Squirtle",
    [13981] = "Caterpie",
    [13982] = "Weedle",
    [13983] = "Pidgey",
    [13984] = "Rattata",
    [13985] = "Spearow",
    [13986] = "Ekans",
    [13987] = "Pichu",
    [13988] = "Sandshrew",
    [13989] = "Nidorana",
    [13990] = "Nidorano",
    [13991] = "Cleffa",
    [13992] = "Vulpix",
    [13993] = "Igglybuff",
    [13994] = "Zubat",
    [13995] = "Oddish",
    [13996] = "Paras",
    [13997] = "Venonat",
    [13998] = "Diglett",
    [13999] = "Meowth",
    [14000] = "Psyduck",
    [14001] = "Mankey",
    [14002] = "Growlithe",
    [14003] = "Poliwag",
    [14004] = "Abra",
    [14005] = "Machop",
    [14006] = "Bellsprout",
    [14007] = "Tentacool",
    [14008] = "Geodude",
    [14009] = "Ponyta",
    [14010] = "Slowpoke",
    [14011] = "Magnemite",
    [14012] = "Farfetchd",
    [14013] = "Doduo",
    [14014] = "Seel",
    [14015] = "Grimer",
    [14016] = "Shellder",
    [14017] = "Gastly",
    [14018] = "Onix",
    [14019] = "Drowzee",
    [14020] = "Krabby",
    [14021] = "Voltorb",
    [14022] = "Exeggcute",
    [14023] = "Cubone",
    [14024] = "Hitmonlee",
    [14025] = "Hitmonchan",
    [14026] = "Lickitung",
    [14027] = "Koffing",
    [14028] = "Rhyhorn",
    [14029] = "Chansey",
    [14030] = "Tangela",
    [14031] = "Kangaskhan",
    [14032] = "Horsea",
    [14033] = "Goldeen",
    [14034] = "Staryu",
    [14035] = "Mr. Mime",
    [14036] = "Scyther",
    [14037] = "Smoochum",
    [14038] = "Elekid",
    [14039] = "Magby",
    [14040] = "Pinsir",
    [14041] = "Tauros",
    [14042] = "Magikarp",
    [14043] = "Lapras",
    [14816] = "Ditto",
    [14044] = "Eevee",
    [14045] = "Porygon",
    [14364] = "Omanyte",
    [14365] = "Kabuto",
    [18765] = "Aerodactyl",
    [14046] = "Snorlax",
    [14047] = "Dratini",
    -- 2nd Gen
    [17741] = "Chikorita",
    [17742] = "Cyndaquil",
    [17743] = "Totodile",
    [17744] = "Sentret",
    [17745] = "Hoothoot",
    [17746] = "Ledyba",
    [17747] = "Spinarak",
    [17748] = "Chinchou",
    [17749] = "Togepi",
    [17750] = "Natu",
    [17751] = "Mareep",
    [17752] = "Azurill",
    [17753] = "Sudowoodo",
    [17754] = "Hoppip",
    [17755] = "Aipom",
    [17756] = "Sunkern",
    [17757] = "Yanma",
    [17758] = "Wooper",
    [17759] = "Murkrow",
    [17760] = "Misdreavus",
    [17761] = "Wynaut",
    [17762] = "Girafarig",
    [17763] = "Pineco",
    [17764] = "Dunsparce",
    [17765] = "Gligar",
    [17766] = "Snubbull",
    [17767] = "Qwilfish",
    [17768] = "Shuckle",
    [17769] = "Heracross",
    [17770] = "Sneasel",
    [17771] = "Teddiursa",
    [17772] = "Slugma",
    [17773] = "Swinub",
    [17774] = "Corsola",
    [17775] = "Remoraid",
    [17776] = "Delibird",
    [17777] = "Mantine",
    [17778] = "Skarmory",
    [17779] = "Houndour",
    [17780] = "Phanpy",
    [17781] = "Stantler",
    [17782] = "Smeargle",
    [17783] = "Tyrogue",
    [17784] = "Miltank",
    [17785] = "Larvitar",
    -- 3rd
    [28589] = "Treecko",
    [28536] = "Absol",
    [28537] = "Anorith",
    [28538] = "Aron",
    [28539] = "Bagon",
    [28540] = "Baltoy",
    [28541] = "Barboach",
    [28542] = "Beldum",
    [28543] = "Cacnea",
    [28544] = "Carvanha",
    [28545] = "Castform",
    [28546] = "Chimecho",
    [28547] = "Clamperl",
    [28548] = "Corphish",
    [28549] = "Duskull",
    [28550] = "Electrike",
    [28551] = "Feebas",
    [28552] = "Gulpin",
    [28553] = "Illumise",
    [28554] = "Lileep",
    [28555] = "Lotad",
    [28556] = "Lunatone",
    [28557] = "Luvdisc",
    [28558] = "Makuhita",
    [28559] = "Mawile",
    [28560] = "Meditite",
    [28561] = "Minun",
    [28562] = "Mudkip",
    [28563] = "Nincada",
    [28564] = "Nosepass",
    [28565] = "Numel",
    [28566] = "Plusle",
    [28567] = "Poochyena",
    [28568] = "Ralts",
    [28569] = "Relicanth",
    [28570] = "Roselia",
    [28571] = "Sableye",
    [28572] = "Seedot",
    [28573] = "Seviper",
    [28574] = "Shroomish",
    [28575] = "Shuppet",
    [28576] = "Skitty",
    [28577] = "Slakoth",
    [28578] = "Snorunt",
    [28579] = "Solrock",
    [28580] = "Spheal",
    [28581] = "Spinda",
    [28582] = "Spoink",
    [28583] = "Surskit",
    [28584] = "Swablu",
    [28585] = "Taillow",
    [28586] = "Torchic",
    [28587] = "Torkoal",
    [28588] = "Trapinch",
    [28599] = "Treecko",
    [28590] = "Tropius",
    [28591] = "Volbeat",
    [28592] = "Wailmer",
    [28593] = "Whismur",
    [28594] = "Wingull",
    [28595] = "Wurmple",
    [28596] = "Zangoose",
    [28597] = "Zigzagoon",
    [28598] = "Kecleon",
    [30938] = "Turtwig",
    [30939] = "Chimchar",
    [30940] = "Piplup",
    [30941] = "Starly",
    [30942] = "Bidoof",
    [30943] = "Kricketot",
    [30944] = "Shinx",
    [30945] = "Budew",
    [30946] = "Cranidos",
    [30947] = "Shieldon",
    [30948] = "Burmy",
    [30949] = "Combee",
    [30950] = "Pachirisu",
    [30951] = "Buizel",
    [30952] = "Cherubi",
    [30953] = "Shellos",
    [30954] = "Drifloon",
    [30955] = "Buneary",
    [30956] = "Glameow",
    [30957] = "Chingling",
    [30958] = "Stunky",
    [30959] = "Bronzor",
    [30960] = "Bonsly",
    [30961] = "Mime Jr.",
    [30962] = "Happiny",
    [30963] = "Chatot",
    [30964] = "Spiritomb",
    [30965] = "Gible",
    [30966] = "Munchlax",
    [30967] = "Riolu",
    [30968] = "Hippopotas",
    [30969] = "Skorupi",
    [30970] = "Croagunk",
    [30971] = "Carnivine",
    [30972] = "Finneon",
    [30973] = "Mantyke",
    [30974] = "Snover",
    [30975] = "Rotom",
    [34083] = "Snivy",
    [34084] = "Tepig",
    [34085] = "Oshawott",
    [34086] = "Patrat",
    [34087] = "Lillipup",
    [34088] = "Purrloin",
    [34089] = "Pansage",
    [34090] = "Pansear",
    [34091] = "Panpour",
    [34092] = "Munna",
    [34093] = "Pidove",
    [34094] = "Unfezant",
    [34095] = "Blitzle",
    [34096] = "Roggenrola",
    [34097] = "Woobat",
    [34098] = "Drilbur",
    [34099] = "Audino",
    [34100] = "Timburr",
    [34101] = "Tympole",
    [34102] = "Throh",
    [34103] = "Sawk",
    [34104] = "Sewaddle",
    [34105] = "Venipede",
    [34106] = "Cottonee",
    [34107] = "Petilil",
    [34108] = "Basculin",
    [34109] = "Sandile",
    [34110] = "Darumaka",
    [34111] = "Maractus",
    [34112] = "Dwebble",
    [34113] = "Scraggy",
    [34114] = "Sigilyph",
    [34115] = "Yamask",
    [34116] = "Tirtouga",
    [34117] = "Archen",
    [34118] = "Trubbish",
    [34119] = "Zorua",
    [34120] = "Minccino",
    [34121] = "Gothita",
    [34122] = "Solosis",
    [34123] = "Ducklett",
    [34124] = "Vanillite",
    [34125] = "Deerling",
    [34126] = "Emolga",
    [34127] = "Karrablast",
    [34128] = "Foongus",
    [34129] = "Frillish",
    [34130] = "Alomomola",
    [34131] = "Joltik",
    [34132] = "Ferroseed",
    [34133] = "Klink",
    [34134] = "Tynamo",
    [34135] = "Elgyem",
    [34136] = "Litwick",
    [34137] = "Axew",
    [34138] = "Cubchoo",
    [34139] = "Cryogonal",
    [34140] = "Shelmet",
    [34141] = "Stunfisk",
    [34142] = "Mienfoo",
    [34143] = "Druddigon",
    [34144] = "Golett",
    [34145] = "Pawniard",
    [34146] = "Bouffalant",
    [34147] = "Rufflet",
    [34148] = "Vullaby",
    [34149] = "Heatmor",
    [34150] = "Durant",
    [34151] = "Deino",
    [34152] = "Larvesta",
    [34153] = "Chespin",
    [34154] = "Fennekin",
    [34155] = "Froakie",
    [34156] = "Bunnelby",
    [34157] = "Fletchling",
    [34158] = "Scatterbug",
    [34159] = "Litleo",
    [34160] = "Flabebe",
    [34161] = "Skiddo",
    [34162] = "Pancham",
    [34163] = "Furfrou",
    [34164] = "Espurr",
    [34165] = "Honedge",
    [34166] = "Spritzee",
    [34167] = "Swirlix",
    [34168] = "Slurpuff",
    [34169] = "Inkay",
    [34170] = "Binacle",
    [34171] = "Skrelp",
    [34172] = "Clauncher",
    [34173] = "Helioptile",
    [34174] = "Tyrunt",
    [34175] = "Amaura",
    [34176] = "Hawlucha",
    [34177] = "Dedenne",
    [34178] = "Carbink",
    [34179] = "Goomy",
    [34180] = "Klefki",
    [34181] = "Phantump",
    [34182] = "Pumpkaboo",
    [34183] = "Bergmite",
    [34184] = "Noibat",
    [34185] = "Rowlet",
    [34186] = "Litten",
    [34187] = "Popplio",
    [34188] = "Pikipek",
    [34189] = "Yungoos",
    [34190] = "Grubbin",
    [34191] = "Crabrawler",
    [34192] = "Oricorio",
    [34193] = "Cutiefly",
    [34194] = "Rockruff",
    [34195] = "Wishiwashi",
    [34196] = "Mareanie",
    [34197] = "Mudbray",
    [34198] = "Dewpider",
    [34199] = "Fomantis",
    [34200] = "Morelull",
    [34201] = "Salandit",
    [34202] = "Stufful",
    [34203] = "Bounsweet",
    [34204] = "Comfey",
    [34205] = "Passimian",
    [34206] = "Wimpod",
    [34207] = "Sandygast",
    [34208] = "Pyukumuku",
    [34209] = "Minior",
    [34210] = "Komala",
    [34211] = "Turtonator",
    [34212] = "Togedemaru",
    [34213] = "Mimikyu",
    [34214] = "Bruxish",
    [34215] = "Drampa",
    [34216] = "Dhelmise",
    [34217] = "Jangmo-o",
    [34218] = "Nihilego",
    [34219] = "Buzzwole",
    [34220] = "Pheromosa",
    [34221] = "Xurkitree",
    [34222] = "Celesteela",
    [34223] = "Kartana",
    [34224] = "Guzzlord",
    [34225] = "Poipole",
    [34226] = "Stakataka",
    [34227] = "Blacephalon",
    [34228] = "Grookey",
    [34229] = "Scorbunny",
    [34230] = "Sobble",
    [34231] = "Skwovet",
    [34232] = "Rookidee",
    [34233] = "Blipbug",
    [34234] = "Nickit",
    [34235] = "Gossifleur",
    [34236] = "Wooloo",
    [34237] = "Chewtle",
    [34238] = "Yamper",
    [34239] = "Rolycoly",
    [34240] = "Applin",
    [34241] = "Flapple",
    [34242] = "Appletun",
    [34243] = "Silicobra",
    [34244] = "Cramorant",
    [34245] = "Arrokuda",
    [34246] = "Toxel",
    [34247] = "Sizzlipede",
    [34248] = "Clobbopus",
    [34249] = "Sinistea",
    [34250] = "Polteageist",
    [34251] = "Hatenna",
    [34252] = "Impidimp",
    [34253] = "Obstagoon",
    [34254] = "Perrserker",
    [34255] = "Cursola",
    [34256] = "Sirfetchd",
    [34257] = "Runerigus",
    [34258] = "Milcery",
    [34259] = "Alcremie",
    [34260] = "Pincurchin",
    [34261] = "Snom",
    [34262] = "Stonjourner",
    [34263] = "Eiscue",
    [34264] = "Indeedee",
    [34265] = "Morpeko",
    [34266] = "Cufant",
    [34267] = "Dracozolt",
    [34268] = "Arctozolt",
    [34269] = "Dracovish",
    [34270] = "Arctovish",
    [34271] = "Duraludon",
    [34272] = "Dreepy",
    [34273] = "Kleavor",
    [34274] = "Ursaluna",
    [34275] = "Sneasler",
    [34276] = "Overqwil",
    [34277] = "Sprigatito",
    [34278] = "Fuecoco",
    [34279] = "Quaxly",
    [34280] = "Lechonk",
    [34281] = "Tarountula",
    [34282] = "Nymble",
    [34283] = "Pawmi",
    [34284] = "Tandemaus",
    [34285] = "Fidough",
    [34286] = "Smoliv",
    [34287] = "Arboliva",
    [34288] = "Nacli",
    [34289] = "Charcadet",
    [34290] = "Armarouge",
    [34291] = "Ceruledge",
    [34292] = "Tadbulb",
    [34293] = "Wattrel",
    [34294] = "Bramblin",
    [34295] = "Toedscool",
    [34296] = "Capsakid",
    [34297] = "Rellor",
    [34298] = "Flittle",
    [34299] = "Tinkatink",
    [34300] = "Wiglett",
    [34301] = "Bombirdier",
    [34302] = "Finizen",
    [34303] = "Varoom",
    [34304] = "Cyclizar",
    [34305] = "Orthworm",
    [34306] = "Glimmet",
    [34307] = "Greavard",
    [34308] = "Cetoddle",
    [34309] = "Veluza",
    [34310] = "Dondozo",
    [34311] = "Tatsugiri",
    [34312] = "Clodsire",
    [34313] = "Great Tusk",
    [34314] = "Scream Tail",
    [34315] = "Flutter Mane",
    [34316] = "Slither Wing",
    [34317] = "Sandy Shocks",
    [34318] = "Iron Bundle",
    [34319] = "Iron Hands",
    [34320] = "Iron Moth",
    [34321] = "Iron Thorns",
    [34322] = "Frigibax",
    [34323] = "Gholdengo",
    [34324] = "Roaring Moon",
    [34325] = "Iron Valiant",
    [34326] = "Walking Wake",
    [34327] = "Iron Leaves",
    [34328] = "Dipplin",
    [34329] = "Poltchageist",
    [34330] = "Sinistcha",
    [34331] = "Archaludon",
}

local EVOLVE_FROM = {}
for name, pokemon in pairs(POKEMONS) do
    if (isPokemonName(name) and pokemon.evolutions) then -- Checking if its a Pokemon Name we skip versions of original Pokemons, like Ranger Club bosses, this affect the system, we can't allow
        for _, evolution in pairs(pokemon.evolutions) do
            EVOLVE_FROM[evolution.name] = name
        end
    end
end

-- Read-only access for the Discord bridge (/pokemon lookups). Callers must not modify the result.
function getPokemonDefinition(pokemonName)
    return POKEMONS[pokemonName]
end

function getPokemonPreEvolution(pokemonName)
    return EVOLVE_FROM[pokemonName]
end

-- Get
function getPokemonTypes(cid, pokemonName)
    if (cid) then
        local custom = getPokemonCustomType(cid)
        if (custom ~= EMPTY_STORAGE) then
            return { custom }
        end
    end

    if (not pokemonName) then
        pokemonName = getPokemonReferenceName(cid)
    end
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonTypes - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].pTypes
end

function getPokemonDexStorage(pokemonName)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonDexStorage - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].dexStorage
end

local function getPokemonBaseAtk(cid)
    local pokemonName = getPokemonReferenceName(cid)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonBaseAtk - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].atk
end

local function getPokemonBaseDef(cid)
    local pokemonName = getPokemonReferenceName(cid)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonBaseDef - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].def
end

local function getPokemonBaseSpAtk(cid)
    local pokemonName = getPokemonReferenceName(cid)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonBaseSpAtk - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].spAtk
end

local function getPokemonBaseSpDef(cid)
    local pokemonName = getPokemonReferenceName(cid)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonBaseSpDef - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].spDef
end

function getPokemonBaseEnergy(pokemonName)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonBaseEnergy - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].energy
end

function getPokemonCatchChance(pokemonName)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonCatchChance - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].chance
end

function getPokemonPortraitId(pokemonName)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonPortraitId - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].portrait
end

function getPokemonDexPortraitId(pokemonName)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonDexPortraitId - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].dexPortrait
end

function getPokemonFastcallPortraitId(pokemonName)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonFastcallPortraitId - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].fastcallPortrait
end

function getPokemonDescription(pokemonName)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonDescription - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].description
end

function getPokemonDefaultSkills(pokemonName)
    local pokemonSkills = {}
    for i = 1, #POKEMONS[pokemonName].skills, 2 do
        table.insert(pokemonSkills, POKEMONS[pokemonName].skills[i])
    end
    return pokemonSkills
end

function getPokemonSkills(pokemonName, ballUid)
    local pokemonSkills, tm1, tm2 = getPokemonDefaultSkills(pokemonName), getBallTm(ballUid, 1), getBallTm(ballUid, 2)
    -- A TM or egg move takes the place of the move in its slot. A slot chosen before the species' list
    -- changed can now be past its end (or 1, Tackle's): the move then goes after the last one instead of
    -- leaving a hole in the list, so it is never lost.
    local natural = #pokemonSkills
    local function place(slot, move)
        slot = tonumber(slot) or 0
        if (slot < 2 or slot > natural) then
            slot = #pokemonSkills + 1
        end
        pokemonSkills[slot] = move
    end
    if (tm1 ~= TM_IDS.NONE) then
        place(getBallTmSlot(ballUid, 1), getTmMove(tm1))
    end
    if (tm2 ~= TM_IDS.NONE) then
        place(getBallTmSlot(ballUid, 2), getTmMove(tm2))
    end

    local eggMoveSlot = getBallEggMoveSlot(ballUid)
    if (eggMoveSlot) then
        local eggMove = getBallEggMove(ballUid)
        if (eggMove) then
            place(eggMoveSlot, eggMove)
        end
    end

    for k, v in pairs(getBallSketchMoves(ballUid)) do
        pokemonSkills[k + 1] = v -- +1 to Skip the move Tackle
    end

    return pokemonSkills
end

function getPokemonCurrentMoves(cid)
    if (isPokemonTransformed(cid)) then
        return getPokemonDefaultSkills(getPokemonCurrentTransformation(cid))
    end

    if (isPokemonWild(cid)) then
        return getPokemonDefaultSkills(getCreatureName(cid))
    end

    local master = getCreatureMaster(cid)
    if (isPlayer(master)) then
        local ball = getPlayerBall(cid)
        if (isItem(ball)) then
            return getPokemonSkills(getCreatureName(cid), ball.uid)
        end
    end

    return getPokemonDefaultSkills(getCreatureName(cid))
end

function getPokemonSkillRequiredLevel(pokemonName, skillName)
    for i = 1, #POKEMONS[pokemonName].skills, 2 do
        if (POKEMONS[pokemonName].skills[i] == skillName) then
            return POKEMONS[pokemonName].skills[i + 1]
        end
    end
    --print("ERROR: getPokemonSkillRequiredLevel -> skillName cannot be found in pokemon skill list, returning 0 to required level! Skill: " .. skillName)
    return 0
end

function getPokemonAbilities(pokemonName)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonAbilities - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].abilities
end

function getPokemonEvolutions(pokemonName)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonEvolutions - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].evolutions
end

function getPokemonEvolutionNeededStones(pokemonName)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonEvolutionNeededStones - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].evolutionStone
end

function getPokemonAtk(pokemon, pokemonLevel)
    return (getPokemonBaseAtk(pokemon) + getMonsterExtraSpAtk(pokemon)) * (pokemonLevel * 0.05)
            * getMonsterVarPokeStat(pokemon, MONSTER_POKE_STATS.ATTACK)
            * getMonsterIvEvStat(pokemon, MONSTER_POKE_STATS.ATTACK)
end

function getPokemonDef(pokemon, pokemonLevel)
    return ((getPokemonBaseDef(pokemon) + getMonsterExtraSpDef(pokemon)) * (pokemonLevel * 0.05))
            * getMonsterVarPokeStat(pokemon, MONSTER_POKE_STATS.DEFENSE)
            * getMonsterIvEvStat(pokemon, MONSTER_POKE_STATS.DEFENSE)
end

function getPokemonSpAtk(pokemon, pokemonLevel)
    return ((getPokemonBaseSpAtk(pokemon) + getMonsterExtraSpAtk(pokemon)) * (pokemonLevel * 0.05))
            * getMonsterVarPokeStat(pokemon, MONSTER_POKE_STATS.SPECIALATTACK)
            * getMonsterIvEvStat(pokemon, MONSTER_POKE_STATS.SPECIALATTACK)
end

function getPokemonSpDef(pokemon, pokemonLevel)
    return ((getPokemonBaseSpDef(pokemon) + getMonsterExtraSpDef(pokemon)) * (pokemonLevel * 0.05))
            * getMonsterVarPokeStat(pokemon, MONSTER_POKE_STATS.SPECIALDEFENSE)
            * getMonsterIvEvStat(pokemon, MONSTER_POKE_STATS.SPECIALDEFENSE)
end

function getPokemonBaseHealth(pokemonName)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonBaseHealth - Unknown poke name.", pokemonName)
    end
    return getMonsterInfo(pokemonName).health + 300
end

function getPokemonEggGroups(pokemonName)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonEggGroups - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].eggGroup
end

function getPokemonEggId(pokemonName)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonEggId - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].eggId
end

function getPokemonNameByEggId(eggId)
    return POKEMON_NAME_BY_EGG_ID[eggId]
end

function getPokemonEggGenerationChance(pokemonName)
    return POKEMONS[pokemonName].eggChance or 10 -- default is 20%
end

function getPokemonCatchStorage(pokemonName)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonCatchStorage - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].catchStorage
end

function getPokemonSpecialAbilities(pokemonName)
    if (not POKEMONS[pokemonName]) then
        log(LOG_TYPES.ERROR, "getPokemonSpecialAbilities - Unknown poke name.", pokemonName)
    end
    return POKEMONS[pokemonName].specialAbilities or {}
end

function getPokemonRandomSpecialAbility(pokemonName)
    local abilities = getPokemonSpecialAbilities(pokemonName)
    if (#abilities > 0) then
        return table.random(abilities)
    end
    return POKEMON_SPECIAL_ABILITY_IDS.NONE
end

function getPokemonPrice(pokemonName)
    return POKEMONS[pokemonName].price or math.floor(((POKEMONS[pokemonName].chance * 8) *
            (string.find(string.lower(pokemonName), "shiny") and 2 or 1)) * 1.25)
end

function getPokemonPriorEvolution(pokemonName)
    return EVOLVE_FROM[pokemonName]
end

function getPokemonBlockTransform(pokemonName)
    return POKEMONS[pokemonName].blockTransform or false
end

function getPokemonEvolveLevel(pokemonName)
    local prior = getPokemonPriorEvolution(pokemonName)
    if (prior) then
        for _, evo in pairs(getPokemonEvolutions(prior)) do
            if (evo.name == pokemonName) then
                return evo.requiredLevel
            end
        end
    end

    return 0
end

function getPokemonFamiliesString(pokemonName)
    return POKEMONS[pokemonName].familiesString
end

-- the species' family in evolution order (Gastly, Haunter, Gengar)
function getPokemonFamilies(pokemonName)
    return POKEMONS[pokemonName] and POKEMONS[pokemonName].families or {}
end

function getPokemonEggMoves(pokemonName)
    return POKEMONS[pokemonName].eggMoves and POKEMONS[pokemonName].eggMoves or {}
end

function getPokemonAllowedBall(pokemonName)
    return POKEMONS[pokemonName].allowedBall
end

function getPokemonIgnoreBallCounter(pokemonName)
    return POKEMONS[pokemonName].ignoreBallCounter
end

-- Is
-- Others
function havePokemonEvolution(pokemonName)
    return #POKEMONS[pokemonName].evolutions > 0
end

function canPokemonBreed(pokemonFemale, pokemonMale)
    if (#getPokemonEggGroups(pokemonFemale) == 0 or #getPokemonEggGroups(pokemonMale) == 0) then
        return false

    elseif (pokemonFemale == "Ditto") then
        if (pokemonMale == "Ditto") then
            return false
        end
        return true

    elseif (pokemonMale == "Ditto") then
        return true

    else
        for i = 1, #POKEMONS[pokemonFemale].eggGroup do
            for j = 1, #POKEMONS[pokemonMale].eggGroup do
                if (POKEMONS[pokemonFemale].eggGroup[i] == POKEMONS[pokemonMale].eggGroup[j]) then
                    return true
                end
            end
        end
    end
    return false
end

function getPokemonTmLearnable(pokemonName, tmId)
    if (type(POKEMONS[pokemonName].learnableTms) == "boolean") then
        return POKEMONS[pokemonName].learnableTms
    end
    return getTmAllLearn(tmId) or table.find(POKEMONS[pokemonName].learnableTms, tmId)
end

function getPokemonLearnableTms(pokemonName)
    return POKEMONS[pokemonName].learnableTms
end

function getPokemonAbilityAvailable(cid, ability, pokemonName)
    return table.find(getPokemonAbilities(pokemonName and pokemonName or getPokemonReferenceName(cid)), ability)
end

for name, pokemon in pairs(POKEMONS) do
    if (not pokemon.families and getPokemonNumberByName(name)) then
        pokemon.families = {}
        pokemon.familiesString = {}

        -- prior
        local prior = getPokemonPriorEvolution(name)
        local priorList = {}
        local antiLoop = 0
        while (prior and antiLoop < 999) do
            priorList[#priorList + 1] = getPokemonNumberByName(prior)
            antiLoop = antiLoop + 1
            prior = getPokemonPriorEvolution(prior)
        end

        for i = #priorList, 1, -1 do -- This way we always will have the right order evo1, evo2, evo3, etc.
            local prior = priorList[i]
            pokemon.families[#pokemon.families + 1] = getPokemonNameByNumber(prior)
            pokemon.familiesString[#pokemon.familiesString + 1] = prior
            pokemon.familiesString[#pokemon.familiesString + 1] = ","
        end

        -- self
        pokemon.families[#pokemon.families + 1] = name
        pokemon.familiesString[#pokemon.familiesString + 1] = getPokemonNumberByName(name)
        pokemon.familiesString[#pokemon.familiesString + 1] = ","

        -- evolutions
        local evolutionList = { pokemon.evolutions }
        while (#evolutionList > 0) do
            for _, evolution in pairs(evolutionList[1]) do
                pokemon.families[#pokemon.families + 1] = evolution.name
                pokemon.familiesString[#pokemon.familiesString + 1] = getPokemonNumberByName(evolution.name)
                pokemon.familiesString[#pokemon.familiesString + 1] = ","

                evolutionList[#evolutionList + 1] = getPokemonEvolutions(evolution.name)
            end

            table.remove(evolutionList, 1)
        end

        pokemon.familiesString[#pokemon.familiesString] = nil
        pokemon.familiesString = table.concat(pokemon.familiesString)
    end
end

--local BLOCKED_EM_LIST = { "Growl", "Assurance", "Super Fang", "Wild Charge", "Disarming Voice", "Moonblast", "Overheat", "Heat Wave", "Petal Blizzard", "Play Rough", "Secret Power", "U-turn", "Shadow Claw", "Mind Reader", "Circle Throw", "Miracle Eye", "Dazzling Gleam", "Bulk Up", "Heavy Slam", "Uproar", "Frost Breath", "Belch", "Icicle Spear", "Icicle Crash", "Smack Down", "Dragon Breath", "Magnet Rise", "Foresight", "Blaze Kick", "Sky Uppercut", "Low Sweep", "Knock Off", "Chip Away", "Facade", "Grass Knot", "Scald", "Draining Kiss", "Heart Stamp", "Focus Blast", "Sunny Day", "Foul Play", "Shell Smash", "Aqua Jet", "Sky Drop", "Freeze-Dry", "Dragon Rush", "Aura Sphere", "Psystrike", "Synchronoise", "Light Screen", "Mach Punch", "Fairy Wind", "Covet", "Water Sport", "Ingrain", "Flower Shield", "Heal Bell", "Encore", "Destiny Bond", "Bulldoze", "Arm Thrust", "Incinerate", "Mud Sport", "Octazooka", "Roar", "Sacred Fire", "Aeroblast", "Seed Bomb", "Reflect Type", "Psyshock", "Last Resort", "Brave Bird", "Astonish", "Sandstorm", "Struggle Bug", "Gastro Acid", "Endure", "Hidden Power", "Pluck" }
local BLOCKED_EM_LIST = {}
function doUpdatePokemonEggMovesList()
    -- Update first Forms
    for name, pokemon in pairs(POKEMONS) do
        if (pokemon.eggMoves and pokemon.families and not getPokemonPriorEvolution(name)) then
            --print(string.concat("Checking ", name, " egg moves..."))
            for i = #pokemon.eggMoves, 1, -1 do -- Backwards, so we can update the table while iterate it
                local move = pokemon.eggMoves[i]
                local remove = false

                if (not getPokemonSkillExists(move)) then
                    --print(string.concat(move, " doesn't exists on PokeVerse, removing from list."))
                    remove = true
                else
                    local makeHeal = getPokemonSkillMakeHeal(move)

                    for _, family in pairs(pokemon.families) do
                        if (table.find(getPokemonDefaultSkills(family), move)) then
                            remove = true

                        elseif (makeHeal) then
                            for _, evoMove in pairs(getPokemonDefaultSkills(family)) do
                                if (getPokemonSkillMakeHeal(evoMove)) then
                                    remove = true
                                    break
                                end
                            end
                        end
                    end
                end

                local tmId = getTmByMove(move)
                if (tmId and getTmUnique(tmId)) then
                    remove = true
                end

                if (not remove) then
                    remove = table.find(BLOCKED_EM_LIST, move)
                end

                if (remove) then
                    table.remove(pokemon.eggMoves, i)
                end
            end
        end
    end

    -- Update evolutions
    for name, pokemon in pairs(POKEMONS) do
        local prior = getPokemonPriorEvolution(name)
        while (prior) do
            local nextPrior = getPokemonPriorEvolution(prior)
            if (not nextPrior) then -- lowest prior
                pokemon.eggMoves = table.deepcopy(getPokemonEggMoves(prior))
            end

            prior = nextPrior
        end
    end
end

-- Remove Waterfall ability from Pokemon that doesnt have Surf
for name, pokemon in pairs(POKEMONS) do
    if (getPokemonNumberByName(name)) then
        local waterfall = table.find(pokemon.abilities, POKEMON_ABILITIES.WATERFALL)
        if (waterfall and not table.find(pokemon.abilities, POKEMON_ABILITIES.SURF)) then
            table.remove(pokemon.abilities, waterfall)
        end
    end
end

function doCheckPokemonSkills()
    for name, pokemon in pairs(POKEMONS) do
        for i = 1, #pokemon.skills, 2 do
            local move = pokemon.skills[i]
            if (not getPokemonSkillExists(move)) then
                print("Unknown Pokemon Move: " .. name .. " - " .. tostring(move))
            end
        end
    end
end

function doCheckPokemonEggMoves()
    for name, pokemon in pairs(POKEMONS) do
        if ((getPokemonGenerationByName(name) or 0) >= 3) then
            for i = 1, #pokemon.eggMoves do
                local move = pokemon.eggMoves[i]
                if (not getPokemonSkillExists(move)) then
                    print("Unknown Egg Move: " .. name .. " - " .. tostring(move))
                end
            end
        end
    end
end

--function doCheckPokemonSpecialAbilities()
--    for name, pokemon in pairs(POKEMONS) do
--        for i = 1, #pokemon.specialAbilities do
--            local specialAbility = pokemon.specialAbilities[i]
--            if (not getPokemonSpecialAbilityName(specialAbility)) then
--                print("Unknown Special Ability: " .. name .. " - " .. tostring(specialAbility))
--            end
--        end
--    end
--end