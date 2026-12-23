"""Takes RME's invisible border pieces (ids 80-87, border 50) off every tile: they are no items, and
the server refuses a map that has them. reshape_terrain.py put them on snow next to frozen lakes
before autoborder.py learnt to leave them out.

    scripts/mapper/strip_invisible.py [--map mapper/map/dev.otbm]
"""
import argparse
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import autoborder  # noqa: E402
import johto_edit  # noqa: E402
import pvmap  # noqa: E402
import restyle_terrain as RS  # noqa: E402


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--map', default=RS.DEV)
    args = ap.parse_args()
    data = open(args.map, 'rb').read()
    keys = set()
    area = cur = None
    for ev, t, depth, a, b, _ in pvmap.walk(data):
        if ev != 'open':
            continue
        if t == pvmap.TILE_AREA:
            area = struct.unpack_from('<HHB', pvmap.unescape(data[a:b]), 0)
        elif t in (pvmap.TILE, pvmap.HOUSETILE):
            p = pvmap.unescape(data[a:b])
            cur = (area[0] + p[0], area[1] + p[1], area[2])
        elif t == pvmap.ITEM and struct.unpack_from('<H', pvmap.unescape(data[a:a + 4]), 0)[0] in autoborder.INVISIBLE:
            keys.add(cur)
    print('%d tiles carry invisible border pieces' % len(keys))
    if not keys:
        return
    base = pvmap.read_areas_raw(data, pvmap.area_index(data), keys)
    edit = johto_edit.Edit(base)
    for k in keys:
        edit.set(k, [i for i in johto_edit.ids_of(base[k]) if i not in autoborder.INVISIBLE])
    new_tiles, remove = edit.tiles()
    pvmap.write_map(data, args.map, new_tiles, remove)
    print('wrote %s' % args.map)


if __name__ == '__main__':
    main()
