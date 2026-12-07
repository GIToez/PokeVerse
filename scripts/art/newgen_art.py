#!/usr/bin/env python3
"""Art for the Pokemon after #493 (scripts/data/newgen-plan.json), drawn in by scripts/newgen-import.py.

    scripts/art/newgen_art.py <pack sheet dir> <out dir> [dex number ...]

Like scripts/art/gen4_art.py, with the walk sheet from scripts/data/newgen-sprites.json:
- "pack": the 6500 pack sheet, <pack sheet dir>/<dex>.png, in dat-set-outfit.py's layout (square
  frames). Kyurem and Overqwil are the pack's sheets recoloured to their official colours.
- "mystery-dungeon": PMDCollab SpriteCollab's Walk-Anim.png, at its own size (not scaled), turned
  into the same layout: north, east, south and west across, its walk frames down, in the smallest
  square of whole tiles it fits, standing on the bottom.
For each Pokemon this writes into <out>: normal/<dex>.png and shiny/<dex>.png (the shiny one
recoloured with the colours learned from Showdown's normal and shiny sprites),
faces/<dex>-<normal|shiny>-N.png (PAdventures face for #494-718, else the box icon's head),
dex/<dex>.png, corpse/<dex>-<normal|shiny>.png, egg/<dex>.png (first forms) and doll/<dex>.png;
and into the clients the portrait, Pokedex picture, box icon and cry. Gen 9 has no box icons in
pokesprite and some have no animated model: the Showdown sprite stands in for both.
"""
import json
import os
import re
import subprocess
import sys
import xml.etree.ElementTree as ET

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import gen4_art as G  # noqa: E402
import mega_forms_art as M  # noqa: E402

ROOT = M.ROOT
PLAN = os.path.join(ROOT, 'scripts', 'data', 'newgen-plan.json')
SPRITES = os.path.join(ROOT, 'scripts', 'data', 'newgen-sprites.json')
PMD = 'https://raw.githubusercontent.com/PMDCollab/SpriteCollab/master/sprite/%04d/%s'
POKEAPI_SPRITE = 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/%s%d.png'
# PMD's 8 rows: south, south-east, east, north-east, north, north-west, west, south-west
PMD_ROWS = {'n': 4, 'e': 2, 's': 0, 'w': 6}


def fetch(url, name):
    """M.fetch, or None when the file isn't there."""
    path = os.path.join(M.CACHE, name)
    if os.path.exists(path):
        return path
    r = subprocess.run(['curl', '-sfA', 'Mozilla', '-o', path, url])
    return path if r.returncode == 0 and os.path.getsize(path) else None


def walk_anim(dex):
    xml = ET.parse(fetch(PMD % (dex, 'AnimData.xml'), 'pmd-%d.xml' % dex)).getroot()
    anims = {a.findtext('Name'): a for a in xml.iter('Anim')}
    walk = anims['Walk']
    while walk.findtext('CopyOf'):
        walk = anims[walk.findtext('CopyOf')]
    fw, fh = int(walk.findtext('FrameWidth')), int(walk.findtext('FrameHeight'))
    frames = len(walk.find('Durations'))
    return Image.open(fetch(PMD % (dex, 'Walk-Anim.png'), 'pmd-walk-%d.png' % dex)).convert('RGBA'), fw, fh, frames


def md_sheet(dex):
    sheet, fw, fh, frames = walk_anim(dex)
    cells = {d: [sheet.crop((f * fw, r * fh, (f + 1) * fw, (r + 1) * fh)) for f in range(frames)]
             for d, r in PMD_ROWS.items()}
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


