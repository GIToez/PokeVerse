#!/usr/bin/env python3
"""Pulls Sinnoh's and Unova's wild encounter tables from PokeAPI.

    scripts/mapper/fetch_region_encounters.py sinnoh   ->  scripts/mapper/sinnoh_encounters.json
    scripts/mapper/fetch_region_encounters.py unova    ->  scripts/mapper/unova_encounters.json

Sinnoh's come from Platinum, Unova's from Black 2 and White 2 (averaged over the two; a Pokémon in
only one of them counts in that one), each place's tables kept as the game splits them (a cave's
floors, a route's halves). The result is committed, so the builder never needs the network.

The format is hoenn_encounters.json's (fetch_hoenn_encounters.py): place -> part -> method ->
{Pokémon: weight}, plus 'levels' {Pokémon: [lowest, highest]}. A place is PokeAPI's location name
without the region ("route-201" is "Route 201", "eterna-forest" is "Eterna Forest"); a part is
its area's name without the place ("1f", "b1f", "main" when it has one area). Weights are the
version's encounter rate (PokeAPI's max_chance) for that method. Methods: walk (and the dark,
rustling, shaking grass of Unova) -> land, surf (and its ripples) -> water, the rods -> fishing,
rock-smash, headbutt. The rustling grass, dust clouds, shadows and ripples ("-spots") only show up
now and then, so their Pokémon count a tenth (SPOT_SHARE): Audino and Excadrill stay rare.
"""
import json
import os
import sys
import time
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
API = 'https://pokeapi.co/api/v2/'
GAMES = {'sinnoh': ['platinum'], 'unova': ['black-2', 'white-2']}
METHODS = {'walk': 'land', 'dark-grass': 'land', 'grass-spots': 'land', 'cave-spots': 'land',
           'bridge-spots': 'land', 'yellow-flowers': 'land', 'purple-flowers': 'land', 'red-flowers': 'land',
           'rough-terrain': 'land', 'surf': 'water', 'super-rod-spots': 'fishing', 'surf-spots': 'water',
           'old-rod': 'fishing', 'good-rod': 'fishing', 'super-rod': 'fishing', 'rock-smash': 'rock smash',
           'headbutt': 'headbutt', 'headbutt-low': 'headbutt', 'headbutt-normal': 'headbutt',
           'headbutt-high': 'headbutt'}
SPOT_SHARE = 0.1
SPECIAL_NAMES = {'mr-mime': 'Mr. Mime', 'mime-jr': 'Mime Jr.', 'nidoran-f': 'Nidoran♀', 'nidoran-m': 'Nidoran♂',
                 'farfetchd': "Farfetch'd", 'ho-oh': 'Ho-Oh', 'porygon-z': 'Porygon-Z', 'basculin-red-striped': 'Basculin',
                 'basculin-blue-striped': 'Basculin', 'darmanitan-standard': 'Darmanitan', 'deerling': 'Deerling',
                 'wormadam-plant': 'Wormadam', 'shellos': 'Shellos', 'gastrodon': 'Gastrodon', 'unown': 'Unown'}


def get(url, tries=4):
    for i in range(tries):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers={'User-Agent': 'PokeVerse mapper'}),
                                        timeout=30) as r:
                return json.load(r)
        except Exception as e:  # noqa: BLE001 (retry anything: the API rate-limits now and then)
            if i == tries - 1:
                raise
            print('  retry %s (%s)' % (url, e), file=sys.stderr)
            time.sleep(2 + 3 * i)


def title(slug):
    return ' '.join(w.capitalize() if not w[:1].isdigit() else w.upper() for w in slug.split('-'))


def mon_name(slug):
    if slug in SPECIAL_NAMES:
        return SPECIAL_NAMES[slug]
    base = slug.split('-')[0] if slug not in ('ho-oh', 'porygon-z', 'jangmo-o', 'hakamo-o', 'kommo-o') else slug
    return base.capitalize()


def main():
    region = sys.argv[1]
    versions = GAMES[region]
    out = {}
    reg = get(API + 'region/' + region)
    for loc in reg['locations']:
        lname = loc['name']
        place = title(lname.replace(region + '-', '', 1) if lname.startswith(region + '-') else lname)
        ldata = get(loc['url'])
        for area in ldata['areas']:
            adata = get(area['url'])
            part = adata['name'][len(lname):].strip('-') or 'main'
            if part == 'area':
                part = 'main'
            tables = {}
            levels = {}
            for pe in adata['pokemon_encounters']:
                name = mon_name(pe['pokemon']['name'])
                for vd in pe['version_details']:
                    if vd['version']['name'] not in versions:
                        continue
                    by_method = {}
                    for ed in vd['encounter_details']:
                        m = METHODS.get(ed['method']['name'])
                        if not m:
                            continue
                        share = SPOT_SHARE if ed['method']['name'].endswith('-spots') else 1.0
                        by_method[m] = by_method.get(m, 0) + ed['chance'] * share
                        lo, hi = levels.get(name, (ed['min_level'], ed['max_level']))
                        levels[name] = (min(lo, ed['min_level']), max(hi, ed['max_level']))
                    for m, chance in by_method.items():
                        t = tables.setdefault(m, {})
                        t[name] = t.get(name, 0) + chance / len(versions)
            if not tables:
                continue
            # rates are summed over times of day and conditions: scale each method's table to 100
            for m, t in tables.items():
                total = sum(t.values())
                tables[m] = {k: round(v * 100.0 / total, 2) for k, v in sorted(t.items())}
            tables['levels'] = {k: list(v) for k, v in sorted(levels.items())}
            out.setdefault(place, {})[part] = tables
            print('%s / %s: %s' % (place, part, ', '.join('%s %d' % (m, len(t)) for m, t in tables.items()
                                                       if m != 'levels')))
    path = os.path.join(HERE, '%s_encounters.json' % region)
    with open(path, 'w', encoding='utf-8') as f:
        json.dump(out, f, indent=1, ensure_ascii=False, sort_keys=True)
    print('wrote %s: %d places' % (path, len(out)))


if __name__ == '__main__':
    main()
