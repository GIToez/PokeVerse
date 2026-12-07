#!/usr/bin/env python3
"""Sets every species' level-up moves (skills in core/server/data/lib/ps/config/pokemon/*.lua) to the
official ones: the Ultra Sun / Ultra Moon level-up list from PokeAPI, at the official levels. Pokemon
that aren't in Ultra Sun / Ultra Moon (#808 on) take Sword / Shield's list, or Scarlet / Violet's.

    git clone --depth 1 https://github.com/PokeAPI/pokeapi /tmp/pokeapi
    python3 scripts/make-pokemon-moves.py /tmp/pokeapi/data/v2/csv

- "Tackle" stays first, at level 1, for every Pokemon: it is the game's fallback move.
- Only moves the game has (lib/ps/config/moves/*.lua) are given; the official moves it lacks are
  listed in docs/missing-moves.md. Run this again after adding one of them.
- Moves a Pokemon knows on evolving (level 0 in the data) are level 1 here.
- A Pokemon keeps the moves of the Pokemon it evolved from: an evolved species also gets the
  level-up moves of every earlier stage that it doesn't learn itself, at the level that stage
  learns them. (Officially Raichu learns four moves, because it kept Pikachu's; here a Pokemon's
  moves are its species' list, so the list has to hold them.) The moves bar has 24 slots: a list
  longer than that (Flygon, Gallade, Vibrava) drops the earliest kept moves until it fits.
  A move that the species and an earlier stage both learn is learned at the earlier of the two
  levels, so evolving never takes a move away (Poliwag learns Bubble Beam at 25, Poliwhirl at 27:
  Poliwhirl has it from 25).
- Every species the game has, by its own name (numbers with no config are not in the game yet); Smeargle (Sketch slots) and Ditto (Transform) keep their
  special lists, and custom Pokemon (Chartle, Mega and Boss forms...) are not touched. Shiny and
  event versions copy their species.
- TM and egg moves are other lists (learnableTms, eggMoves) and are not changed.
"""
import collections
import csv
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CONFIG = os.path.join(ROOT, "core/server/data/lib/ps/config")
VERSION_GROUPS = ("18", "20", "25")  # ultra-sun-ultra-moon (the generation the stats follow), then sword-shield, scarlet-violet
LAST = 1025
GAME_NAMES = {29: "Nidorana", 32: "Nidorano", 83: "Farfetchd"}  # where the game's name differs
SPELLINGS = {"feintattack": "faintattack", "highjumpkick": "hijumpkick", "visegrip": "vicegrip"}  # official -> game
SKIP = {"Smeargle", "Ditto"}
FIRST = "Tackle"
SLOTS = 24  # the moves bar: two rows of 12


def game_name(name):
    """The game's spelling of a species after #493: no apostrophes, colons or accents (Sirfetchd)."""
    return name.replace("é", "e").replace("’", "").replace("'", "").replace(":", "")


def norm(name):
    return re.sub(r"[^a-z0-9]", "", name.lower())


