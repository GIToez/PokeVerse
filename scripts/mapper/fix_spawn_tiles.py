"""Puts back on their feet the spawned monsters a terrain pass left on nothing or on a blocking tile.

    scripts/mapper/fix_spawn_tiles.py --old OLD.otbm --old-spawns OLD-spawn.xml [--map mapper/map/dev.otbm]

For every monster that stood on a tile one can stand on in the old map and doesn't in the new one:
if only the mountain's gravel border (4468-4479, it blocks) is in the way, that border comes off the
tile; otherwise the monster moves to the top of its own column, or to the nearest tile within 4 one
can stand on (the highest floor of each column first). Both map-spawn.xml copies are rewritten.
"""
import argparse
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
import restyle_terrain as RS  # noqa: E402
import reshape_terrain as RT  # noqa: E402
import walkcheck  # noqa: E402

GRAVEL = set(range(4468, 4480))
SPAWN = re.compile(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"[^>]*>(.*?)</spawn>', re.S)
MONSTER = re.compile(r'<(monster|npc) name="([^"]+)" x="(-?\d+)" y="(-?\d+)" z="(\d+)"')


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=RS.DEV)
    ap.add_argument('--old', required=True)
    ap.add_argument('--old-spawns', required=True)
    args = ap.parse_args()
    otb = pvmap.Otb(RS.ITEMS_OTB)
    deco = set(RS.EXTRA_TREES) | set(RS.EXTRA_SMALL)
    for ids in RS.doodad_ids().values():
        deco |= set(ids)
    new = open(args.map, 'rb').read()
    old = open(args.old, 'rb').read()
    nidx, oidx = pvmap.area_index(new), pvmap.area_index(old)
    text = open(RS.SPAWNS, encoding='utf-8').read()
    old_pts = set()
    for m in SPAWN.finditer(open(args.old_spawns, encoding='utf-8').read()):
        cx, cy = int(m.group(1)), int(m.group(2))
        for mm in MONSTER.finditer(m.group(4)):
            old_pts.add((cx + int(mm.group(3)), cy + int(mm.group(4)), int(mm.group(5))))
    pts = []
    for m in SPAWN.finditer(text):
        cx, cy = int(m.group(1)), int(m.group(2))
        for mm in MONSTER.finditer(m.group(4)):
            p = (cx + int(mm.group(3)), cy + int(mm.group(4)), int(mm.group(5)))
            if p[2] <= RT.Z and any(a <= p[0] <= c and b <= p[1] <= d for a, b, c, d in RS.REGIONS.values()) \
                    and not any(a <= p[0] <= c and b <= p[1] <= d for a, b, c, d in RS.NEVER):
                pts.append(p)
    # the new map round every spawn, in blocks
    blocks = {}
    for p in pts:
        blocks.setdefault((p[0] // 256, p[1] // 256), []).append(p)
    moved, ungravel, lost = {}, {}, []
    print('%d spawns in %d blocks' % (len(pts), len(blocks)), flush=True)
    for (bx, by), ps in blocks.items():
        x0, y0 = bx * 256 - 5, by * 256 - 5
        t = pvmap.read_areas(new, nidx, x0, y0, x0 + 265, y0 + 265, range(0, RT.Z + 1))
        w = walkcheck.Walker(t, otb)
        bad = [p for p in ps if not w.standable(p)]
        if not bad:
            continue
        to = pvmap.read_areas(old, oidx, x0, y0, x0 + 265, y0 + 265, range(0, RT.Z + 1))
        wo = walkcheck.Walker(to, otb)
        for p in bad:
            if not wo.standable(p) and p in old_pts and p in to:
                continue   # it was stuck there before too: not this pass's doing
            ids = t.get(p)
            if ids and not otb.blocks(ids[0]) and not any(otb.blocks(i) for i in ids[1:] if i not in GRAVEL and i not in deco):
                # only a gravel border or a tree or stone in the way: it comes off the spawn's tile
                ungravel[p] = [ids[0]] + [i for i in ids[1:] if not ((i in GRAVEL or i in deco) and otb.blocks(i))]
                continue
            best = None
            for r in range(0, 5):
                for dx in range(-r, r + 1):
                    for dy in range(-r, r + 1):
                        for z in range(0, RT.Z + 1):
                            q = (p[0] + dx, p[1] + dy, z)
                            if q in t:
                                if w.standable(q):
                                    d = abs(dx) + abs(dy) + abs(z - p[2]) * 0.5
                                    if best is None or d < best[0]:
                                        best = (d, q)
                                break   # only a column's top
                if best:
                    break
            if best:
                moved[p] = best[1]
            else:
                lost.append(p)
    print('gravel off %d spawn tiles, %d monsters moved, %d without a tile %s' % (
        len(ungravel), len(moved), len(lost), lost[:6]))
    if ungravel:
        base = pvmap.read_areas_raw(new, nidx, set(ungravel))
        edit = johto_edit.Edit(base)
        for k, ids in ungravel.items():
            edit.set(k, ids)
        nt, rm = edit.tiles()
        pvmap.write_map(new, args.map, nt, rm)
    if moved:
        def fix(m):
            cx, cy = int(m.group(1)), int(m.group(2))

            def mon(mm):
                p = (cx + int(mm.group(3)), cy + int(mm.group(4)), int(mm.group(5)))
                nx, ny, nz = moved.get(p, p)
                return '<%s name="%s" x="%d" y="%d" z="%d"' % (mm.group(1), mm.group(2), nx - cx, ny - cy, nz)
            return MONSTER.sub(mon, m.group(0))
        text = SPAWN.sub(fix, text)
        # a spawn of one creature that moved: its centre goes with it
        targets = set(moved.values())

        def centre(m):
            ms = list(MONSTER.finditer(m.group(4)))
            if len(ms) != 1:
                return m.group(0)
            mm = ms[0]
            x, y, z = int(m.group(1)) + int(mm.group(3)), int(m.group(2)) + int(mm.group(4)), int(mm.group(5))
            if (x, y, z) not in targets:
                return m.group(0)
            out = m.group(0).replace('centerx="%s" centery="%s" centerz="%s"' % (m.group(1), m.group(2), m.group(3)),
                                     'centerx="%d" centery="%d" centerz="%d"' % (x, y, z), 1)
            return out.replace(mm.group(0), '<%s name="%s" x="0" y="0" z="%d"' % (mm.group(1), mm.group(2), z), 1)
        text = SPAWN.sub(centre, text)
        for path in (RS.SPAWNS, os.path.join(RT.ROOT, 'core', 'server', 'data', 'world', 'map-spawn.xml')):
            open(path, 'w', encoding='utf-8').write(text)


if __name__ == '__main__':
    main()
