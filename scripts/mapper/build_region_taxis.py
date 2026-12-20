#!/usr/bin/env python3
"""Builds the fly taxis' stands in Hoenn's, Sinnoh's and Unova's big cities onto the dev map, with
their taxis, the way Johto's were built: Vermilion's bird stable (fenced, four stalls of hay, open to
the south) copied near the town's Pokémon Center, its "Poketáxi" sign by the gate and a path paved
like the town's streets from the gate to them.

    scripts/mapper/build_region_taxis.py --map mapper/map/dev.otbm --out <map.otbm>
    scripts/mapper/build_region_taxis.py --map mapper/map/dev.otbm --out mapper/map/dev.otbm --only Mossdeep --at 1747,1411 --narrow

--only rebuilds one town's stand (its taxi's old spawn and taxis.json entry replaced, the rest
kept); --at puts the stand's top-left corner there instead of searching, and --narrow builds it
with three stalls, its fence clearing what stood on its tiles (Mossdeep's: moved south of its gym, which took the stand's old place, into a
strip ten tiles wide). Update the taxi's destination in
npc/scripts/travels.lua to the new landing.

The taxi waits where Vermilion's waits and passengers land beside it (johto_towns.TAXI_SPOT,
TAXI_LANDING). The taxis are added to map-spawn.xml (written beside --out) and their stands to
taxis.json; npc/scripts/travels.lua lists each region's taxis, each flying to the others.
"""
import argparse
import json
import os
import sys

import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import build_region_ports as P  # noqa: E402
import build_region_towns as RT  # noqa: E402
import johto_edit  # noqa: E402
import johto_towns as T  # noqa: E402
import pvmap  # noqa: E402

STABLE = T.BUILDINGS['taxi-stand']['box']          # Vermilion's bird stable, its ground floor
GATE = (5, 10)                                     # the tile in front of its open south side
OPENING = (3, 9)                                   # the open side's first and last column
NARROW_DROP = (9, 10, 11)                          # --narrow: the fourth stall's columns, left out
# region: [(town as the map's town list names it, its taxi)]; 'A|B': B where A has no room
TAXIS = {
    'hoenn': [('Rustboro', 'Callum Reid'), ('Mauville', 'Imogen Hart'), ('Slateport|Petalburg|Fallarbor', 'Dorian Vale'),
              ('Lilycove', 'Felicity Marsh'), ('Mossdeep', 'Rhett Calloway')],
    'sinnoh': [('Jubilife', 'Wren Sutton'), ('Eterna', 'Bram Whitlock'), ('Hearthome', 'Clara Venn'),
               ('Veilstone', 'Otto Lindgren'), ('Sunyshore', 'Juniper Shaw')],
    'unova': [('Castelia', 'Theo Blackwell'), ('Nimbasa', 'Ingrid Moss'), ('Driftveil', 'Felix Rowe'),
              ('Opelucid', 'Hazel Quint'), ('Aspertia', 'Silas Moreno')],
}
SEARCH = 60          # how far from the Center the stand may stand
NEAR = 0.6           # how much nearness to the Center counts against nearness to a street
NEXT_TO_STREET = 15   # with no path laid, how far the gate may be from a street (over grass)


