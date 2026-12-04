#!/usr/bin/env python3
"""Patch notes for players, from the pull requests a deployment ships.

    patch-notes.py --repo GIToez/PokeVerse --from <old commit> --to <new commit> \
        --release <release id> --out draft.json [--date "December 4, 2026"]

Every pull request merged between the two commits may have a "## Players" section in its
description: short lines, one change each, in words players use ("Evolving no longer takes
moves away."). A pull request with no such section, or with "none" in it, is left out: server,
CI, test and tooling work never reaches players. See docs/changelogs/README.md.

Writes the Discord bot's draft ({"id", "title", "posts"}, each post under 2,000 characters)
to --out, or nothing when no pull request has player notes. Exits 0 either way; a problem
reaching GitHub exits 1 and the deployment carries on without patch notes.

Needs GH_TOKEN or GITHUB_TOKEN with read access to the repository's contents and pull requests.
"""
import argparse
import json
import os
import re
import sys
import urllib.error
import urllib.request

API = os.environ.get("GITHUB_API_URL", "https://api.github.com")
MAX_POST = 1900  # Discord allows 2,000
MAX_POSTS = 10
HEADER = "📋 **PokeVerse Patch Notes**"
MERGE_TITLE = re.compile(r"^Merge #(\d+)\b")
MERGE_BRANCH = re.compile(r"^Merge pull request #(\d+)\b")
SECTION = re.compile(r"^#{2,3}\s*players?\s*:?\s*$", re.IGNORECASE)
INLINE = re.compile(r"^\**players?\**\s*:\s*(.*)$", re.IGNORECASE)
NONE = re.compile(r"^(none|nothing|n/?a|-)\.?$", re.IGNORECASE)


def api(path, token):
    request = urllib.request.Request(API + path, headers={
        "Accept": "application/vnd.github+json",
        "Authorization": "Bearer " + token,
        "X-GitHub-Api-Version": "2022-11-28",
        "User-Agent": "pokeverse-patch-notes",
    })
    with urllib.request.urlopen(request, timeout=30) as response:
        return json.load(response)


def pull_numbers(repo, base, head, token):
    """The pull requests merged in base..head, oldest first."""
    numbers = []
    page = 1
    while True:
        data = api("/repos/%s/compare/%s...%s?per_page=100&page=%d" % (repo, base, head, page), token)
        commits = data.get("commits") or []
        for commit in commits:
            title = (commit.get("commit", {}).get("message") or "").splitlines()[0] if commit.get("commit") else ""
            match = MERGE_TITLE.match(title) or MERGE_BRANCH.match(title)
            if match:
                number = int(match.group(1))
            elif len(commit.get("parents") or []) > 1:
                continue
            else:
                # A squash merge or a direct commit: ask which pull request it belongs to.
                pulls = api("/repos/%s/commits/%s/pulls" % (repo, commit["sha"]), token)
                merged = [p for p in pulls if p.get("merged_at") and p.get("base", {}).get("ref") == "main"]
                if not merged:
                    continue
                number = merged[0]["number"]
            if number not in numbers:
                numbers.append(number)
        if len(commits) < 100 or page >= 10:
            return numbers
        page += 1


def player_notes(body):
    """The lines of a pull request's Players section, ready to post: "- " items, and headings
    (lines without a dash, like "🗺️ **Quests**") kept as they are. [] when there is no section
    or it says none."""
    lines = (body or "").replace("\r\n", "\n").split("\n")
    notes = []
    inside = False
    for line in lines:
        text = line.strip()
        if not inside:
            if SECTION.match(text):
                inside = True
                continue
            inline = INLINE.match(text)
            if inline and inline.group(1).strip():
                value = inline.group(1).strip()
                return [] if NONE.match(value) else ["- " + value]
            continue
        if text.startswith("#") or text.startswith("🤖") or text == "---":
            break
        if not text or text.startswith("<!--") or text in ("-", "*"):
            continue
        if NONE.match(re.sub(r"^[-*•]\s*", "", text)):
            return []
        if re.match(r"^[-*•]\s+", text):
            notes.append("- " + re.sub(r"^[-*•]\s+", "", text))
        else:
            notes.append(text)
    return notes