def icon_of(name, normal):
    """pokesprite's box icon, or the Showdown sprite made small."""
    ps = G.pokesprite(name)
    path = fetch('%s/regular/%s.png' % (M.POKESPRITE, ps), 'box-regular-%s.png' % ps)
    if path:
        return Image.open(path).convert('RGBA')
    im = normal.crop(normal.getbbox())
    k = 30 / max(im.size)
    im = im.resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.BOX)
    px = np.array(im)
    px[..., 3] = np.where(px[..., 3] >= 128, 255, 0)
    out = Image.new('RGBA', (40, 30), (0, 0, 0, 0))
    out.alpha_composite(Image.fromarray(px), ((40 - im.width) // 2, 30 - im.height))
    return out


def showdown_sprite(name, dex, shiny):
    sd = G.showdown(name)
    folder = 'gen5-shiny' if shiny else 'gen5'
    path = fetch('%s/%s/%s.png' % (M.SHOWDOWN, folder, sd), '%s-%s.png' % (folder, sd))
    if not path:
        path = fetch(POKEAPI_SPRITE % ('shiny/' if shiny else '', dex), 'pokeapi-%s%d.png' % ('shiny-' if shiny else '', dex))
    return Image.open(path).convert('RGBA')


def _paste(canvas, im, at):
    canvas.alpha_composite(im, at)
    return canvas


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    packs, out = sys.argv[1:3]
    only = {int(a) for a in sys.argv[3:]}
    os.makedirs(M.CACHE, exist_ok=True)
    for sub in ('normal', 'shiny', 'faces', 'dex', 'corpse', 'egg', 'doll'):
        os.makedirs(os.path.join(out, sub), exist_ok=True)
    for d in G.SOUNDS:
        os.makedirs(d, exist_ok=True)
    plan = json.load(open(PLAN))
    sources = json.load(open(SPRITES))
    faces = G.face_items()
    parts = G.tile_parts()
    egg_template = G.client_item(G.EGG)
    for p in plan:
        dex, name = p['number'], p['name']
        if only and dex not in only:
            continue
        sd = G.showdown(name)
        normal = showdown_sprite(name, dex, False)
        shiny = showdown_sprite(name, dex, True)
        if normal.size != shiny.size:  # a few Showdown sprites differ by a row: same canvas, bottom centred
            w, h = max(normal.width, shiny.width), max(normal.height, shiny.height)
            pad = lambda im: _paste(Image.new('RGBA', (w, h), (0, 0, 0, 0)), im, ((w - im.width) // 2, h - im.height))
            normal, shiny = pad(normal), pad(shiny)
        rule = M.learned_rule(normal, shiny)
        if sources[str(dex)]['source'] == 'pack':
            sheet = Image.open(os.path.join(packs, '%d.png' % dex)).convert('RGBA')
        else:
            sheet = md_sheet(dex)
        sheet.save(os.path.join(out, 'normal', '%d.png' % dex))
        shiny_sheet = M.recolour(sheet, rule)
        shiny_sheet.save(os.path.join(out, 'shiny', '%d.png' % dex))
        icon = icon_of(name, normal)
        if dex in faces:
            face = Image.open(M.fetch(G.PADV % faces[dex], 'padv-%d.png' % faces[dex])).convert('RGBA')
        else:
            face = M.face(icon)
        for kind, still in (('normal', face), ('shiny', M.recolour(face, rule))):
            for n, frame in enumerate(M.bob(still)):
                frame.save(os.path.join(out, 'faces', '%d-%s-%d.png' % (dex, kind, n)))
        G.dex_tile(face, parts).save(os.path.join(out, 'dex', '%d.png' % dex))
        G.corpse(sheet).save(os.path.join(out, 'corpse', '%d-normal.png' % dex))
        G.corpse(shiny_sheet).save(os.path.join(out, 'corpse', '%d-shiny.png' % dex))
        if not p['from']:
            G.egg(G.main_colours(normal), egg_template).save(os.path.join(out, 'egg', '%d.png' % dex))
        G.doll(icon).save(os.path.join(out, 'doll', '%d.png' % dex))
        M.face(icon).save(os.path.join(M.IMAGES, 'pokeicons', '%03d.png' % dex))
        normal.save(os.path.join(M.IMAGES, 'staticPortraits', '%d.png' % dex))
        gif = fetch('%s/ani/%s.gif' % (M.SHOWDOWN, sd), 'ani-%s.gif' % sd)
        (M.model_still(gif) if gif else M.model_still(os.path.join(M.IMAGES, 'staticPortraits', '%d.png' % dex))) \
            .save(os.path.join(M.IMAGES, 'pictures', '%d.png' % dex))
        mp3 = fetch(G.CRY % sd, 'cry-%s.mp3' % sd)
        if mp3:
            first = os.path.join(G.SOUNDS[0], '%d.ogg' % dex)
            subprocess.run(['ffmpeg', '-loglevel', 'error', '-y', '-i', mp3, '-ar', '44100', '-ac', '2',
                            '-c:a', 'libvorbis', '-q:a', '4', first], check=True)
            for d in G.SOUNDS[1:]:
                if not os.path.exists(os.path.join(d, '%d.ogg' % dex)):
                    with open(first, 'rb') as src, open(os.path.join(d, '%d.ogg' % dex), 'wb') as dst:
                        dst.write(src.read())
        else:
            print('no cry:', name)
        print(dex, name, sources[str(dex)]['source'], sheet.size)


if __name__ == '__main__':
    main()
