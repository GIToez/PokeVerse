"""Takes the boulder border off cliff tops that face open air, the way Kanto has it.

    scripts/mapper/fix_cliff_gravel.py --region hoenn sinnoh unova [--map mapper/map/dev.otbm]
    scripts/mapper/fix_cliff_gravel.py --box x0 y0 x1 y1 --preview out.png [--dry-run]

The mountain's "gravel" border (4468-4479) is drawn in this client as a row of big boulders. In
Kanto it lies at a cliff's foot (on the ground next to the rock), and a hilltop's open edge carries
only the thin rock rim (4456-4467). The generators (build_region.py, and reshape_terrain.py before
this fix) bordered a hilltop's open side as if rock stood there and asked for the optional gravel
too, so every hilltop edge got a row of boulders drawn over the open air beyond it: rock cut off
in straight lines and half stones wherever the edge steps.

Here, on every floor, a natural ground tile's border is worked out again: the rim towards its open
sides (and towards real rock), and the boulders only towards real rock on its own floor. Only
border pieces change; nothing else on the tile, and no height.
"""
import argparse
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import autoborder  # noqa: E402
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
import restyle_terrain as RS  # noqa: E402
import reshape_terrain as RT  # noqa: E402

GRAVEL = set(range(4468, 4480))
ROCK = ('mountain', 'snowy mountain')
CHUNK = 256


def cliff_borders(B, b, nb_real, z):
    """RME's border for a ground tile at a cliff: rim towards open sides and rock, boulders only
    towards real rock (nb_real: the 8 neighbours' brushes on this floor, None where empty)."""
    nb_open = [n if n is not None else (B['mountain'] if z < 7 else None) for n in nb_real]
    base = B.borders_for(b, nb_open)
    if any(n is not None and n.name in ROCK for n in nb_real):
        base += [i for i in B.borders_for(b, nb_real, optional=True) if i in GRAVEL and i not in base]
    return base


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=RS.DEV)
    ap.add_argument('--region', choices=sorted(RS.REGIONS), nargs='*')
    ap.add_argument('--box', type=int, nargs=4)
    ap.add_argument('--preview')
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()
    B = autoborder.Brushes()
    D = RS.doodad_ids()
    ok_items = set(B.border_item_ids) | RS.EXTRA_TREES | RS.EXTRA_SMALL | set(RS.SNOW_SPECKS)
    for ids in D.values():
        ok_items |= set(ids)
    data = open(args.map, 'rb').read()
    index = pvmap.area_index(data)
    boxes = [tuple(args.box)] if args.box else [RS.REGIONS[r] for r in args.region]
    changes = {}
    done = set()
    for x0, y0, x1, y1 in boxes:
        for cy in range(y0, y1 + 1, CHUNK):
            for cx in range(x0, x1 + 1, CHUNK):
                ex, ey = min(cx + CHUNK - 1, x1), min(cy + CHUNK - 1, y1)
                if (cx, cy) in done or any(a <= ex and cx <= c and b <= ey and cy <= d for a, b, c, d in RS.NEVER):
                    continue
                done.add((cx, cy))
                t = pvmap.read_areas(data, index, cx - 1, cy - 1, ex + 1, ey + 1, range(0, 8))
                brush = {k: B.by_item.get(v[0]) for k, v in t.items() if v}
                for (x, y, z), ids in t.items():
                    if not (cx <= x <= ex and cy <= y <= ey) or not ids:
                        continue
                    if not any(i in GRAVEL for i in ids[1:]):
                        continue
                    b = brush.get((x, y, z))
                    if b is None or b.name in ROCK or b.name not in RT.NATURAL:
                        continue
                    if any(i not in ok_items for i in ids[1:]):
                        continue
                    nb = [brush.get((x + dx, y + dy, z)) for dx, dy in autoborder.NEIGHBOURS]
                    want = cliff_borders(B, b, nb, z)
                    have = [i for i in ids[1:] if i in B.border_item_ids]
                    if sorted(want) == sorted(have):
                        continue
                    changes[(x, y, z)] = [ids[0]] + want + [i for i in ids[1:] if i not in B.border_item_ids]
        print('%s: %d tiles change so far' % ((x0, y0, x1, y1), len(changes)), flush=True)
    if args.preview and args.box:
        from render import Renderer
        from PIL import Image
        x0, y0, x1, y1 = args.box
        r = Renderer(RS.ITEMS_OTB, os.path.join(RT.ROOT, 'core/client-legacy/data/things/data.dat'),
                     os.path.join(RT.ROOT, 'core/client-legacy/data/things/data.spr'))
        tiles = pvmap.read_areas(data, index, x0 - 4, y0 - 4, x1 + 8, y1 + 8, range(0, 8))
        aft = dict(tiles)
        aft.update(changes)
        a = r.render(tiles, x0, y0, x1, y1, 7, True)
        b = r.render(aft, x0, y0, x1, y1, 7, True)
        o = Image.new('RGB', (a.width * 2 + 12, a.height), 'white')
        o.paste(a.convert('RGB'), (0, 0))
        o.paste(b.convert('RGB'), (a.width + 12, 0))
        o.save(args.preview)
        print('wrote', args.preview)
    if args.dry_run or not changes:
        return
    base = pvmap.read_areas_raw(data, index, set(changes))
    edit = johto_edit.Edit(base)
    for k, ids in changes.items():
        edit.set(k, ids)
    new_tiles, remove = edit.tiles()
    pvmap.write_map(data, args.map, new_tiles, remove)
    print('wrote %d tiles to %s' % (len(changes), args.map))


if __name__ == '__main__':
    main()