def read(path):
    with open(path, encoding="latin-1", newline="") as f:
        return f.read()


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    api = sys.argv[1]
    rows = lambda name: csv.DictReader(open(os.path.join(api, name), encoding="utf-8"))

    game_moves = {}
    for name in os.listdir(os.path.join(CONFIG, "moves")):
        m = re.search(r'^MOVES\["([^"]+)"\]', read(os.path.join(CONFIG, "moves", name)), re.M)
        if m:
            game_moves[norm(m.group(1))] = m.group(1)

    move_names = {r["move_id"]: r["name"] for r in rows("move_names.csv") if r["local_language_id"] == "9"}
    species = {int(r["pokemon_species_id"]): game_name(r["name"]) for r in rows("pokemon_species_names.csv")
               if r["local_language_id"] == "9" and int(r["pokemon_species_id"]) <= LAST}
    species.update(GAME_NAMES)

    by_group = collections.defaultdict(lambda: collections.defaultdict(dict))  # group -> number -> move -> (level, order)
    for r in rows("pokemon_moves.csv"):
        number = int(r["pokemon_id"])
        if number > LAST or r["version_group_id"] not in VERSION_GROUPS or r["pokemon_move_method_id"] != "1":
            continue
        move = move_names[r["move_id"]]
        key = (max(int(r["level"]), 1), int(r["order"] or 0))
        moves = by_group[r["version_group_id"]][number]
        if move not in moves or key < moves[move]:
            moves[move] = key
    learn = collections.defaultdict(dict)  # number -> official move -> (level, order), from the first game that has it
    for number in range(1, LAST + 1):
        group = next((g for g in VERSION_GROUPS if by_group[g].get(number)), None)
        if group:
            learn[number] = dict(by_group[group][number])

    # earlier stages' moves, at their level: the ones the species doesn't learn itself, and the ones it
    # learns later than they did
    parent = {int(r["id"]): int(r["evolves_from_species_id"]) for r in rows("pokemon_species.csv")
              if r["evolves_from_species_id"] and int(r["id"]) <= LAST}
    own = {number: dict(moves) for number, moves in learn.items()}
    kept = collections.defaultdict(set)
    for number in range(1, LAST + 1):
        stage = parent.get(number)
        while stage:
            for move, key in own.get(stage, {}).items():
                if move not in own.get(number, {}):
                    if move not in learn[number] or key < learn[number][move]:
                        learn[number][move] = key
                        kept[number].add(move)
                elif key[0] < learn[number][move][0]:
                    learn[number][move] = (key[0], learn[number][move][1])
            stage = parent.get(stage)

    files = {}
    for name in sorted(os.listdir(os.path.join(CONFIG, "pokemon"))):
        if name.endswith(".lua"):
            path = os.path.join(CONFIG, "pokemon", name)
            text = read(path)
            for m in re.finditer(r'^POKEMON\["([^"]+)"\]\s*=\s*\{', text, re.M):
                files[m.group(1)] = path

    missing = collections.defaultdict(list)
    trimmed = []
    changed = 0
    for number in range(1, LAST + 1):
        name = species[number]
        if name in SKIP:
            continue
        if name not in files:
            if number <= 493:
                sys.exit("no config for %s (#%d)" % (name, number))
            continue  # not in the game yet
        skills = [(FIRST, 1)]
        for move, (level, _) in sorted(learn[number].items(), key=lambda item: item[1]):
            key = norm(move)
            key = SPELLINGS.get(key, key)
            if key not in game_moves:
                missing[move].append(name)
            elif game_moves[key] != FIRST:
                skills.append((game_moves[key], level))
        while len(skills) > SLOTS:  # the earliest move kept from an earlier stage goes first
            drop = next((s for s in skills[1:] if any(norm(m) in (norm(s[0]), ) or SPELLINGS.get(norm(m)) == norm(s[0])
                                                        for m in kept[number])), None)
            if not drop:
                sys.exit("%s has more than %d moves of its own" % (name, SLOTS))
            skills.remove(drop)
            trimmed.append("%s: %s" % (name, drop[0]))
        line = "skills = { %s }," % ", ".join('"%s", %d' % skill for skill in skills)
        text = read(files[name])
        start = re.search(r'^POKEMON\["%s"\]\s*=\s*\{' % re.escape(name), text, re.M).end()
        block = re.compile(r"skills\s*=\s*\{[^}]*\},?")
        found = block.search(text, start)
        if not found or "\nPOKEMON[" in text[start:found.start()]:
            sys.exit("no skills line for %s" % name)
        new = text[:found.start()] + line + text[found.end():]
        if new != text:
            changed += 1
            with open(files[name], "w", encoding="latin-1", newline="") as f:
                f.write(new)

    out = ["# Official moves the game doesn't have yet", "",
           "Level-up moves of the official lists (Ultra Sun / Ultra Moon, or the Pokemon's own game after #807) that no file in `lib/ps/config/moves/` makes, so",
           "`scripts/make-pokemon-moves.py` can't give them. Add the move, then run the script again.", "",
           "| Move | Pokemon that learn it | |", "|---|---|---|"]
    for move, names in sorted(missing.items(), key=lambda item: (-len(item[1]), item[0])):
        shown = ", ".join(names[:8]) + (" and %d more" % (len(names) - 8) if len(names) > 8 else "")
        out.append("| %s | %d | %s |" % (move, len(names), shown))
    with open(os.path.join(ROOT, "docs/missing-moves.md"), "w") as f:
        f.write("\n".join(out) + "\n")
    if trimmed:
        print("dropped to fit %d slots: %s" % (SLOTS, ", ".join(trimmed)))
    print("%d species changed; %d official moves missing (%d entries) -> docs/missing-moves.md"
          % (changed, len(missing), sum(len(v) for v in missing.values())))


if __name__ == "__main__":
    main()
