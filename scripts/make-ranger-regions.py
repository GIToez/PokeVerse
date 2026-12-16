#!/usr/bin/env python3
"""Ranger Club tasks and bosses for Johto, Hoenn, Sinnoh and Unova, the way Kanto's are.

    python3 scripts/make-ranger-regions.py

Writes core/server/data/lib/ps/config/002-rangerClubRegions.lua and, for each boss that has none
yet, its monster (monster/RangerClub/<species>.xml, "RC <Species>" in monsters.xml).

- One rank for every club (001-rangerClub.lua's RANKS): a region's club gives its own Pokemon's
  tasks, Kanto's (and the Orange Islands') Kanto's. A species is in one region's list only: the
  kills count by name.
- Each region's list takes the Pokemon that spawn in it most (map-spawn.xml), by rank on their
  level (monsters' minLevel): Rookie under 20, Mentor 20-44, Coordinator 45-64, Coach 65 and up,
  plus its starters as Rookie tasks and their last forms as Coach tasks (as Kanto's are). Legendaries and mythicals are left out.
- Defeats, points and rewards are those of Kanto's task of the same rank nearest in level; the
  boss's money is its rank's, as Kanto's are.
- A boss is the species' Kanto way: a level 20 above its own (100 at most), 18 times its health,
  its shiny look, and it is challenged with the species' doll (the doll it drops).
- Storages: 47000 and up (each task's defeats, each boss's status).
"""
import collections
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, 'core', 'server', 'data')
sys.path.insert(0, os.path.join(ROOT, 'scripts', 'mapper'))
from spawn_audit import region_of  # noqa: E402

OUT = os.path.join(DATA, 'lib', 'ps', 'config', '002-rangerClubRegions.lua')
STORAGE_BASE = 47000
REGIONS = ['Johto', 'Hoenn', 'Sinnoh', 'Unova']
COUNTS = {'ROOKIE': 18, 'MENTOR': 15, 'COORDINATOR': 12, 'COACH': 12}
BANDS = {'ROOKIE': (1, 19), 'MENTOR': (20, 44), 'COORDINATOR': (45, 64), 'COACH': (65, 200)}
MIN_SPAWNS = {'ROOKIE': 6, 'MENTOR': 6, 'COORDINATOR': 6, 'COACH': 3}
BOSS_MONEY = {'ROOKIE': (1, 10), 'MENTOR': (10, 20), 'COORDINATOR': (30, 50), 'COACH': (50, 80)}
FINALS = {
    'Johto': ['Meganium', 'Typhlosion', 'Feraligatr'],
    'Hoenn': ['Sceptile', 'Blaziken', 'Swampert'],
    'Sinnoh': ['Torterra', 'Infernape', 'Empoleon'],
    'Unova': ['Serperior', 'Emboar', 'Samurott'],
}
STARTERS = {
    'Johto': ['Chikorita', 'Cyndaquil', 'Totodile'],
    'Hoenn': ['Treecko', 'Torchic', 'Mudkip'],
    'Sinnoh': ['Turtwig', 'Chimchar', 'Piplup'],
    'Unova': ['Snivy', 'Tepig', 'Oshawott'],
}


def read(p):
    return open(p, encoding='utf-8-sig', errors='replace').read()


