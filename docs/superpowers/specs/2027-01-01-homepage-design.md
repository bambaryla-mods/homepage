# Bambaryla Mods Homepage — Design

## Intent

One central landing page for the Bamba mod collection, so anyone who finds one
mod can find them all. Today the only cross-linking is the "Other Bamba Mods"
footer on each mod site; the homepage becomes the hub that footer will point to.

## Goals

- Title **"Bambaryla Mods"** rendered in the fan-made RimWorld logo font
  (bundled TTF, loaded via `@font-face`, with a sensible serif fallback).
- Below it, a responsive grid of **10 cards**, one per mod:
  Armors / Guns / Melee / Turrets For All Tech Levels, Beyond Our Reach,
  Resource Generator Framework, Expeditions, Tech Leveler, Even More Linkables,
  Vanilla Chemfuel Expanded Plus Ultra.
- Each card: Workshop preview image, mod name, and two links — the mod's
  GitHub Pages site and its Steam Workshop page.
- Live at `https://bambaryla-mods.github.io/homepage/` via GitHub Pages
  (branch root, no build step).

## Non-goals

- No per-mod content — the mod sites cover that; cards just link out.
- No JavaScript frameworks, no static site generator, no build pipeline.
- Not an org-root site or custom domain (settled in conversation).

## Anti-goals

- Must not look like a generic template: it should read as a sibling of the
  existing hand-written mod sites (same palette variables and typography feel
  as CommRecruiter's `style.css`).

## Constraints

- Static `index.html` + `style.css` only, deployable by GitHub Pages as-is.
- Preview images bundled in `images/` (no hotlinking to steamcdn, which expires).
- The fan-made RimWorld font is a free community font; it is bundled, not
  hotlinked.

## Approaches considered

- **A. Hand-written static page** (chosen) — matches every other Bamba site,
  nothing to break, adding a mod is copy-pasting one card block.
- B. Data-driven JSON + JS render — easier to append entries, but markup only
  exists at runtime and it diverges from the existing sites' craft.
- C. Static site generator + Actions build — full templating, overkill for one
  page of ten cards.

## Details settled in conversation

- Mod list: the 10 from the CommRecruiter footer.
- Cards: image + name + GitHub Pages and Workshop links.
- Hosting: GitHub Pages on this repo.

## Left to the builder

- Exact grid behavior (min card width, hover treatment), image sizing and
  compression, favicon, footer wording.
- Dark mode via `prefers-color-scheme`, as the mod sites do.

## Update 2027-01-01: full mod list

Scope grew from the footer 10 to every published mod (settled with the author):
the original 10 plus Comm Recruiter, Outsourcing, BambaLoadout, Bambal Logistics
(Workshop only), Bamba Stuffed Mechanoids Reimagined (GitHub Pages only, not yet
on the Workshop), Mass Effect Xenotypes (Workshop only), and SS6.3 for M2EX (a
Medieval II: Total War guides site, GitHub Pages only). WD2 was excluded by the
author. Cards show the buttons that exist for each mod. Every mod site's
"Other Bamba Mods" footer now lists all mods minus itself plus a homepage link;
scripts/update_footers.py in this repo regenerates those footers from one list.

## Update 2027-01-01 (b): expandable update panels

Every card carries a native <details class="update"> "Latest update" panel at
its bottom. The panel ships commented out (inactive); when a mod gets an
update, the author uncomments the block in that card and fills in the date
and text. check.sh fails if an active panel is empty or still holds the
placeholder text.
