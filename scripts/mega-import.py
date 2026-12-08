#!/usr/bin/env python3
"""Adds Mega forms (docs/mega-art.md) to the server and the clients: the 23 picked on December 8, 2026.

    scripts/mega-import.py

Like the first 35 forms (scripts/art/mega_forms_art.py and the Mega commits), for each form in FORMS:
- the walk sheet: an outfit already in the client ("look:N", art from October that had no form) or
  PMDCollab SpriteCollab's Mystery Dungeon walk sprite of the form ("md:dex/form"), turned into the
  outfit layout at its own size (scripts/art/newgen_art.py);
- the shiny sheet (when the game has a shiny of the Pokemon): the normal one recoloured with the
  colours learned from the form's normal and shiny sprites;
- swap bar faces (normal and shiny, 4 bob frames), portrait items, the client's static portrait,
  Pokedex picture and box icon (<dex>-mega);
- the form in its Pokemon's config (megaOf, official types and Atk/Def/SpA/SpD from PokeAPI, the
  abilities the game has, HP and speed kept like every Mega here), and its monster files, which
  never spawn.
The Mega Stones are already items (config/megaItems.lua); a stone works once its form exists.
"""
import importlib.util
import io
import json
import os
import re
import subprocess
import sys
import xml.etree.ElementTree as ET

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts', 'art'))
import mega_forms_art as M  # noqa: E402
import newgen_art as N  # noqa: E402

spec = importlib.util.spec_from_file_location('gen4_import', os.path.join(ROOT, 'scripts', 'gen4-import.py'))
I = importlib.util.module_from_spec(spec)
spec.loader.exec_module(I)

# form: (base, PokeAPI name, dex, walk sheet)
FORMS = {
    'Mega Abomasnow': ('Abomasnow', 'abomasnow-mega', 460, 'look:2623'),
    'Mega Audino': ('Audino', 'audino-mega', 531, 'look:2624'),
    'Mega Dragonite': ('Dragonite', 'dragonite-mega', 149, 'look:2629'),
    'Mega Lucario': ('Lucario', 'lucario-mega', 448, 'look:2606'),
    'Mega Medicham': ('Medicham', 'medicham-mega', 308, 'look:2695'),
    'Mega Darkrai': ('Darkrai', 'darkrai-mega', 491, 'md:0491/0002'),
    'Mega Diancie': ('Diancie', 'diancie-mega', 719, 'md:0719/0001'),
    'Mega Dragalge': ('Dragalge', 'dragalge-mega', 691, 'md:0691/0001'),
    'Mega Drampa': ('Drampa', 'drampa-mega', 780, 'md:0780/0001'),
    'Mega Eelektross': ('Eelektross', 'eelektross-mega', 604, 'md:0604/0001'),
    'Mega Excadrill': ('Excadrill', 'excadrill-mega', 530, 'md:0530/0001'),
    'Mega Floette': ('Floette', 'floette-mega', 670, 'md:0670/0006'),
    'Mega Gallade': ('Gallade', 'gallade-mega', 475, 'md:0475/0001'),
    'Mega Hawlucha': ('Hawlucha', 'hawlucha-mega', 701, 'md:0701/0001'),
    'Mega Houndoom': ('Houndoom', 'houndoom-mega', 229, 'md:0229/0001'),
    'Mega Lopunny': ('Lopunny', 'lopunny-mega', 428, 'md:0428/0001'),
    'Mega Manectric': ('Manectric', 'manectric-mega', 310, 'md:0310/0001'),
    'Mega Scrafty': ('Scrafty', 'scrafty-mega', 560, 'md:0560/0001'),
    'Mega Skarmory': ('Skarmory', 'skarmory-mega', 227, 'md:0227/0001'),
    'Mega Tatsugiri': ('Tatsugiri', 'tatsugiri-curly-mega', 978, 'md:0978/0003'),
    'Mega Zeraora': ('Zeraora', 'zeraora-mega', 807, 'md:0807/0001'),
    'Mega Zygarde': ('Zygarde', 'zygarde-mega', 718, 'md:0718/0005'),
}
SERVER, CONFIG = I.SERVER, I.CONFIG
MONSTER = os.path.join(SERVER, 'monster')
CACHE = '/tmp/pv-megaimport'
POKEAPI = 'https://pokeapi.co/api/v2/pokemon/'