def main():
    monsters_xml = os.path.join(DATA, 'monster', 'monsters.xml')
    index = dict(re.findall(r'<monster name="([^"]+)" file="([^"]+)"', read(monsters_xml)))
    info = {}
    for name, f in index.items():
        p = os.path.join(DATA, 'monster', f)
        if not os.path.exists(p) or not f.startswith('Pokemons/'):
            continue
        text = read(p)
        lo = re.search(r'minLevel="(\d+)"', text)
        hp = re.search(r'<health now="(\d+)"', text)
        look = re.search(r'<look type="(\d+)"', text)
        shiny = re.search(r'shiny="([^"]+)"', text)
        loot = re.findall(r'<item id="(\d+)" countmax="1" chance="100"/>', text)
        if lo and hp and look:
            info[name] = dict(level=int(lo.group(1)), health=int(hp.group(1)), look=int(look.group(1)),
                              shiny=shiny.group(1) if shiny else None, file=p, loot=loot)
    items = dict((int(a), b) for a, b in re.findall(r'<item id="(\d+)" article="[^"]*" name="([^"]+)"',
                                                     read(os.path.join(DATA, 'items', 'items.xml'))))
    legend = set(re.findall(r'\{ name = "([\w-]+)", tier = \d', read(os.path.join(DATA, 'lib', 'ps', 'systems', '078-wildLegendaries.lua'))))
    legend |= {'Arceus', 'Phione', 'Genesect', 'Mewtwo', 'Mew'}

    # Kanto's tasks and bosses: the templates
    rc = read(os.path.join(DATA, 'lib', 'ps', 'config', '001-rangerClub.lua'))
    kanto = []
    for key, body in re.findall(r'RangerClub.TASKS\[RangerClub.TASK_IDS.(\w+)\] = \{(.*?)\n\}', rc, re.S):
        mon = re.search(r'monster = "([^"]+)"', body).group(1)
        kanto.append(dict(monster=mon, rank=re.search(r'requiredRank = RangerClub.RANK_IDS.(\w+)', body).group(1),
                          defeats=int(re.search(r'defeats = (\d+)', body).group(1)),
                          points=int(re.search(r'points = (\d+)', body).group(1)),
                          items=re.findall(r'\{itemid = (\d+), count = (\d+), unique = nil\}', body),
                          level=info.get(mon, {}).get('level', 1)))
    taken = {t['monster'] for t in kanto}
    task_ids = [int(i) for i in re.findall(r'RangerClub.TASK_IDS.\w+ = (\d+)', rc)]
    boss_ids = [int(i) for i in re.findall(r'RangerClub.BOSS_IDS.\w+ = (\d+)', rc)]
    rc_files = {f for n, f in index.items() if n.startswith('RC ')}

    # the Pokemon each region spawns
    counts = collections.defaultdict(collections.Counter)
    spawns = read(os.path.join(DATA, 'world', 'map-spawn.xml'))
    for m in re.finditer(r'<spawn centerx="(\d+)" centery="(\d+)" centerz="\d+"[^>]*>(.*?)</spawn>', spawns, re.S):
        cx, cy = int(m.group(1)), int(m.group(2))
        for n in re.finditer(r'<monster name="([^"]+)" x="(-?\d+)" y="(-?\d+)"', m.group(3)):
            counts[region_of(cx + int(n.group(2)), cy + int(n.group(3)))][n.group(1)] += 1

    out = ['-- Written by scripts/make-ranger-regions.py: the Ranger Club tasks and bosses of Johto, Hoenn,',
           '-- Sinnoh and Unova (one rank for every club; a club gives its own region\'s tasks). Don\'t edit: run it again.',
           '']
    storage = STORAGE_BASE
    next_task, next_boss = max(task_ids) + 1, max(boss_ids) + 1
    new_monsters = []
    report = []
    for region in REGIONS:
        chosen = []
        for rank in ('ROOKIE', 'MENTOR', 'COORDINATOR', 'COACH'):
            lo, hi = BANDS[rank]
            pool = [(c, n) for n, c in counts[region].items() if n in info and n not in taken and n not in legend
                    and lo <= info[n]['level'] <= hi and c >= MIN_SPAWNS[rank]]
            pool.sort(key=lambda p: (-p[0], p[1]))
            picks = [n for c, n in pool[:COUNTS[rank]]]
            if rank == 'ROOKIE':
                picks = [s for s in STARTERS[region] if s in info and s not in taken] + picks
            if rank == 'COACH':    # its starters' last forms, as Kanto's Coach tasks have Venusaur, Charizard, Blastoise
                picks = [s for s in FINALS[region] if s in info and s not in taken] + picks
            for n in dict.fromkeys(picks):    # (in order, each once)
                if n in taken:
                    continue
                taken.add(n)
                chosen.append((rank, n))
        for rank, n in chosen:
            same = [t for t in kanto if t['rank'] == rank] or kanto
            tmpl = min(same, key=lambda t: abs(t['level'] - info[n]['level']))
            if n in STARTERS[region]:
                tmpl = next(t for t in kanto if t['monster'] == 'Squirtle')
            if n in FINALS[region]:
                tmpl = next(t for t in kanto if t['monster'] == 'Blastoise')
            key = re.sub(r'[^A-Z0-9]', '_', n.upper())
            task_key, boss_key = '%s_%s' % (region.upper(), key), '%s_%s' % (region.upper(), key)
            doll = next((int(i) for i in info[n]['loot'] if 'doll' in items.get(int(i), '')), None)
            fname = 'RangerClub/%s.xml' % re.sub(r'[^a-z0-9]', '', n.lower())
            has_rc = ('RC %s' % n) in index
            boss = doll is not None or has_rc
            out.append('RangerClub.TASK_IDS.%s = %d' % (task_key, next_task))
            if boss:
                out.append('RangerClub.BOSS_IDS.%s = %d' % (boss_key, next_boss))
                lo_m, hi_m = BOSS_MONEY[rank]
                out.append('RangerClub.BOSSES[%d] = {' % next_boss)
                out.append('    id = %d, name = "%s", monster = "RC %s", statusStorage = %d, region = "%s",' % (
                    next_boss, n, n, storage + 1, region.lower()))
                if doll:
                    out.append('    requiredItem = {itemid = %d, count = 1}, -- %s' % (doll, items.get(doll)))
                out.append('    rewards = {experience = 0, points = 0, items = {{itemid = 2152, mincount = %d, maxcount = %d, unique = nil}}}' % (lo_m, hi_m))
                out.append('}')
                if not has_rc:
                    new_monsters.append((n, fname, info[n], 'RC %s' % n))
            items_lua = ', '.join('{itemid = %s, count = %s, unique = nil}' % it for it in tmpl['items'])
            out.append('RangerClub.TASKS[%d] = {' % next_task)
            out.append('    id = %d, name = "%s", monster = "%s", defeats = %d, region = "%s",' % (
                next_task, n, n, tmpl['defeats'], region.lower()))
            out.append('    boss = %s, defeatsStorage = %d, requiredRank = RangerClub.RANK_IDS.%s,' % (
                next_boss if boss else 'nil', storage, rank))
            out.append('    rewards = {experience = 0, points = %d, items = {%s}}' % (tmpl['points'], items_lua))
            out.append('}')
            out.append('table.insert(RangerClub.RANKS[RangerClub.RANK_IDS.%s].tasks, RangerClub.TASKS[%d])' % (rank, next_task))
            out.append('')
            report.append((region, rank, n, info[n]['level'], tmpl['defeats'], tmpl['points'], 'boss' if boss else '-'))
            next_task += 1
            if boss:
                next_boss += 1
            storage += 2
    open(OUT, 'w', encoding='utf-8').write('\n'.join(out) + '\n')

    # the bosses' monsters, Kanto's way (monster/RangerClub/squirtle.xml)
    shiny_look = {}
    for name, f in index.items():
        if name.startswith('Shiny '):
            p = os.path.join(DATA, 'monster', f)
            if os.path.exists(p):
                lk = re.search(r'<look type="(\d+)"', read(p))
                if lk:
                    shiny_look[name] = int(lk.group(1))
    lines = []
    for n, fname, i, rcname in new_monsters:
        text = read(i['file'])
        level = min(i['level'] + 20, 100)
        look = shiny_look.get(i['shiny'] or '', i['look'])
        desc = 'a Shiny %s' % n if i['shiny'] in shiny_look else 'a %s' % n
        head = re.search(r'<monster [^>]*>', text).group(0)
        new_head = re.sub(r'name="[^"]*"', 'name="%s"' % rcname, head, count=1)
        new_head = re.sub(r' shiny="[^"]*"', '', new_head)
        new_head = re.sub(r'nameDescription="[^"]*"', 'nameDescription="%s" nickname="%s"' % (desc, n), new_head)
        new_head = re.sub(r'minLevel="\d+"', 'minLevel="%d"' % level, new_head)
        new_head = re.sub(r'maxLevel="\d+"', 'maxLevel="%d"' % level, new_head)
        text = text.replace(head, new_head, 1)
        text = re.sub(r'<health now="\d+" max="\d+"[^/]*/>', '<health now="%d" max="%d" rate="1.1"/>' % (i['health'] * 18, i['health'] * 18), text, count=1)
        text = re.sub(r'<look type="\d+"', '<look type="%d"' % look, text, count=1)
        text = re.sub(r'corpse="\d+"', 'corpse="0"', text, count=1)
        text = text.replace('<flags>', '<flags>\n\t\t<flag boss="1"/>', 1)
        text = re.sub(r'\s*<attack name="(Evolve|Berries)"[^>]*/>', '', text)
        text = re.sub(r'<loot>.*?</loot>', '<loot>\n\t</loot>', text, flags=re.S)
        text = re.sub(r'\s*<script>.*?</script>', '', text, flags=re.S)
        text = text.replace('</monster>', '\t<script>\n\t\t<event name="rangerClubBoss"/>\n\t</script>\n</monster>')
        open(os.path.join(DATA, 'monster', fname), 'w', encoding='utf-8').write(text)
        lines.append('\t\t<monster name="%s" file="%s"/>' % (rcname, fname))
    if lines:
        mx = read(monsters_xml)
        last = list(re.finditer(r'\t\t<monster name="RC [^"]+" file="RangerClub/[^"]+"/>\n', mx))[-1]
        mx = mx[:last.end()] + '\n'.join(lines) + '\n' + mx[last.end():]
        open(monsters_xml, 'w', encoding='utf-8').write(mx)
    for r in report:
        print('%-7s %-12s %-12s lv %3d  %3d defeats  %2d points  %s' % r)
    print('%d tasks, %d new boss monsters, storages %d-%d' % (len(report), len(new_monsters), STORAGE_BASE, storage - 1))


if __name__ == '__main__':
    main()
