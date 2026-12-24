"""Audits (and with --fix re-borders) the ground edges of whole regions against RME's own rules.

    scripts/mapper/audit_borders.py --region hoenn sinnoh unova [--fix] [--map mapper/map/dev.otbm]

For every natural ground tile (RS.NATURAL_GROUNDS, plus ice) with nothing built on it, on every
floor: the border pieces RME's auto-border puts on it from its 8 neighbours on the same floor
(autoborder.borders_for; an open side of a raised top is bordered as against rock, the way the
generators drew cliff tops) are compared with the border pieces it has. Reported per region:

  * wrong   tiles whose border pieces differ from RME's (missing, extra or the wrong piece);
  * hard    pairs of neighbouring grounds with no border between them either way (a straight
            cut, e.g. grass against snow), by pair.

--fix writes RME's border pieces on the wrong tiles (their other items stay).
"""
import argparse
import collections
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import autoborder  # noqa: E402
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
import restyle_terrain as RS  # noqa: E402
import reshape_terrain as RT  # noqa: E402

CHUNK = 256
ROCK = ('mountain', 'snowy mountain')


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=RS.DEV)
    ap.add_argument('--region', choices=sorted(RS.REGIONS), nargs='+', required=True)
    ap.add_argument('--box', type=int, nargs=4)
    ap.add_argument('--fix', action='store_true')
    ap.add_argument('--examples', type=int, default=6)
    args = ap.parse_args()
    B = autoborder.Brushes()
    D = RS.doodad_ids()
    ok_items = set(B.border_item_ids) | RS.EXTRA_TREES | RS.EXTRA_SMALL | set(RS.SNOW_SPECKS)
    for ids in D.values():
        ok_items |= set(ids)
    natural = RT.NATURAL
    data = open(args.map, 'rb').read()
    index = pvmap.area_index(data)
    fixes = {}
    for region in args.region:
        box = tuple(args.box) if args.box else RS.REGIONS[region]
        wrong = 0
        tiles_seen = 0
        hard = collections.Counter()
        hard_at = {}
        wrong_pairs = collections.Counter()
        examples = []
        for cy in range(box[1], box[3] + 1, CHUNK):
            for cx in range(box[0], box[2] + 1, CHUNK):
                x1, y1 = min(cx + CHUNK - 1, box[2]), min(cy + CHUNK - 1, box[3])
                if any(a <= x1 and cx <= c and b <= y1 and cy <= d for a, b, c, d in RS.NEVER):
                    continue
                t = pvmap.read_areas(data, index, cx - 1, cy - 1, x1 + 1, y1 + 1, range(0, 8))
                brush = {}
                for k, v in t.items():
                    if v:
                        b = B.by_item.get(v[0])
                        if b is not None:
                            brush[k] = b
                for (x, y, z), ids in t.items():
                    if not (cx <= x <= x1 and cy <= y <= y1) or not ids:
                        continue
                    b = brush.get((x, y, z))
                    if b is None or b.name not in natural:
                        continue
                    if any(i not in ok_items for i in ids[1:]):
                        continue
                    tiles_seen += 1
                    nb = []
                    for dx, dy in autoborder.NEIGHBOURS:
                        k = (x + dx, y + dy, z)
                        n = brush.get(k)
                        if n is None and k not in t and b.name not in ROCK:
                            # an open side: a raised top's cliff edge, or the floor's end
                            n = B['mountain'] if z < 7 else None
                        nb.append(n)
                        if n is not None and n is not b and n.name in natural and dx >= 0 and (dx, dy) != (0, -1):
                            if not B.borders_for(b, [n if q == (dx, dy) else None for q in autoborder.NEIGHBOURS]) \
                                    and not B.borders_for(n, [b if q == (-dx, -dy) else None for q in autoborder.NEIGHBOURS]):
                                pair = tuple(sorted((b.name, n.name)))
                                hard[pair] += 1
                                hard_at.setdefault(pair, (x, y, z))
                    want = B.borders_for(b, nb)
                    have = [i for i in ids[1:] if i in B.border_item_ids]
                    alt = B.borders_for(b, nb, optional=True)   # with the optional gravel along rock
                    if sorted(have) == sorted(alt):
                        want = alt
                    if sorted(want) != sorted(have):
                        wrong += 1
                        names = tuple(sorted({B.by_item[i].name if i in B.by_item else str(i) for i in set(want) ^ set(have)}))
                        wrong_pairs[(b.name,)] += 1
                        if len(examples) < args.examples:
                            examples.append(((x, y, z), b.name, have, want))
                        keep = [i for i in ids[1:] if i not in B.border_item_ids]
                        fixes[(x, y, z)] = [ids[0]] + want + keep
        print('%s: %d ground tiles, %d with wrong edges (%.1f%%)' % (
            region, tiles_seen, wrong, 100.0 * wrong / max(tiles_seen, 1)))
        print('  wrong edges by ground:', wrong_pairs.most_common(8))
        print('  hard edges (no border either way):', [(p, n, hard_at[p]) for p, n in hard.most_common(10)])
        for e in examples:
            print('  e.g.', e)
        sys.stdout.flush()
    if args.fix and fixes:
        base = pvmap.read_areas_raw(data, index, set(fixes))
        edit = johto_edit.Edit(base)
        for k, ids in fixes.items():
            edit.set(k, ids)
        new_tiles, remove = edit.tiles()
        pvmap.write_map(data, args.map, new_tiles, remove)
        print('re-bordered %d tiles in %s' % (len(fixes), args.map))


if __name__ == '__main__':
    main()
