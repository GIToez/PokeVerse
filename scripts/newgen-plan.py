#!/usr/bin/env python3
"""Plan for the Pokemon after #493: the ones with a walk sprite (scripts/data/newgen-sprites.json).

Writes scripts/data/newgen-plan.json, which scripts/newgen-import.py reads, and
docs/newgen-pokemon.md, the list to check. Built on scripts/gen4-plan.py, with these changes:

- Base stats and types are PokeAPI's (Gen 7 for #494-807; later Pokemon have their own games').
- A level-up evolution is at its official level, like Gen 1 to 4 now. Other evolutions keep the
  Gen 4 rules: stone and held-item evolutions keep the item if the game has it, trades and
  friendship become a level (30, 35 in three-stage lines, 50 for a second evolution). An evolution
  whose item the game doesn't have, or into a Pokemon with no sprite yet, is left out and listed.
- Evolutions from a regional form (Galarian Meowth into Perrserker...) are left out: the game
  has no regional forms, so these Pokemon are first forms here.
- New last forms of Pokemon we have (Annihilape after Primeape...) follow the Gen 4 rule: level
  40 after a one-stage Pokemon, 60 after a middle one.
- Level-up moves are not set here: scripts/make-pokemon-moves.py gives every species its official
  list after the import.

Usage: scripts/newgen-plan.py [--cache DIR]
"""
import argparse
import importlib.util
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITES = os.path.join(ROOT, 'scripts', 'data', 'newgen-sprites.json')
LAST = 1025

spec = importlib.util.spec_from_file_location('gen4_plan', os.path.join(ROOT, 'scripts', 'gen4-plan.py'))
G = importlib.util.module_from_spec(spec)
spec.loader.exec_module(G)

# Our ITEMS constants by PokeAPI item name (config/pokemon.lua). Other items aren't in the game.
ITEMS = {
    'fire-stone': 'FIRE_STONE', 'leaf-stone': 'LEAF_STONE', 'moon-stone': 'MOON_STONE',
    'sun-stone': 'SUN_STONE', 'thunder-stone': 'THUNDERSTONE', 'water-stone': 'WATER_STONE',
    'up-grade': 'UPGRADE', 'dragon-scale': 'DRAGON_SCALE', 'kings-rock': 'KINGS_ROCK',
    'metal-coat': 'METAL_COAT', 'soothe-bell': 'SOOTHE_BELL', 'deep-sea-tooth': 'DEEPSEATOOTH',
    'deep-sea-scale': 'DEEPSEASCALE', 'prism-scale': 'PRISM_SCALE', 'shiny-stone': 'SHINY_STONE',
    'dusk-stone': 'DUSK_STONE', 'dawn-stone': 'DAWN_STONE', 'ice-stone': 'ICE_STONE',
    'oval-stone': 'OVAL_STONE', 'razor-claw': 'RAZOR_CLAW', 'razor-fang': 'RAZOR_FANG',
    'electirizer': 'ELECTIRIZER', 'magmarizer': 'MAGMARIZER', 'protector': 'PROTECTOR',
    'reaper-cloth': 'REAPER_CLOTH', 'dubious-disc': 'DUBIOUS_DISC',
}
# Evolutions by place: the stone newer games use instead.
PLACE_ITEMS = {'crabominable': 'ice-stone', 'vikavolt': 'thunder-stone'}
# Only from a regional form, which the game doesn't have.
REGIONAL_ONLY = {'perrserker', 'sirfetchd', 'mr-rime', 'obstagoon', 'cursola', 'runerigus',
                 'sneasler', 'overqwil', 'clodsire'}
STARTERS = {'snivy', 'tepig', 'oshawott', 'chespin', 'fennekin', 'froakie', 'rowlet', 'litten',
            'popplio', 'grookey', 'scorbunny', 'sobble', 'sprigatito', 'fuecoco', 'quaxly'}
PSEUDO = {'deino', 'goomy', 'jangmo-o', 'dreepy', 'frigibax'}


def game_name(name):
    """The game's spelling: plain letters, no apostrophes or colons (like Farfetchd)."""
    name = name.replace('é', 'e').replace('’', '').replace("'", '').replace(':', '')
    assert all(c.isascii() for c in name), name
    return name


