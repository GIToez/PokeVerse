#!/usr/bin/env python3
"""Adds the Pokemon after #493 (scripts/data/newgen-plan.json) to the server and the clients.

    scripts/newgen-import.py <art dir>

The art dir is scripts/art/newgen_art.py's output. Run once on a clean checkout, like
scripts/gen4-import.py, whose steps this follows: outfits and items in data.dat/data.spr and
items.otb/items.xml; config/pokemon/<name>.lua, the monsters, monsters.xml, the name and number
lists (a list per generation), evYields.lua, generateLoot.lua, shiny faces and eggs, the
legendary lists, the Pokepedia rare list, the client's gamelib/pokemon.lua and both clients'
Pokedex tiles and faces, and the new evolutions of the Pokemon we have (Eevee into Sylveon...).

Not every number after #493 is in the game: the ones with no walk sprite yet are gaps
(docs/missing-pokemon-sprites.md). POKEMON_NUMBER is the highest number; POKEMON_SPECIES counts
the ones the game has. The Pokedex tiles and faces of the new Pokemon are looked up by number
(NEWGEN_DEX_TILES / NEWGEN_FACES in the clients), since the gaps break the ranges.

Level-up moves are set afterwards by scripts/make-pokemon-moves.py.
"""
import importlib.util
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def load(path, name):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


I = load(os.path.join(ROOT, 'scripts', 'gen4-import.py'), 'gen4_import')
PLAN = os.path.join(ROOT, 'scripts', 'data', 'newgen-plan.json')
SERVER, LIB, CONFIG = I.SERVER, I.LIB, I.CONFIG
read, write, insert_after, insert_before, nl = I.read, I.write, I.insert_after, I.insert_before, I.nl
file_name, article = I.file_name, I.article

# TMs from every game the moves come from; all the evolution items in ITEMS are in the game now
I.GEN4_VERSION_GROUPS = ('black-white', 'black-2-white-2', 'x-y', 'omega-ruby-alpha-sapphire', 'sun-moon',
                         'ultra-sun-ultra-moon', 'sword-shield', 'scarlet-violet')
I.NEW_ITEMS = set()
DESCRIPTION_GAMES = ('ultra-sun', 'ultra-moon', 'sun', 'moon', 'omega-ruby', 'x', 'black-2', 'black',
                     'sword', 'shield', 'scarlet', 'violet')
GENERATIONS = ((5, 494, 649), (6, 650, 721), (7, 722, 809), (8, 810, 905), (9, 906, 1025))
GEN_LIST = {5: 'NORMAL_5TH', 6: 'NORMAL_6TH', 7: 'NORMAL_7TH', 8: 'NORMAL_8TH', 9: 'NORMAL_9TH'}
# hard to find: the Pokepedia's rare list
RARE = ['Deino', 'Zweilous', 'Hydreigon', 'Goomy', 'Sliggoo', 'Goodra', 'Jangmo-o', 'Hakamo-o', 'Kommo-o',
        'Dreepy', 'Drakloak', 'Dragapult', 'Frigibax', 'Arctibax', 'Baxcalibur', 'Larvesta', 'Volcarona',
        'Tirtouga', 'Carracosta', 'Archen', 'Archeops', 'Tyrunt', 'Tyrantrum', 'Amaura', 'Aurorus',
        'Zorua', 'Zoroark', 'Axew', 'Fraxure', 'Haxorus', 'Sylveon', 'Type Null', 'Silvally']


def description(s):
    entries = [e for e in I.species(s)['flavor_text_entries'] if e['language']['name'] == 'en']
    by_game = {e['version']['name']: e for e in entries}
    best = next((by_game[g] for g in DESCRIPTION_GAMES if g in by_game), entries[0])
    text = re.sub(r'\s+', ' ', best['flavor_text'].replace('\f', ' ')).strip()
    text = text.replace('POKéMON', 'POKEMON').replace('Pokémon', 'POKEMON').replace('é', 'e')
    text = text.replace('’', "'").replace('“', '"').replace('”', '"').replace('—', '-')
    text = text.encode('ascii', 'ignore').decode()
    return text.replace('"', '\\"')


I.description = description


def generation(number):
    return next(g for g, a, b in GENERATIONS if a <= number <= b)


