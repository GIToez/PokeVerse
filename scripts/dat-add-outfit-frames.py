#!/usr/bin/env python3
"""Adds drawn outfits to the PokeVerse data.dat and data.spr, from one PNG per frame.

    scripts/dat-add-outfit-frames.py <folder>/<name> [<folder>/<name> ...]

Each outfit is twelve 64x64 PNGs, <folder>/<name>_<i>.png with i = step * 4 + direction (directions
north, east, south, west; step 0 standing, 1 and 2 the walk), drawn like the player outfits: the
figure on the canvas's bottom right, leaning as the game draws people. The outfit gets the player
outfits' layout (8,8 displacement, the colour-mask layer) with an empty mask, so it shows as drawn
whatever colours a creature is given. It goes after the last outfit; the look ids it got are printed.
The sprites go on ids no thing uses (data.spr grows only past them).

The team outfits made this way are in scripts/art/outfits/ (e.g. team-magma/male, team-magma/female).
"""
import importlib.util
import itertools
import os
import struct
import sys

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts', 'art'))
sys.path.insert(0, os.path.join(ROOT, 'scripts', 'mapper'))


def load(name):
    spec = importlib.util.spec_from_file_location(name.replace('-', '_'), os.path.join(ROOT, 'scripts', name + '.py'))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


dat_tool, footprints, set_outfit = load('dat-add-items'), load('add-footprints'), load('dat-set-outfit')
DAT = set_outfit.DAT
DISPLACEMENT = 0x19   # the player outfits' offset attribute: drawn 8 px up and left of the tile
STEPS, DIRS, N = 3, 4, 2


def frames(prefix):
    out = {}
    for i in range(STEPS * DIRS):
        img = np.array(Image.open('%s_%d.png' % (prefix, i)).convert('RGBA'))
        if img.shape[:2] != (64, 64):
            sys.exit('%s_%d.png: expected 64x64, got %dx%d' % (prefix, i, img.shape[1], img.shape[0]))
        out[i] = img
    return out


def main():
    prefixes = sys.argv[1:]
    if not prefixes:
        sys.exit(__doc__)
    import house_reskin
    data = bytearray(open(DAT, 'rb').read())
    used = footprints.used_sprites(bytes(data))
    free = itertools.chain((s for s in range(1, max(used)) if s not in used), itertools.count(max(used) + 1))
    new = {}
    for prefix in prefixes:
        fr = frames(prefix)
        ids = []
        for step in range(STEPS):
            for d in range(DIRS):
                for layer in range(2):
                    img = fr[step * DIRS + d] if layer == 0 else np.zeros((64, 64, 4), np.uint8)
                    for y in range(N):
                        for x in range(N):
                            px = img[32 * (N - 1 - y):32 * (N - y), 32 * (N - 1 - x):32 * (N - x)].copy()
                            px[px[..., 3] == 0] = 0
                            if not px[..., 3].any():
                                ids.append(0)
                                continue
                            sid = next(free)
                            new[sid] = px
                            ids.append(sid)
        thing = bytes([DISPLACEMENT]) + struct.pack('<HH', 8, 8) + \
            bytes([dat_tool.LAST_ATTR, N, N, 32 * N, 2, DIRS, 1, 1, STEPS]) + struct.pack('<%dI' % len(ids), *ids)
        signature, items, outfits, effects, missiles, _, _ = dat_tool.parse(bytes(data))
        end = set_outfit.outfit_spans(bytes(data))[-1][1]
        data[end:end] = thing
        data[0:12] = struct.pack('<IHHHH', signature, items, outfits + 1, effects, missiles)
        print('outfit %d: %s' % (outfits + 1, os.path.relpath(prefix, ROOT)))
    dat_tool.parse(bytes(data))
    open(DAT, 'wb').write(data)
    house_reskin.write_spr({sid: Image.fromarray(px) for sid, px in new.items()})


if __name__ == '__main__':
    main()