def fetch(url, name):
    path = os.path.join(CACHE, name)
    if not os.path.exists(path):
        r = subprocess.run(['curl', '-sfLA', 'Mozilla', '-o', path, url])
        if r.returncode:
            return None
    return path


def pokeapi(slug):
    path = fetch(POKEAPI + slug, slug + '.json')
    if not path:
        sys.exit('PokeAPI has no ' + slug)
    return json.load(open(path))


def sprite(data, key, slug):
    url = data['sprites'][key]
    path = url and fetch(url, '%s-%s.png' % (slug, key))
    return Image.open(path).convert('RGBA') if path else None


def md_sheet(ref):
    dex, form = ref.split('/')
    base = 'https://raw.githubusercontent.com/PMDCollab/SpriteCollab/master/sprite/%s/%s/' % (dex, form)
    xml = ET.parse(fetch(base + 'AnimData.xml', '%s-%s.xml' % (dex, form))).getroot()
    anims = {a.findtext('Name'): a for a in xml.iter('Anim')}
    walk = anims['Walk']
    while walk.findtext('CopyOf'):
        walk = anims[walk.findtext('CopyOf')]
    fw, fh = int(walk.findtext('FrameWidth')), int(walk.findtext('FrameHeight'))
    frames = len(walk.find('Durations'))
    sheet = Image.open(fetch(base + 'Walk-Anim.png', '%s-%s.png' % (dex, form))).convert('RGBA')
    cells = {d: [sheet.crop((f * fw, r * fh, (f + 1) * fw, (r + 1) * fh)) for f in range(frames)]
             for d, r in N.PMD_ROWS.items()}
    boxes = [c.getbbox() for cs in cells.values() for c in cs if c.getbbox()]
    x0, y0 = min(b[0] for b in boxes), min(b[1] for b in boxes)
    x1, y1 = max(b[2] for b in boxes), max(b[3] for b in boxes)
    w, h = x1 - x0, y1 - y0
    size = 32 * max(1, -(-max(w, h) // 32))
    out = Image.new('RGBA', (4 * size, frames * size), (0, 0, 0, 0))
    for col, d in enumerate('nesw'):
        for f, c in enumerate(cells[d]):
            out.alpha_composite(c.crop((x0, y0, x1, y1)), (col * size + (size - w) // 2, f * size + size - h))
    return out


def same_canvas(a, b):
    w, h = max(a.width, b.width), max(a.height, b.height)

    def pad(im):
        out = Image.new('RGBA', (w, h), (0, 0, 0, 0))
        out.alpha_composite(im, ((w - im.width) // 2, h - im.height))
        return out
    return pad(a), pad(b)


def look_of(path):
    return int(re.search(r'<look type="(\d+)"', open(path, encoding='latin-1').read()).group(1))


def abilities(data):
    out = []
    for a in data['abilities']:
        if a['is_hidden']:
            continue
        names = json.load(open(fetch(a['ability']['url'], 'ability-%s.json' % a['ability']['name'])))['names']
        k = re.sub(r'[^A-Z0-9]+', '_', I.P.english(names).upper()).strip('_')
        k = I.ABILITY_NAMES.get(k, k)
        if k in I.SPECIAL:
            out.append('POKEMON_SPECIAL_ABILITY_IDS.' + k)
    return out


def main():
    os.makedirs(CACHE, exist_ok=True)
    art = os.path.join(CACHE, 'art')
    for sub in ('normal', 'shiny', 'faces'):
        os.makedirs(os.path.join(art, sub), exist_ok=True)
    forms = []
    for form, (base, slug, dex, sheet) in FORMS.items():
        data = pokeapi(slug)
        file = I.file_name(form)
        art_name = file.replace(' ', '-')  # the outfit and item tools read names without spaces
        has_shiny = os.path.exists(os.path.join(MONSTER, 'Shiny', 'shiny %s.xml' % I.file_name(base)))
        normal_px, shiny_px = sprite(data, 'front_default', slug), sprite(data, 'front_shiny', slug)
        if sheet.startswith('look:'):
            look, walk = int(sheet[5:]), M.outfit_sheet(int(sheet[5:]))
        else:
            look, walk = None, md_sheet(sheet[3:])
            walk.save(os.path.join(art, 'normal', art_name + '.png'))
        rule = None
        if has_shiny:
            if not (normal_px and shiny_px):
                sys.exit('no shiny sprite for ' + form)
            rule = M.learned_rule(*same_canvas(normal_px, shiny_px))
            M.recolour(walk, rule).save(os.path.join(art, 'shiny', art_name + '.png'))
        icon = N.icon_of(base + ' mega', normal_px)
        ps = fetch('%s/regular/%s.png' % (M.POKESPRITE, slug), 'box-' + slug + '.png')
        if ps:
            icon = Image.open(ps).convert('RGBA')
        face = M.face(icon)
        for kind, still in (('normal', face),) + ((('shiny', M.recolour(face, rule)),) if rule else ()):
            for n, frame in enumerate(M.bob(still)):
                frame.save(os.path.join(art, 'faces', '%s-%s-%d.png' % (art_name, kind, n)))
        face.save(os.path.join(M.IMAGES, 'pokeicons', '%03d-mega.png' % dex))
        normal_px.save(os.path.join(M.IMAGES, 'staticPortraits', '%d-mega.png' % dex))
        gif = fetch('%s/ani/%s.gif' % (M.SHOWDOWN, slug.replace('-curly', '')), 'ani-' + slug + '.gif')
        (M.model_still(gif) if gif else normal_px).save(os.path.join(M.IMAGES, 'pictures', '%d-mega.png' % dex))
        stats = {s['stat']['name']: s['base_stat'] for s in data['stats']}
        forms.append({'form': form, 'base': base, 'file': file, 'art': art_name, 'look': look, 'shiny': has_shiny,
                      'types': [t['type']['name'] for t in sorted(data['types'], key=lambda t: t['slot'])],
                      'stats': stats, 'abilities': abilities(data)})
        print(form, 'look %s' % look if look else 'Mystery Dungeon', walk.size, 'shiny' if has_shiny else '')

    print('outfits...')
    new_normal = [f for f in forms if f['look'] is None]
    for f, look in zip(new_normal, I.outfits([os.path.join(art, 'normal', f['art'] + '.png') for f in new_normal])):
        f['look'] = look
    shinies = [f for f in forms if f['shiny']]
    for f, look in zip(shinies, I.outfits([os.path.join(art, 'shiny', f['art'] + '.png') for f in shinies])):
        f['shinyLook'] = look
    print('items...')
    faces = I.client_items(I.FACE, [os.path.join(art, 'faces', '%s-normal-%d.png' % (f['art'], n)) for f in forms for n in range(4)], 4)
    shiny_faces = I.client_items(I.FACE, [os.path.join(art, 'faces', '%s-shiny-%d.png' % (f['art'], n)) for f in shinies for n in range(4)], 4)
    otb = I.Otb()
    first = otb.last + 1
    for f, c in zip(forms, faces):
        f['face'], f['portrait'] = c, otb.add(I.S_PORTRAIT, c)
    for f, c in zip(shinies, shiny_faces):
        f['shinyFace'], f['shinyPortrait'] = c, otb.add(I.S_SHINY_PORTRAIT, c)
    otb.save()
    items = os.path.join(SERVER, 'items', 'items.xml')
    I.write(items, I.insert_before(I.read(items), r'^</items>', [
        '\t<!-- Mega forms of December 8, 2026 (scripts/mega-import.py): portraits -->',
        '\t<item fromid="%d" toid="%d" article="a" name="pokemon portrait">' % (first, otb.last),
        '\t\t<attribute key="slotType" value="legs" />', '\t</item>']))

    print('configs and monsters...')
    for f in forms:
        path, text = I.old_config(f['base'])
        e = I.nl(text)
        s, name = f['stats'], f['form']
        lines = ['', '-- Mega form (097-megaEvolution.lua): only while Mega Evolved, never wild or caught',
                 'POKEMON["%s"] = table.deepcopy(POKEMON["%s"])' % (name, f['base']),
                 'POKEMON["%s"].megaOf = "%s"' % (name, f['base']),
                 'POKEMON["%s"].pTypes = { %s }' % (name, ', '.join('ELEMENT_' + I.ELEMENTS.get(t, t.upper()) for t in f['types'])),
                 'POKEMON["%s"].atk = %d' % (name, s['attack']),
                 'POKEMON["%s"].def = %d' % (name, s['defense']),
                 'POKEMON["%s"].spAtk = %d' % (name, s['special-attack']),
                 'POKEMON["%s"].spDef = %d' % (name, s['special-defense'])]
        if f['abilities']:
            lines.append('POKEMON["%s"].specialAbilities = { %s }' % (name, ', '.join(f['abilities'])))
        lines += ['POKEMON["%s"].portrait = %d' % (name, f['portrait']),
                  'POKEMON["%s"].fastcallPortrait = %d' % (name, f['face']),
                  'POKEMON["%s"].blockTransform = true' % name]
        I.write(path, text.rstrip() + e + e.join(lines) + e)

        base_xml = open(os.path.join(MONSTER, 'Pokemons', I.file_name(f['base']) + '.xml'), encoding='latin-1').read()
        out = re.sub(r'<monster name="[^"]*" nameDescription="[^"]*"( shiny="[^"]*")?',
                     '<monster name="%s" nameDescription="a %s"%s' % (name, name, ' shiny="Shiny %s"' % name if f['shiny'] else ''),
                     base_xml, count=1)
        out = re.sub(r'(<look type=")\d+', r'\g<1>%d' % f['look'], out, count=1)
        out = re.sub(r'\s*<attack name="Berries"[^>]*/>', '', out)
        out = re.sub(r'<loot>.*?</loot>', '', out, flags=re.S)
        open(os.path.join(MONSTER, 'Mega', f['file'] + '.xml'), 'w', encoding='latin-1').write(out)
        if f['shiny']:
            shiny_xml = open(os.path.join(MONSTER, 'Shiny', 'shiny %s.xml' % I.file_name(f['base'])), encoding='latin-1').read()
            out = re.sub(r'<monster name="[^"]*" nameDescription="[^"]*" nickname="[^"]*"',
                         '<monster name="Shiny %s" nameDescription="a Shiny %s" nickname="%s"' % (name, name, name), shiny_xml, count=1)
            out = re.sub(r'(<look type=")\d+', r'\g<1>%d' % f['shinyLook'], out, count=1)
            out = re.sub(r'\s*<attack name="Berries"[^>]*/>', '', out)
            out = re.sub(r'<loot>.*?</loot>', '', out, flags=re.S)
            open(os.path.join(MONSTER, 'Mega', 'shiny %s.xml' % f['file']), 'w', encoding='latin-1').write(out)

    p = os.path.join(MONSTER, 'monsters.xml')
    lines = []
    for f in forms:
        lines.append('\t<monster name="%s" file="Mega/%s.xml"/>' % (f['form'], f['file']))
        if f['shiny']:
            lines.append('\t<monster name="Shiny %s" file="Mega/shiny %s.xml"/>' % (f['form'], f['file']))
    last = list(re.finditer(r'^\s*<monster name="[^"]*" file="Mega/[^"]*"/>.*$', I.read(p), re.M))[-1]
    s = I.read(p)
    e = I.nl(s)
    s = s[:last.end()] + e + e.join(lines) + s[last.end():]
    I.write(p, s)

    p = os.path.join(CONFIG, 'pokemon.lua')
    s = I.read(p)
    last = list(re.finditer(r'^POKEMONS\["Shiny (Mega|Primal) [^"]+"\]\.fastcallPortrait = \d+\r?$', s, re.M))[-1]
    e = I.nl(s)
    add = []
    for f in shinies:
        add += ['POKEMONS["Shiny %s"].portrait = %d' % (f['form'], f['shinyPortrait']),
                'POKEMONS["Shiny %s"].fastcallPortrait = %d' % (f['form'], f['shinyFace'])]
    I.write(p, s[:last.end()] + e + e.join(add) + s[last.end():])
    json.dump(forms, open(os.path.join(CACHE, 'report.json'), 'w'), indent=1)
    print('done: %d forms, server items %d-%d' % (len(forms), first, otb.last))


if __name__ == '__main__':
    main()
