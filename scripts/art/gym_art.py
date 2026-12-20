#!/usr/bin/env python3
"""The gyms' art, made from the PixelLab pictures in scripts/art/gym_sources/:

    scripts/art/gym_art.py

- the badges of Johto, Hoenn, Sinnoh and Unova (gym_sources/badge_<badge>.png, 32x32) and their grey "not earned yet" slots, written
  to /tmp/gym_badges/<badge>.png and <badge>-slot.png for scripts/dat-add-sprite-items.py, and
  over the badge case's images (data/images/pokeverse-ui/badges/<region>-<badge>[-slot].png);
- each leader's round portrait for the duel banner (game_gymbattle/images/leaders/<key>.png, 168x168),
  the PixelLab bust (gym_sources/leader_<key>.png) in a medallion of the gym type's colour like Kanto's;
- each leader's band (game_gymbattle/images/band_<key>.png, 880x184): Misty's band in the type's colour.
"""
import math
import os

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
SRC = os.path.join(HERE, 'gym_sources')
GYM = os.path.join(ROOT, 'core/client-redemption/pokeverse-modern/modules/game_gymbattle/images')
CASE = os.path.join(ROOT, 'core/client-redemption/pokeverse-modern/data/images/pokeverse-ui/badges')
OUT = '/tmp/gym_badges'

REGION_BADGES = [
    ('johto', ['zephyr', 'hive', 'plain', 'fog', 'storm', 'mineral', 'glacier', 'rising']),
    ('hoenn', ['stone', 'knuckle', 'dynamo', 'heat', 'balance', 'feather', 'mind', 'rain']),
    ('sinnoh', ['coal', 'forest', 'cobble', 'fen', 'relic', 'mine', 'icicle', 'beacon']),
    ('unova', ['basic', 'trio', 'toxic', 'lore', 'insect', 'bolt', 'quake', 'jet', 'freeze', 'legend', 'wave']),
]
BADGES = [b for _, bs in REGION_BADGES for b in bs]
LEADERS = {   # key: the type's colour
    'falkner': (110, 170, 225), 'bugsy': (140, 178, 48), 'whitney': (232, 120, 170), 'morty': (106, 76, 147),
    'chuck': (192, 96, 42), 'jasmine': (150, 162, 176), 'pryce': (110, 200, 225), 'clair': (74, 79, 192),
    'roxanne': (160, 130, 90), 'brawly': (192, 96, 42), 'wattson': (230, 190, 40), 'flannery': (225, 90, 50),
    'norman': (170, 160, 140), 'winona': (130, 170, 225), 'tateliza': (220, 100, 170), 'juan': (60, 120, 220),
    'roark': (160, 130, 90), 'gardenia': (110, 180, 70), 'maylene': (192, 96, 42), 'wake': (60, 120, 220),
    'fantina': (106, 76, 147), 'byron': (150, 162, 176), 'candice': (110, 200, 225), 'volkner': (230, 190, 40),
    'cheren': (170, 160, 140), 'cilan': (110, 180, 70), 'roxie': (160, 70, 170), 'lenora': (170, 160, 140),
    'burgh': (140, 178, 48), 'elesa': (230, 190, 40), 'clay': (190, 150, 80), 'skyla': (130, 170, 225),
    'brycen': (110, 200, 225), 'drayden': (74, 79, 192), 'marlon': (60, 120, 220),
}


def slot(im):
    """A badge's grey twin: its shape in light grey, the outline kept dark."""
    out = Image.new('RGBA', im.size, (0, 0, 0, 0))
    px, opx = im.load(), out.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a:
                lum = 0.3 * r + 0.59 * g + 0.11 * b
                v = int(lum) if lum < 60 else int(110 + lum * 0.55)
                opx[x, y] = (min(v, 235), min(v, 235), min(v + 4, 240), a)
    return out


def mix(c, t, f):
    return tuple(int(c[i] * (1 - f) + t[i] * f) for i in range(3))


def medallion(bust, colour):
    size, c = 168, 83.5
    out = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    px = out.load()
    light, dark = mix(colour, (255, 255, 255), 0.75), mix(colour, (0, 0, 0), 0.35)
    for y in range(size):
        for x in range(size):
            r = math.hypot(x - c, y - c)
            if r > 83.5:
                continue
            if r > 81:
                px[x, y] = light + (255,)
            elif r > 77:
                px[x, y] = colour + (255,)
            else:
                px[x, y] = mix(mix(colour, (255, 255, 255), 0.45), dark, (r / 77) ** 2 * 0.6) + (255,)
    bust = bust.convert('RGBA')
    mask = Image.new('L', (size, size), 0)
    mpx = mask.load()
    for y in range(size):
        for x in range(size):
            if math.hypot(x - c, y - c) <= 77:
                mpx[x, y] = 255
    clipped = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    clipped.paste(bust, (0, 0), bust)
    a = clipped.split()[3]
    clipped.putalpha(Image.composite(a, Image.new('L', (size, size), 0), mask))
    out.alpha_composite(clipped)
    return out


def band(base, colour):
    """Misty's band with its blue turned to colour (its white and grey kept)."""
    out = base.copy()
    px = out.load()
    ref = (40, 90, 160)
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = px[x, y]
            if not a:
                continue
            sat = max(r, g, b) - min(r, g, b)
            if sat < 40:
                continue
            k = (0.3 * r + 0.59 * g + 0.11 * b) / (0.3 * ref[0] + 0.59 * ref[1] + 0.11 * ref[2])
            nr, ng, nb = (min(255, int(v * k * 0.9)) for v in colour)
            f = min(1.0, (sat - 40) / 40.0)
            px[x, y] = (int(r + (nr - r) * f), int(g + (ng - g) * f), int(b + (nb - b) * f), a)
    return out


def main():
    os.makedirs(OUT, exist_ok=True)
    for region, names in REGION_BADGES:
        for name in names:
            im = Image.open(os.path.join(SRC, 'badge_%s.png' % name)).convert('RGBA')
            im.save(os.path.join(OUT, name + '.png'))
            slot(im).save(os.path.join(OUT, name + '-slot.png'))
            im.save(os.path.join(CASE, '%s-%s.png' % (region, name)))
            slot(im).save(os.path.join(CASE, '%s-%s-slot.png' % (region, name)))
    misty = Image.open(os.path.join(GYM, 'band_misty.png')).convert('RGBA')
    for key, colour in LEADERS.items():
        src = os.path.join(SRC, 'leader_%s.png' % key)
        if not os.path.exists(src):
            print('no portrait yet for', key)
            continue
        medallion(Image.open(src), colour).save(os.path.join(GYM, 'leaders', key + '.png'))
        band(misty, colour).save(os.path.join(GYM, 'band_%s.png' % key))
    print('badges in', OUT, '; portraits and bands in', os.path.relpath(GYM, ROOT))


if __name__ == '__main__':
    main()