class Plan(G.Plan):
    def sp(self, slug):
        info = super().sp(slug)
        info['name'] = game_name(info['name'])
        return info

    def __init__(self, api, numbers):
        super().__init__(api)
        self.numbers = numbers
        self.left_out = []

    def imported(self, slug):
        n = self.sp(slug)['s']['id']
        return n in self.numbers or n <= 493

    def build(self):
        lines, seen = [], set()
        for n in sorted(self.numbers):
            slug = self.api.get('pokemon-species/%d' % n)['name']
            if slug in seen:
                continue
            root = self.chain(slug)
            if root['species']['name'] in seen:
                root = {'species': {'name': slug}, 'evolves_to': []}
            line = self.line(root)
            if not any(x['slug'] == slug for x in line):
                # cut off from its line by a Pokemon with no sprite (Unfezant after Tranquill)
                line = self.line(self.find(self.chain(slug), slug))
            lines.append(line)
            seen.update(x['slug'] for x in line)
        return lines

    def find(self, node, slug):
        if node['species']['name'] == slug:
            return node
        for e in node['evolves_to']:
            found = self.find(e, slug)
            if found:
                return found
        return None

    def line(self, root):
        nodes = []

        def keep(parent, e):
            child = e['species']['name']
            if not e['evolution_details'] or self.sp(child)['s']['id'] > LAST:
                return False
            if child in REGIONAL_ONLY:
                self.left_out.append((self.sp(child)['name'], 'evolves only from a regional form'))
                return False
            if not self.imported(child):
                if self.sp(child)['s']['id'] > 493:
                    self.left_out.append((self.sp(child)['name'], 'no walk sprite yet'))
                return False
            return True

        def walk(node, parent, depth):
            slug = node['species']['name']
            nodes.append({'slug': slug, 'parent': parent, 'depth': depth, 'node': node})
            if not self.imported(slug):
                return
            for e in node['evolves_to']:
                if keep(slug, e):
                    walk(e, slug, depth + 1)
        walk(root, None, 0)
        # the start of a line we skip (a Pokemon with no sprite) drops out, its evolutions start their own line
        if not self.imported(nodes[0]['slug']):
            first = nodes[0]
            nodes = [x for x in nodes if x is not first]
            for x in nodes:
                if x['parent'] == first['slug']:
                    x['parent'] = None
            if not nodes:
                return []
            base = min(x['depth'] for x in nodes)
            for x in nodes:
                x['depth'] -= base
        for x in nodes:
            x['node'] = dict(x['node'], evolves_to=[e for e in x['node']['evolves_to']
                                                    if any(y['slug'] == e['species']['name'] for y in nodes)])
        by = {x['slug']: x for x in nodes}
        for x in nodes:
            info = self.sp(x['slug'])
            x['name'] = info['name']
            x['gen4'] = info['s']['id'] > 493  # "new": what this plan adds
            x['ours'] = self.ours.get(info['name'])
            x['baby'] = info['s']['is_baby']
            x['legend'] = info['s']['is_legendary'] or info['s']['is_mythical']
            x['mythical'] = info['s']['is_mythical']
            x['children'] = [e['species']['name'] for e in x['node']['evolves_to']]
        stages = 1 + max(x['depth'] for x in nodes) - (1 if nodes[0]['baby'] else 0)
        pseudo = nodes[0]['slug'] in PSEUDO
        starter = nodes[0]['slug'] in STARTERS
        for x in nodes:
            x['stages'] = stages
            if x['parent']:
                x['evolve'] = self.evolution(by[x['parent']], x, stages, pseudo, starter, by)
        for x in nodes:
            x['skills'] = x['ours']['skills'] if x['ours'] else [('Tackle', 1)]
            x['chance'] = self.chance(x, by, stages, pseudo)
        return nodes

    def detail(self, x):
        details = x['node']['evolution_details']
        return (next((d for d in details if d.get('min_level')), None)
                or next((d for d in details if d.get('item') or d.get('held_item')), None)
                or (details[0] if details else {}))

    def evolution(self, parent, x, stages, pseudo, starter, by):
        d = self.detail(x)
        if d.get('min_level') and not (d.get('item') or d.get('held_item')):
            note = ''
            if d.get('gender'):
                note = 'official: %s only' % ('female' if d['gender'] == 1 else 'male')
            return {'level': d['min_level'], 'items': [], 'time': None, 'note': note, 'random': False}
        item = (d.get('item') or {}).get('name') or (d.get('held_item') or {}).get('name') or PLACE_ITEMS.get(x['slug'])
        siblings = [by[c] for c in parent['children'] if c != x['slug']]
        old_sibling = next((s for s in siblings if s['ours'] and parent['ours']), None)
        stage = parent['depth'] - (1 if by[next(iter(by))]['baby'] else 0)
        if parent['ours'] and old_sibling:
            level = next(lv for name, lv in parent['ours']['evolutions'] if name == old_sibling['name'])
        elif parent['ours'] and not parent['ours']['evolutions']:
            level = 60 if parent['parent'] or self.sp(parent['slug'])['s']['evolves_from_species'] else 40
        elif pseudo:
            level = 40 if stage == 0 else 60
        elif stage >= 1:
            level = 55 if starter else 50
        else:
            level = 35 if stages >= 3 else 30
        how = d.get('trigger', {}).get('name', '')
        note = 'official: %s' % (('trade' if how == 'trade' else how.replace('-', ' ')) or 'other')
        if d.get('known_move') or d.get('known_move_type'):
            note = 'official: knows %s' % ((d.get('known_move') or d.get('known_move_type'))['name'])
        items = []
        if item:
            if item not in ITEMS:
                return {'level': level, 'items': [], 'time': None, 'note': note, 'random': False,
                        'missingItem': item}
            items = [ITEMS[item]]
            note = ''
        time = {'day': 'DAY', 'night': 'NIGHT'}.get(d.get('time_of_day') or '')
        return {'level': level, 'items': items, 'time': time if items else None, 'note': note, 'random': False}

    def chance(self, x, by, stages, pseudo):
        c = super().chance(x, by, stages, pseudo)
        return c


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--cache', default='/tmp/pokeapi-cache')
    args = ap.parse_args()
    numbers = {int(k) for k in json.load(open(SPRITES))}
    plan = Plan(G.Api(args.cache), numbers)
    lines = [line for line in plan.build() if line]

    data, md, old_changes = [], [], []
    for line in lines:
        by = {x['slug']: x for x in line}
        for x in line:
            evolve = x.get('evolve')
            missing = evolve.pop('missingItem', None) if evolve else None
            if missing:
                plan.left_out.append(('%s from %s' % (x['name'], by[x['parent']]['name']),
                                      'needs %s, which the game doesn\'t have' % missing))
            if not x['gen4']:
                if x['parent'] is None and any(by[c]['gen4'] for c in x['children']):
                    pass
                continue
            row = {'number': plan.sp(x['slug'])['s']['id'], 'name': x['name'], 'types': plan.types(x['slug']),
                   'stats': plan.stats(x['slug']), 'chance': x['chance'], 'skills': x['skills'],
                   'from': by[x['parent']]['name'] if x['parent'] else None,
                   'evolve': None if missing else evolve, 'legendary': x['legend'], 'baby': x['baby'],
                   'evolvesTo': [by[c]['name'] for c in x['children']
                                 if not by[c].get('evolve', {}).get('missingItem')]}
            data.append(row)
            if row['from'] and not by[x['parent']]['gen4'] and row['evolve']:
                old_changes.append('- %s: add %s at %s' % (row['from'], row['name'], G.describe_evolve(row['evolve'])))
        md.append(line)
    # an evolution left out for a missing item doesn't link the two
    names = {r['name'] for r in data}
    for r in data:
        if r['from'] and r['evolve'] is None:
            r['from'] = None
    data.sort(key=lambda r: r['number'])
    assert len(data) == len(numbers), (len(data), len(numbers), sorted(numbers - {r['number'] for r in data}))

    out = ['# New Pokémon after #493: stats, evolutions and catch chance', '',
           'Generated by `scripts/newgen-plan.py` for every Pokémon with a walk sprite',
           '([missing-pokemon-sprites.md](missing-pokemon-sprites.md)). Base stats and types are PokeAPI\'s.',
           'Level-up evolutions are at their official level; the others follow the Gen 4 rules',
           '([gen4-levels-and-moves.md](gen4-levels-and-moves.md)). Level-up moves are the official ones,',
           'set by `scripts/make-pokemon-moves.py`.', '',
           '## Left out', '']
    out += ['- %s: %s' % (a, b) for a, b in sorted(set(plan.left_out))] + ['']
    out += ['## Changes to Pokémon we have', ''] + (old_changes or ['None.']) + ['']
    out += ['## The list', '', '| # | Pokémon | Types | HP/Atk/Def/SpA/SpD/Spe | Catch | Evolves from |',
            '|---|---|---|---|---|---|']
    for r in data:
        st = r['stats']
        frm = ''
        if r['from']:
            frm = '%s at %s' % (r['from'], G.describe_evolve(r['evolve']))
            if r['evolve']['note']:
                frm += ' (%s)' % r['evolve']['note']
        out.append('| %d | %s%s | %s | %d/%d/%d/%d/%d/%d | %d | %s |' % (
            r['number'], r['name'], ' (legendary)' if r['legendary'] else '', '/'.join(t.title() for t in r['types']),
            st['hp'], st['atk'], st['def'], st['spAtk'], st['spDef'], st['speed'], r['chance'], frm))
    open(os.path.join(ROOT, 'docs', 'newgen-pokemon.md'), 'w').write('\n'.join(out) + '\n')
    json.dump(data, open(os.path.join(ROOT, 'scripts', 'data', 'newgen-plan.json'), 'w'), indent=1)
    print('%d Pokemon, %d lines, %d left out, %d changes to ours' % (len(data), len(md), len(set(plan.left_out)), len(old_changes)))


if __name__ == '__main__':
    main()