def slug_of(p):
    """PokeAPI's name for the species (our names drop apostrophes and accents)."""
    return I.API.get('pokemon-species/%d' % p['number'])['name']


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    art = sys.argv[1]
    plan = json.load(open(PLAN))
    by_name = {p['name']: p for p in plan}
    slugs = {p['name']: slug_of(p) for p in plan}
    I.slug = lambda name: slugs.get(name) or re.sub(r'[^a-z0-9-]', '', name.lower().replace(' ', '-').replace('.', ''))
    shinies = [p for p in plan if not p['legendary']]
    eggs = [p for p in plan if not p['from'] and not p['legendary']]
    path = lambda *a: os.path.join(art, *a)

    print('outfits...')
    looks = dict(zip([p['number'] for p in plan], I.outfits([path('normal', '%d.png' % p['number']) for p in plan])))
    shiny_looks = dict(zip([p['number'] for p in shinies],
                           I.outfits([path('shiny', '%d.png' % p['number']) for p in shinies])))
    print('client items...')
    faces = I.client_items(I.FACE, [path('faces', '%d-normal-%d.png' % (p['number'], n)) for p in plan for n in range(4)], 4)
    shiny_faces = I.client_items(I.FACE, [path('faces', '%d-shiny-%d.png' % (p['number'], n)) for p in shinies for n in range(4)], 4)
    tiles = I.client_items(I.DEX_TILE, [path('dex', '%d.png' % p['number']) for p in plan])
    corpse_art = [path('corpse', '%d-normal.png' % p['number']) for p in plan]
    shiny_corpse_art = [path('corpse', '%d-shiny.png' % p['number']) for p in shinies]
    c_fresh, c_decayed = I.client_items(I.CORPSE, corpse_art), I.client_items(I.CORPSE_DECAYED, corpse_art)
    c_shiny_fresh, c_shiny_decayed = I.client_items(I.CORPSE, shiny_corpse_art), I.client_items(I.CORPSE_DECAYED, shiny_corpse_art)
    c_eggs = I.client_items(I.EGG, [path('egg', '%d.png' % p['number']) for p in eggs])
    c_dolls = I.client_items(I.DOLL, [path('doll', '%d.png' % p['number']) for p in plan])
    face_of = {p['number']: faces[i] for i, p in enumerate(plan)}
    tile_of = {p['number']: tiles[i] for i, p in enumerate(plan)}

    print('server items...')
    otb = I.Otb()
    first_portrait = otb.last + 1
    portrait = {p['number']: otb.add(I.S_PORTRAIT, c) for p, c in zip(plan, faces)}
    shiny_portrait = {p['number']: otb.add(I.S_SHINY_PORTRAIT, c) for p, c in zip(shinies, shiny_faces)}
    last_portrait = otb.last
    corpses, shiny_corpses = {}, {}
    for p, fresh, decayed in zip(plan, c_fresh, c_decayed):
        corpses[p['number']] = (otb.add(I.S_CORPSE, fresh), otb.add(I.S_CORPSE_DECAYED, decayed))
    for p, fresh, decayed in zip(shinies, c_shiny_fresh, c_shiny_decayed):
        shiny_corpses[p['number']] = (otb.add(I.S_SHINY_CORPSE, fresh), otb.add(I.S_SHINY_CORPSE_DECAYED, decayed))
    egg_items = {p['number']: otb.add(I.S_EGG, c) for p, c in zip(eggs, c_eggs)}
    dolls = {p['number']: otb.add(I.S_DOLL, c) for p, c in zip(plan, c_dolls)}
    otb.save()

    items_path = os.path.join(SERVER, 'items', 'items.xml')
    items_xml = read(items_path)
    item_names = {int(i): n for i, n in re.findall(r'<item id="(\d+)"[^>]*? name="([^"]*)"', items_xml)}
    xml = ['\t<!-- Gen 5 to 9 (scripts/newgen-import.py): portraits, corpses, eggs and dolls -->',
           '\t<item fromid="%d" toid="%d" article="a" name="pokemon portrait">' % (first_portrait, last_portrait),
           '\t\t<attribute key="slotType" value="legs" />', '\t</item>']

    def corpse_xml(ids, name):
        fresh, decayed = ids
        out = []
        for sid, duration, to in ((fresh, 20, decayed), (decayed, 40, 0)):
            out += ['\t<item id="%d" article="a" name="fainted %s">' % (sid, name),
                    '\t\t<attribute key="containerSize" value="10" />',
                    '\t\t<attribute key="duration" value="%d" />' % duration,
                    '\t\t<attribute key="corpseType" value="blood" />',
                    '\t\t<attribute key="decayTo" value="%d" />' % to, '\t</item>']
        return out

    data, old_evolutions = {}, []
    for p in plan:
        n, name = p['number'], p['name']
        root = I.slug(name)
        while I.species(root)['evolves_from_species']:
            root = I.species(root)['evolves_from_species']['name']
        root_name = next((q['name'] for q in plan if slugs[q['name']] == root), None)
        if p['legendary']:
            egg_id = 0
        elif root_name and root_name in by_name and by_name[root_name]['number'] in egg_items:
            egg_id = egg_items[by_name[root_name]['number']]
        elif not p['from'] and n in egg_items:
            egg_id = egg_items[n]
        else:
            old = I.P.english(I.species(root)['names'])
            try:
                egg_id = int(I.old_field(old, 'eggId') or 0)
            except KeyError:
                egg_id = 0
        evo, skipped = I.evolutions(p, by_name)
        data[n] = {'portrait': portrait[n], 'face': face_of[n], 'evolutions': evo, 'skipped': skipped,
                   'eggId': egg_id, 'stage': I.stage_of(p, by_name), 'sex': I.sex(I.slug(name))}
        if p['from'] and p['from'] not in by_name and p['evolve']:
            e = p['evolve']
            items = ', requiredItems = { %s }' % ', '.join('ITEMS.' + i for i in e['items']) if e['items'] else ''
            old_evolutions.append((p['from'], '{ name = "%s", requiredLevel = %d%s }' % (name, e['level'], items)))

    for p in plan:
        name = p['name']
        xml += corpse_xml(corpses[p['number']], name.lower())
        if p['number'] in shiny_corpses:
            xml += corpse_xml(shiny_corpses[p['number']], 'shiny ' + name.lower())
    for p in eggs:
        xml.append('\t<item id="%d" article="%s" name="%s egg" />' % (egg_items[p['number']], article(p['name']), p['name'].lower()))
    for p in plan:
        xml.append('\t<item id="%d" article="a" name="%s doll" sellprice="%d"/>'
                   % (dolls[p['number']], p['name'].lower(), data[p['number']]['stage'][3]))
    write(items_path, insert_before(items_xml, r'^</items>', xml))
    item_names.update({dolls[p['number']]: '%s doll' % p['name'].lower() for p in plan})

    print('configs and monsters...')
    loot_lua_entries, ev_lines = [], []
    for p in plan:
        n, name, d = p['number'], p['name'], data[p['number']]
        write(os.path.join(CONFIG, 'pokemon', file_name(name) + '.lua'), I.config_text(p, d))
        template = I.loot_template(p, by_name, item_names)
        xml_loot, lua_loot, from_name = I.new_loot(template, p, dolls[n], item_names)
        d['loot_from'] = from_name
        loot_lua_entries += ['    ["%s"] = {' % name] + lua_loot.splitlines() + ['    },']
        write(os.path.join(SERVER, 'monster', 'Pokemons', file_name(name) + '.xml'),
              I.monster_text(I.TEMPLATE_XML, name, p, d, looks[n], corpses[n][0], xml_loot))
        if n in shiny_looks:
            write(os.path.join(SERVER, 'monster', 'Shiny', 'shiny %s.xml' % file_name(name)),
                  I.monster_text(I.TEMPLATE_SHINY_XML, 'Shiny ' + name, p, d, shiny_looks[n], shiny_corpses[n][0], xml_loot))
        ev_lines.append('    ["%s"] = %s,' % (name, I.ev_yield(I.slug(name))))

    p_ = os.path.join(SERVER, 'monster', 'monsters.xml')
    s = read(p_)
    s = insert_after(s, r'<monster name="Arceus" file=', ['\t<monster name="%s" file="Pokemons/%s.xml"/>\t'
                                                          % (p['name'], file_name(p['name'])) for p in plan])
    s = insert_after(s, r'<monster name="Shiny Rotom" file=', ['\t<monster name="Shiny %s" file="Shiny/shiny %s.xml"/>\t'
                                                               % (p['name'], file_name(p['name'])) for p in shinies])
    write(p_, s)

    # names: a list per generation
    p_ = os.path.join(CONFIG, 'pokemonsNames.lua')
    s = read(p_)
    for g, var in GEN_LIST.items():
        names = ['    "%s",' % p['name'] for p in plan if generation(p['number']) == g]
        names[-1] = names[-1].rstrip(',')
        s = insert_before(s, r'^local SHINY = \{', ['local %s = {' % var] + names + ['}', ''])
    m = re.search(r'^local SHINY = \{.*?\n\}', s, re.S | re.M)
    body = m.group(0).rstrip('}').rstrip() + ',\n' + ''.join('    "Shiny %s",\n' % p['name'] for p in shinies).rstrip(',\n') + '\n}'
    s = s[:m.start()] + body + s[m.end():]
    lists = ', '.join(GEN_LIST.values())
    s = s.replace('table_concat(NORMAL_1ST, NORMAL_2ND, NORMAL_3RD, NORMAL_4TH, SHINY)',
                  'table_concat(NORMAL_1ST, NORMAL_2ND, NORMAL_3RD, NORMAL_4TH, %s, SHINY)' % lists)
    s = s.replace('table_concat(NORMAL_1ST, NORMAL_2ND, NORMAL_3RD, NORMAL_4TH)',
                  'table_concat(NORMAL_1ST, NORMAL_2ND, NORMAL_3RD, NORMAL_4TH, %s)' % lists)
    s = s.replace('local NORMAL_4TH_SETTED = table.set(NORMAL_4TH)\n', 'local NORMAL_4TH_SETTED = table.set(NORMAL_4TH)\n'
                  + ''.join('local %s_SETTED = table.set(%s)\n' % (v, v) for v in GEN_LIST.values()))
    s = s.replace('    elseif (NORMAL_4TH_SETTED[name]) then\n        return 4\n',
                  '    elseif (NORMAL_4TH_SETTED[name]) then\n        return 4\n'
                  + ''.join('    elseif (%s_SETTED[name]) then\n        return %d\n' % (v, g) for g, v in GEN_LIST.items()))
    assert 'NORMAL_9TH_SETTED[name]' in s
    write(p_, s)

    p_ = os.path.join(CONFIG, 'pokemonsNumbers.lua')
    s = read(p_)
    s = s.replace('POKEMON_NUMBER = 493', 'POKEMON_NUMBER = %d -- the highest number; some below it are not in the game yet'
                  % max(p['number'] for p in plan), 1)
    s = insert_after(s, r'^    \["Arceus"\] = 493,', ['    ["%s"] = %d,' % (p['name'], p['number']) for p in plan])
    s = insert_after(s, r'^    \["Shiny Rotom"\] = 479,', ['    ["Shiny %s"] = %d,' % (p['name'], p['number']) for p in shinies])
    s = insert_after(s, r'^    \[493\] = "Arceus",', ['    [%d] = "%s",' % (p['number'], p['name']) for p in plan])
    s = s.rstrip() + nl(s) + nl(s) + nl(s).join([
        '-- how many species the game has (POKEMON_NUMBER is the highest number)',
        'POKEMON_SPECIES = 0',
        'for number = 1, POKEMON_NUMBER do',
        '    if (pokemonNameByNumber[number]) then',
        '        POKEMON_SPECIES = POKEMON_SPECIES + 1',
        '    end',
        'end', ''])
    write(p_, s)

    p_ = os.path.join(CONFIG, 'evYields.lua')
    write(p_, insert_after(read(p_), r'^    \["Arceus"\] = ', ev_lines))

    p_ = os.path.join(LIB, 'tools', 'generateLoot.lua')
    s = read(p_)
    m = re.search(r'^    \["Arceus"\] = \{.*?^    \},\n', s, re.S | re.M)
    s = s[:m.end()] + '\n'.join(loot_lua_entries) + '\n' + s[m.end():]
    write(p_, s)

    p_ = os.path.join(CONFIG, 'pokemon.lua')
    s = read(p_)
    lines = []
    for i, p in enumerate(shinies):
        lines += ['POKEMONS["Shiny %s"].portrait = %d' % (p['name'], shiny_portrait[p['number']]),
                  'POKEMONS["Shiny %s"].fastcallPortrait = %d' % (p['name'], shiny_faces[i]), '']
    last_face = list(re.finditer(r'^POKEMONS\["Shiny [^"]+"\]\.fastcallPortrait = \d+\r?\n', s, re.M))[-1]
    s = s[:last_face.end()] + '\n' + '\n'.join(lines) + s[last_face.end():]
    m = re.search(r'^    \[28539\] = "Bagon",.*?\n(\})', s, re.S | re.M)
    before = s[:m.start(1)].rstrip()
    if not before.endswith(','):
        before += ','
    s = before + '\n' + ''.join('    [%d] = "%s",\n' % (egg_items[p['number']], p['name']) for p in eggs) + s[m.start(1):]
    write(p_, s)

    for old, evo in old_evolutions:
        path_, text = I.old_config(old)
        head = re.search(r'^POKEMON\["%s"\] = \{' % re.escape(old), text, re.M)
        e = nl(text)
        many = re.compile(r'^    evolutions = \{\r?\n(.*?)\r?\n    \},', re.M | re.S).search(text, head.end())
        one = re.compile(r'^    evolutions = \{(.*)\},\r?$', re.M).search(text, head.end())
        if many and (not one or many.start() <= one.start()):
            m = many
            new = '    evolutions = {' + e + m.group(1).rstrip() + ',' + e + '        ' + evo + e + '    },'
        else:
            m = one
            inner = m.group(1).strip()
            new = '    evolutions = { %s },' % (inner + ', ' + evo if inner else evo)
            new += '\r' if m.group(0).endswith('\r') else ''
        write(path_, text[:m.start()] + new + text[m.end():])

    legendaries = [p['name'] for p in plan if p['legendary']]
    quoted = ', '.join('"%s"' % x for x in legendaries)
    for rel in ('056-discordBridge.lua', '027-citizens.lua'):
        p_ = os.path.join(LIB, 'systems', rel)
        s = read(p_)
        s = s.replace('"Darkrai", "Shaymin", "Arceus"', '"Darkrai", "Shaymin", "Arceus",\n        %s' % quoted, 1)
        assert legendaries[-1] in s, rel
        write(p_, s)
    p_ = os.path.join(LIB, 'systems', '069-pokepedia.lua')
    s = read(p_)
    rare = [x for x in RARE if x in by_name]
    s = s.replace('"Magmortar", "Rhyperior" }) do', '"Magmortar", "Rhyperior", %s }) do' % ', '.join('"%s"' % x for x in rare), 1)
    assert '"%s"' % rare[-1] in s
    write(p_, s)

    print('client...')
    p_ = os.path.join(ROOT, 'core', 'client-legacy', 'modules', 'gamelib', 'pokemon.lua')
    s = read(p_)
    s = insert_after(s, r'^POKEMON\[#POKEMON \+ 1\] = \{name = "Arceus"',
                     ['POKEMON[#POKEMON + 1] = {name = "%s", iconItemId = %d}' % (p['name'], face_of[p['number']]) for p in plan])
    s = insert_after(s, r'^    \["Arceus"\] = 493,', ['    ["%s"] = %d,' % (p['name'], p['number']) for p in plan])
    s = insert_after(s, r'^    \[493\] = "Arceus",', ['    [%d] = "%s",' % (p['number'], p['name']) for p in plan])
    s = insert_after(s, r'^POKEMON\[#POKEMON \+ 1\] = \{name = "Shiny Rotom"',
                     ['POKEMON[#POKEMON + 1] = {name = "Shiny %s", iconItemId = %d}' % (p['name'], shiny_faces[i])
                      for i, p in enumerate(shinies)])
    s = insert_after(s, r'^    \["Shiny Rotom"\] = 479,', ['    ["Shiny %s"] = %d,' % (p['name'], p['number']) for p in shinies])
    # the Pokedex tiles and faces of the Pokemon after #493, by number
    table = lambda var, ids: ['%s = {' % var] + ['    [%d] = %d,' % (p['number'], ids[p['number']]) for p in plan] + ['}', '']
    s = insert_before(s, r'^local POKEMON_BY_ICON_ITEM_ID = \{\}',
                      ['-- Pokedex tiles and faces of the Pokemon after #493 by number (scripts/newgen-import.py);',
                       '-- the numbers missing here are not in the game yet'] +
                      table('NEWGEN_DEX_TILES', tile_of) + table('NEWGEN_FACES', face_of))
    write(p_, s)
    I.run(os.path.join(ROOT, 'scripts', 'make-cry-voices.py'))

    report = {p['name']: {k: v for k, v in {
        'number': p['number'], 'look': looks[p['number']], 'shinyLook': shiny_looks.get(p['number']),
        'face': face_of[p['number']], 'dexTile': tile_of[p['number']],
        'levels': data[p['number']]['stage'][1:3], 'loot': data[p['number']]['loot_from'],
        'skipped': data[p['number']]['skipped'] or None,
    }.items() if v is not None} for p in plan}
    json.dump(report, open(os.path.join(art, 'import-report.json'), 'w'), indent=1)
    print('old evolutions:', old_evolutions)
    print('done: %d Pokemon, outfits %d-%d, server items %d-%d' % (len(plan), min(looks.values()),
          max(list(shiny_looks.values()) + list(looks.values())), first_portrait, otb.last))


if __name__ == '__main__':
    main()
