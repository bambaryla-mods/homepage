#!/usr/bin/env python
"""Update the 'Other Bamba Mods' footer list on a mod site's index.html.

Usage: python update_footers.py <site/index.html> <self-slug>

Replaces the <ul> inside <div class="wrap other-mods"> with the current mod
list (all mods except the site's own) plus a homepage link at the top.
The mod list is the single source of truth for the homepage cards and every
site footer: keep it in sync with index.html in this repo.
"""
import re
import sys

HOMEPAGE = "https://bambaryla-mods.github.io/homepage/"
WS = "https://steamcommunity.com/sharedfiles/filedetails/?id={}"

# (slug, name, site-path or None, workshop-id or None)
MODS = [
    ("armors", "Armors For All Tech Levels", "AllBambaArmors", "3787547731"),
    ("guns", "Guns For All Tech Levels", "AllBambaGuns", "3782391721"),
    ("melee", "Melee Weapons For All Tech Levels", "AllBambaMelee", "3726524693"),
    ("turrets", "Turrets For All Tech Levels", "AllBambaTurrets", "3800286808"),
    ("beyond-our-reach", "Beyond Our Reach", "RimworldBeyondOurReach", "3844019895"),
    ("resource-generator-framework", "Resource Generator Framework", "ResourceGeneratorFramework", "3844014591"),
    ("expeditions", "Expeditions", "rimworldExpeditions", "3843741355"),
    ("tech-leveler", "Tech Leveler", "RimworldTechLeveler", "3828217997"),
    ("even-more-linkables", "Even More Linkables", "EvenMoreLinkables", "3536014093"),
    ("chemfuel-plus-ultra", "Vanilla Chemfuel Expanded Plus Ultra", "VanillaChemfuelExpandedPlusUltra", "3231387549"),
    ("comm-recruiter", "Comm Recruiter", "rimworldCommRecruiter", "3867512354"),
    ("outsourcing", "Outsourcing", "outsourcing", "3867476637"),
    ("bamba-loadout", "BambaLoadout", "BambaLoadout", "3866749002"),
    ("bambal-logistics", "Bambal Logistics", None, "3865879077"),
    ("stuffed-mechs", "Bamba Stuffed Mechanoids Reimagined", "bambaStuffedMechs", None),
    ("me-xenotypes", "Mass Effect Xenotypes", None, "3019599757"),
    ("m2ex", "EaW (Europe at War)", "m2ex-total-mod", None),
]


def li(slug, name, site, ws):
    if site and ws:
        return ('<li><a href="https://bambaryla-mods.github.io/{0}/">{1}</a> '
                '<a class="ws" href="{2}">Workshop</a></li>').format(site, name, WS.format(ws))
    if site:
        return '<li><a href="https://bambaryla-mods.github.io/{0}/">{1}</a></li>'.format(site, name)
    return '<li><a href="{0}">{1}</a></li>'.format(WS.format(ws), name)


def footer_items(self_slug):
    items = ['<li><a href="{0}"><strong>All Bamba mods</strong></a></li>'.format(HOMEPAGE)]
    items += [li(*m) for m in MODS if m[0] != self_slug]
    return items


def main():
    path, self_slug = sys.argv[1], sys.argv[2]
    html = open(path, encoding="utf-8").read()
    pattern = re.compile(r'(<div class="[^"]*other-mods[^"]*">.*?<ul>).*?(</ul>)', re.S)
    if not pattern.search(html):
        sys.exit("No other-mods footer found in " + path)
    items = footer_items(self_slug)
    def sub(m):
        return m.group(1) + "\n      " + "\n      ".join(items) + "\n    " + m.group(2)
    html = pattern.sub(sub, html, count=1)
    open(path, "w", encoding="utf-8", newline="\n").write(html)
    print("Updated footer in", path, "(self:", self_slug + ")")


if __name__ == "__main__":
    main()
