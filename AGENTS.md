# AGENTS

The Bambaryla Mods homepage: a static grid of mod cards at
https://bambaryla-mods.github.io/homepage/, deployed by GitHub Pages from
`main` — no build step.

## Adding a mod

1. Add a card to `index.html` (image in `assets/images/`, Workshop and GitHub
   Pages buttons where they exist) and the entry to `MODS` in
   `scripts/update_footers.py` — that list is the single source of truth.
2. Update the counts and the expected-URL list in `scripts/check.sh`.
3. Run `bash scripts/check.sh` — it must pass before any push.
4. Run `python scripts/update_footers.py <mod-site-index.html> <self-slug>`
   on every mod site's footer (each site lists all mods minus itself).
5. Commit and push; GitHub Pages deploys on push.

## Latest update panels

Each card carries a commented-out `<details class="update">` template.
When a mod updates, uncomment that card's block, fill in
`<p class="update-date">` and the text, run `scripts/check.sh`, push.
The check fails on an empty or placeholder panel and on unbalanced HTML
comments. Update text always comes from the mod's author — never invent it.
