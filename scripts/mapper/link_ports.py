#!/usr/bin/env python3
"""Every captain sails to every port: adds the missing destinations to each captain's list, and writes
the new ports' captains (from build_region_ports.py's ports.json).

    scripts/mapper/link_ports.py [--ports <ports.json>]

A captain keeps his own destinations as they are (price, premium, the badge or ticket a trip needs).
A port missing from his list is added the way most captains already list it, or, for a new port,
for NEW_PRICE and open to everyone. Special trips (the event island) stay with their captain.
"""
import argparse
import collections
import glob
import json
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
NPC = os.path.join(ROOT, 'core', 'server', 'data', 'npc')
SPAWNS = os.path.join(ROOT, 'mapper', 'map', 'map-spawn.xml')
NEW_PRICE = 250
SPECIAL = {'new island'}
GREET = {
    'canalave': "Ahoy! Canalave's harbour sends ships to every port there is. What is your destination? "
                "If you don't know where to sail, say {travel}.",
    'snowpoint': "Brr, the north sea bites! Still, my ship sails anywhere you like. What is your destination? "
                 "If you don't know where to sail, say {travel}.",
    'fight area': "The Battle Zone's ferry, at your service. What is your destination? "
                  "If you don't know where to sail, say {travel}.",
    'castelia': "Welcome aboard, from the busiest harbour in Unova! What is your destination? "
                "If you don't know where to sail, say {travel}.",
    'undella': "Undella Bay's waters are calm today. What is your destination? "
               "If you don't know where to sail, say {travel}.",
}
TEMPLATE = '''<?xml version="1.0"?>
<npc name="%s" script="default.lua" floorchange="0" walkinterval="0">
	<health now="150" max="150"/>
	<look type="563" head="0" body="0" legs="0" feet="0"/>
	<parameters>
		<parameter key="module_travel" value="1"/>
		<parameter key="message_greet" value="%s"/>
		<parameter key="travel_destinations" value="%s"/>
	</parameters>
</npc>
'''


def parse(value):
    out = []
    for d in value.split(';'):
        f = d.split(',')
        if len(f) >= 5:
            out.append(f)
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--ports', default=os.path.join(ROOT, 'mapper', 'map', 'ports.json'))
    ap.add_argument('--spawns', default=SPAWNS)
    args = ap.parse_args()
    new_ports = json.load(open(args.ports))

    # where each captain stands
    src = open(args.spawns, encoding='latin-1').read()
    where = {}
    for m in re.finditer(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="(\d+)"[^>]*>(.*?)</spawn>', src, re.S):
        cx, cy = int(m.group(1)), int(m.group(2))
        for e in re.finditer(r'<npc name="([^"]+)" x="(-?\d+)" y="(-?\d+)" z="(\d+)"', m.group(4)):
            where[e.group(1)] = (cx + int(e.group(2)), cy + int(e.group(3)), int(e.group(4)))

    captains = {}
    for path in sorted(glob.glob(os.path.join(NPC, '*.xml'))):
        text = open(path, encoding='latin-1').read()
        m = re.search(r'key="travel_destinations" value="([^"]*)"', text)
        name = re.search(r'<npc name="([^"]+)"', text).group(1)
        if not m or not name.startswith('Captain') or name not in where:
            continue
        captains[name] = (path, text, parse(m.group(1)))

    # the ports: every destination a captain lists, and the new ones
    usual = collections.defaultdict(collections.Counter)
    arrive = {}
    for _, _, dests in captains.values():
        for f in dests:
            if f[0] in SPECIAL:
                continue
            arrive.setdefault(f[0], tuple(map(int, f[1:4])))
            usual[f[0]][tuple(f[4:])] += 1
    for key, p in new_ports.items():
        arrive[key] = tuple(p['arrive'])
        usual[key][(str(NEW_PRICE), 'false')] += 1

    def home(pos):
        """The port a captain at pos serves: the nearest arrival spot."""
        return min(arrive, key=lambda k: (arrive[k][0] - pos[0]) ** 2 + (arrive[k][1] - pos[1]) ** 2)

    def entry(key):
        rest = usual[key].most_common(1)[0][0]
        return [key, *map(str, arrive[key]), *rest]

    changed = 0
    for name, (path, text, dests) in captains.items():
        mine = home(where[name])
        have = {f[0] for f in dests}
        add = [entry(k) for k in sorted(arrive) if k not in have and k != mine]
        if not add:
            continue
        value = ';'.join(','.join(f) for f in dests + add) + ';'
        text = re.sub(r'(key="travel_destinations" value=")[^"]*(")', lambda m: m.group(1) + value + m.group(2), text)
        open(path, 'w', encoding='latin-1', newline='').write(text)
        changed += 1
        print('%s (%s): +%s' % (name, mine, ', '.join(f[0] for f in add)))
    for key, p in new_ports.items():
        dests = [entry(k) for k in sorted(arrive) if k != key]
        value = ';'.join(','.join(f) for f in dests) + ';'
        path = os.path.join(NPC, p['captain'] + '.xml')
        open(path, 'w', encoding='latin-1', newline='').write(TEMPLATE % (p['captain'], GREET[key], value))
        print('%s (%s): %d destinations' % (p['captain'], key, len(dests)))
    print('%d captains updated, %d new' % (changed, len(new_ports)))


if __name__ == '__main__':
    main()
