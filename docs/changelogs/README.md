# Player changelogs

## Patch notes after each deploy (automatic, reviewed by staff)

Every pull request has a **Players** section (`.github/pull_request_template.md`): what players
will see or notice, one short line each, or "none".

```markdown
## Players
- Evolving no longer takes moves away: Poliwhirl keeps Bubble Beam.
- The Buy Verse Orbs page shows PayPal's buttons again.
```

When Live server → `deploy` succeeds, `scripts/live/patch-notes.py` collects the Players lines
of every pull request between the release that was live and the new one, and the Discord bot
posts the draft in the private `#patch-notes-review` channel. A bot admin presses **Post** to
publish it in `#patch-notes`, or **Discard**. Nothing reaches players without that click.
Pull requests without a Players section, or with "none", are left out.

Writing the lines:

- Only what players see or notice in game, in plain words. No file names, commit names,
  server or CI details, tests, staff tools or art that isn't in the game yet.
- One change per line, short. Numbers players care about (levels, chances, times) are fine.
- A change that only ships with the client says so ("after the client update").

Turn it off with the repository variable `PATCH_NOTES=false`. The channels come from the bot's
setup (Live server → `discord-setup`, once).

## Hand-written changelogs

Every changelog posted to Discord is saved here, one file per post date (`YYYY-MM-DD.md`), as it
was published. The next changelog starts where the last one stopped.

- Each file says which commit on `main` it covers up to.
- The text is for players: only what they will see or notice in game. Staff tools, Discord bot
  setup, tests and art that isn't in the game yet stay out.
- Each post is in its own block, under Discord's 2,000-character limit, so it can be pasted as
  is.
- Post a changelog only once the client release and the server deploy it describes are out.