def build_posts(title, notes):
    """The notes as Discord posts under MAX_POST characters. A heading and its items stay in
    one post when they fit; a post is only split between lines."""
    blocks = []
    for note in notes:
        if len(note) > MAX_POST - 100:
            note = note[:MAX_POST - 101].rstrip() + "…"
        if note.startswith("- ") and blocks and blocks[-1][0] != "loose":
            blocks[-1][1].append(note)
        elif note.startswith("- "):
            blocks.append(("loose", [note]))
        else:
            blocks.append(("heading", [note]))
    posts = []
    header = current = "%s\n**%s**" % (HEADER, title)
    for kind, lines in blocks:
        text = ("\n\n" if kind == "heading" or current == header else "\n") + "\n".join(lines)
        if len(current) + len(text) <= MAX_POST:
            current += text
            continue
        if current:
            posts.append(current)
        current = ""
        for line in lines:  # a block bigger than one post goes line by line
            piece = ("\n" if current else "") + line
            if len(current) + len(piece) > MAX_POST:
                posts.append(current)
                current = line
            else:
                current += piece
    if current.strip():
        posts.append(current)
    return [re.sub(r"\n{3,}", "\n\n", post).strip() for post in posts if post.strip()][:MAX_POSTS]


def self_test():
    """Checks the parsing and splitting (run by scripts/live/rehearsal.sh)."""
    assert player_notes("x\n\n## Players\n- A.\n- B.\n\n🤖 Generated") == ["- A.", "- B."]
    assert player_notes("## Players\nnone\n") == []
    assert player_notes("## Players\n<!-- hint -->\n- \n") == []
    assert player_notes("No section") == []
    assert player_notes("Players: Shown.") == ["- Shown."]
    assert player_notes("## Players\n🗺️ **Quests**\n- Go there works.\n## Changes\n- internal") == ["🗺️ **Quests**", "- Go there works."]
    posts = build_posts("Today", ["- Loose."] + ["🧬 **H**"] + ["- item %d %s" % (i, "x" * 80) for i in range(60)])
    assert all(len(post) <= MAX_POST for post in posts) and len(posts) > 1, [len(p) for p in posts]
    assert posts[0].startswith(HEADER + "\n**Today**\n\n- Loose.")
    assert not any(post.rstrip().endswith("**H**") for post in posts)
    print("patch-notes.py self-test passed")


def main():
    if sys.argv[1:] == ["--self-test"]:
        self_test()
        return
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--repo", required=True)
    parser.add_argument("--from", dest="base", required=True)
    parser.add_argument("--to", dest="head", required=True)
    parser.add_argument("--release", required=True)
    parser.add_argument("--out", required=True)
    parser.add_argument("--date", help="title of the post; default today, e.g. December 4, 2026")
    parser.add_argument("--body-file", help="test: read pull request bodies from this JSON file ({number: body}) and numbers from --numbers")
    parser.add_argument("--numbers", help="test: comma-separated pull request numbers")
    args = parser.parse_args()

    if not re.match(r"^[A-Za-z0-9._-]{1,80}$", args.release):
        sys.exit("invalid release id")
    import datetime
    title = args.date or datetime.date.today().strftime("%B %-d, %Y")

    if args.body_file:
        with open(args.body_file, encoding="utf-8") as f:
            bodies = {int(k): v for k, v in json.load(f).items()}
        numbers = [int(n) for n in (args.numbers or "").split(",") if n]
        get_body = lambda n: bodies.get(n, "")
    else:
        token = os.environ.get("GH_TOKEN") or os.environ.get("GITHUB_TOKEN")
        if not token:
            sys.exit("patch notes: GH_TOKEN is not set")
        try:
            numbers = pull_numbers(args.repo, args.base, args.head, token)
        except (urllib.error.URLError, KeyError, ValueError) as e:
            sys.exit("patch notes: could not list the pull requests (%s)" % e)
        get_body = lambda n: api("/repos/%s/pulls/%d" % (args.repo, n), token).get("body") or ""

    # Items without a heading come first; items under the same heading in several pull
    # requests are posted together, in the order the headings first appear.
    loose, sections, seen = [], {}, set()
    for number in numbers:
        try:
            heading = None
            for note in player_notes(get_body(number)):
                if not note.startswith("- "):
                    heading = note
                    sections.setdefault(heading, [])
                    continue
                if note in seen:
                    continue
                seen.add(note)
                (sections[heading] if heading else loose).append(note)
        except (urllib.error.URLError, ValueError) as e:
            print("patch notes: skipped #%d (%s)" % (number, e), file=sys.stderr)
    notes = loose + [line for heading, items in sections.items() if items for line in [heading] + items]

    if not seen:
        print("Patch notes: no player-facing changes in %d pull request(s)" % len(numbers))
        return
    posts = build_posts(title, notes)
    with open(args.out, "w", encoding="utf-8") as f:
        json.dump({"id": args.release, "title": title, "posts": posts}, f, ensure_ascii=False)
    print("Patch notes: %d note(s) from %d pull request(s), %d post(s)" % (len(seen), len(numbers), len(posts)))


if __name__ == "__main__":
    main()