def town_style(region, town):
    """The town's paving: build_region_towns' style for Sinnoh's and Unova's towns; Hoenn's have
    paving of their own no brush lays (None: the stand goes by a street, no path is laid)."""
    for name, (_, _, _, style) in RT.TOWNS.get(region, {}).items():
        if name.split()[0] == town.split()[0]:
            return RT.STYLE[style]
    return None


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=os.path.join(P.DEV, 'dev.otbm'))
    ap.add_argument('--out', required=True)
    ap.add_argument('--only', help='one town: rebuild its stand only')
    ap.add_argument('--at', help='X,Y: the top-left corner of the stand (with --only)')
    ap.add_argument('--narrow', action='store_true', help='three stalls instead of four (10 tiles wide, not 13)')
    args = ap.parse_args()
    taxis = TAXIS
    if args.only:
        taxis = {r: [(c, t) for c, t in row if args.only in c.split('|')] for r, row in TAXIS.items()}
        taxis = {r: row for r, row in taxis.items() if row}
        assert taxis, 'no taxi stand in %s' % args.only
    forced = tuple(int(v) for v in args.at.split(',')) if args.at else None
    data = open(args.map, 'rb').read()
    B, natural = P.brushes_and_nature()

    # the towns' temples (in front of their Pokémon Center)
    towns = {}
    import struct
    for ev, t, depth, a, b, _ in pvmap.walk(data):
        if ev == 'open' and t == pvmap.TOWN:
            p = pvmap.unescape(data[a:b])
            n = struct.unpack_from('<H', p, 4)[0]
            towns[p[6:6 + n].decode('latin-1')] = struct.unpack_from('<HHB', p, 6 + n)
    sx0, sy0, sx1, sy1 = STABLE
    boxes = {'stable': (sx0, sy0, sx1, sy1 + 2)}
    for region, row in taxis.items():
        for choice, _ in row:
            for town in choice.split('|'):
                x, y, _ = towns[town]
                boxes[town] = (x - SEARCH - 30, y - SEARCH - 30, x + SEARCH + 30, y + SEARCH + 30)
    cache = os.environ.get('PV_TAXI_CACHE')
    if cache and os.path.exists(cache):
        import pickle
        read = pickle.load(open(cache, 'rb'))
    else:
        read = johto_edit.read_boxes(data, boxes)
        if cache:
            import pickle
            pickle.dump(read, open(cache, 'wb'))

    # the stable, relative to its top-left corner: the tiles copied whole (hay, the dirt yard) and
    # the pieces put on the town's own ground (the fence)
    stable, yard = {}, set()
    for (x, y, z), t in read['stable'].items():
        if z != P.Z or not (sx0 <= x <= sx1 and sy0 <= y <= sy1):
            continue
        ids = johto_edit.ids_of(t)
        b = B.by_item.get(ids[0]) if ids else None
        d = (x - sx0, y - sy0)
        if args.narrow:
            # three stalls: the fourth stall's columns go and the east fence moves in
            if d[0] in NARROW_DROP:
                continue
            if d[0] > max(NARROW_DROP):
                d = (d[0] - len(NARROW_DROP), d[1])
        if b is not None and b.name in RT.OPEN:
            extra = [i for i in ids[1:] if i not in natural]
            if extra:
                stable[d] = extra
        else:
            stable[d] = t
            if b is not None:
                yard.add(d)
    W, H = sx1 - sx0 + 1 - (len(NARROW_DROP) if args.narrow else 0), sy1 - sy0 + 1

    new_tiles, staff, report = {}, [], {}
    for region, row in taxis.items():
        for choice, taxi in row:
            for town in choice.split('|'):
                tx, ty, tz = towns[town]
                bx0, by0, bx1, by1 = boxes[town]
                raw = read[town]
                style = town_style(region, town)
                if os.environ.get('PV_DEBUG'):
                    print('   %s: floor %d, streets %s' % (town, tz, style))
                tw = P.Town(raw, boxes[town], B, style, (tx, ty), tz)
                grid, dist = tw.grid, tw.dist
                Wd, Hd = tw.size
                land = grid == 'L'
                # the stand and a tile round it on open land, the gate reaching the streets
                bad = np.pad((~land).astype(np.int32), ((1, 0), (1, 0))).cumsum(0).cumsum(1)
                gx, gy = GATE
                ok = np.zeros((Hd, Wd), bool)
                ys, xs = np.mgrid[1:Hd - H - 1, 1:Wd - W - 1]
                # top-left corner (x, y): the window from (x-1, y-1) to (x+W, y+H) holds no closed tile
                win = bad[ys + H + 1, xs + W + 1] - bad[ys - 1, xs + W + 1] - bad[ys + H + 1, xs - 1] + bad[ys - 1, xs - 1]
                # and a way out of the gate: as wide as the opening, three deep, open land or street
                way = np.pad((~(land | tw.paved)).astype(np.int32), ((1, 0), (1, 0))).cumsum(0).cumsum(1)
                ys, xs = np.mgrid[1:Hd - H - 5, 1:Wd - W - 1]
                win = win[:ys.shape[0]]
                y0w, y1w, x0w, x1w = ys + H, ys + H + 3, xs + OPENING[0], xs + OPENING[1] + 1
                out = way[y1w, x1w] - way[y0w, x1w] - way[y1w, x0w] + way[y0w, x0w]
                win = np.where(out == 0, win, 1)
                reach = dist[np.minimum(ys + gy, Hd - 1), xs + gx]
                ok[:] = False
                ok[ys, xs] = (win == 0) & np.isfinite(reach)
                if style is None:
                    near_street = ndimage.distance_transform_edt(~tw.paved)
                    ok[ys, xs] &= near_street[np.minimum(ys + gy, Hd - 1), xs + gx] <= NEXT_TO_STREET
                if os.environ.get('PV_DEBUG'):
                    print('   %s: %d spots (windows %d)' % (town, ok.sum(), (win == 0).sum()))
                best = None
                if forced:
                    best = (0, forced[0] - bx0, forced[1] - by0)
                for py, px in ([] if forced else zip(*np.nonzero(ok))):
                    ax, ay = px + gx, py + gy
                    score = dist[ay, ax] + NEAR * np.hypot(ax + bx0 - tx, ay + by0 - ty)
                    if best is None or score < best[0]:
                        best = (score, px, py)
                if best is None:
                    print('%s: no room for the taxi stand' % town)
                    continue
                _, px, py = best
                ox, oy = int(px) + bx0, int(py) + by0
                edit = johto_edit.Edit(raw)
                more = {}
                for (dx, dy), t in stable.items():
                    k = (ox + dx, oy + dy, tz)
                    if isinstance(t, list):
                        cur = edit.get(k)
                        keep = [] if args.narrow else [i for i in cur[1:] if i not in natural or i in B.border_item_ids]
                        edit.set(k, cur[:1] + keep + t)
                    else:
                        edit.copy(k, pvmap.RawTile(0, t.flags, t.ground, t.children))
                        if (dx, dy) in yard:
                            more[(ox + dx, oy + dy)] = B.by_item[johto_edit.ids_of(t)[0]]
                # a clear tile round the fence and a clear way out of the gate: no tree or bush in them
                clear = {(ox + dx, oy + dy) for dx in range(-1, W + 1) for dy in range(-1, H + 1)}
                clear |= {(ox + dx, oy + dy) for dx in range(OPENING[0] - 1, OPENING[1] + 2) for dy in range(H, H + 4)}
                for (x, y) in clear:
                    if (x - ox, y - oy) in stable:
                        continue
                    cur = edit.get((x, y, tz))
                    if cur and any(RT.OTB.blocks(i) for i in cur[1:] if i in natural):
                        edit.set((x, y, tz), cur[:1] + [i for i in cur[1:] if not (i in natural and RT.OTB.blocks(i))])
                # the sign by the gate
                sx, sy = ox + T.TAXI_SIGN[0], oy + T.TAXI_SIGN[1]
                cur = edit.get((sx, sy, tz))
                edit.set((sx, sy, tz), cur + [T.SIGN],
                         src=pvmap.RawTile(0, 0, None, pvmap.item_node(T.SIGN, text='Poketáxi')))
                block = np.zeros((Hd, Wd), bool)
                block[oy - by0:oy - by0 + H, ox - bx0:ox - bx0 + W] = True
                block[sy - by0, sx - bx0] = True
                start = (ox + gx, oy + gy)
                path = tw.pave(edit, start, block, natural, square=1, more=more, seed=sum(map(ord, town)))
                tiles, _ = edit.tiles()
                new_tiles.update(tiles)
                spot = (ox + T.TAXI_SPOT[0], oy + T.TAXI_SPOT[1], tz)
                landing = (ox + T.TAXI_LANDING[0], oy + T.TAXI_LANDING[1], tz)
                staff.append((spot, [('npc', taxi, 0, 0)]))
                report.setdefault(region, []).append({'town': town, 'taxi': taxi, 'at': spot, 'landing': landing,
                                                      'gate': start, 'path': path})
                print('%s: %s at %s, landing %s, path %d tiles' % (town, taxi, spot, landing, path))
                break

    pvmap.write_map(data, args.out, new_tiles, ())
    outdir = os.path.dirname(os.path.abspath(args.out))
    spawns = open(os.path.join(os.path.dirname(args.map), 'map-spawn.xml'), encoding='latin-1').read()
    names = {t for row in taxis.values() for _, t in row} if args.only else set()
    with open(os.path.join(outdir, 'map-spawn.xml'), 'w', encoding='latin-1', newline='') as f:
        f.write(johto_edit.edit_spawns(spawns, lambda x, y, z, body: any('name="%s"' % n in body for n in names), staff))
    if args.only:
        old = json.load(open(os.path.join(outdir, 'taxis.json')))
        for region, entries in report.items():
            old[region] = [e for e in old.get(region, []) if e['town'] not in {n['town'] for n in entries}] + entries
        report = old
    if os.path.abspath(outdir) != os.path.abspath(os.path.dirname(args.map)):
        import shutil
        shutil.copyfile(os.path.join(os.path.dirname(args.map), 'map-house.xml'), os.path.join(outdir, 'map-house.xml'))
    json.dump(report, open(os.path.join(outdir, 'taxis.json'), 'w'), indent=1, default=int)


if __name__ == '__main__':
    main()
