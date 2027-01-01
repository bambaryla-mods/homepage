#!/usr/bin/env bash
# Integrity check for the Bambaryla Mods homepage.
# 1. Every asset referenced by index.html exists.
# 2. Every external link matches the expected mod URLs exactly.
# 3. The font referenced by style.css exists, and the page has 17 cards / 30 buttons.
set -u
cd "$(dirname "$0")/.."
fail=0

# --- 1. asset references resolve ---
while IFS= read -r ref; do
  if [ ! -f "$ref" ]; then
    echo "MISSING asset: $ref"
    fail=1
  fi
done < <(grep -oE '(src|href)="assets/[^"]+"' index.html | sed 's/^[a-z]*="//;s/"$//')

# --- 1b. every card has an image, and every image is a real JPEG ---
imgs=$(grep -c 'src="assets/images/' index.html)
[ "$imgs" = 17 ] || { echo "Expected 17 card images, found $imgs"; fail=1; }
while IFS= read -r ref; do
  magic=$(head -c 2 "$ref" | od -An -tx1 | tr -d ' \n')
  [ "$magic" = "ffd8" ] || { echo "NOT A JPEG: $ref"; fail=1; }
done < <(grep -oE 'src="assets/images/[^"]+"' index.html | sed 's/^src="//;s/"$//')

# --- 2. external links are exactly the expected 20 ---
expected=(
  "https://steamcommunity.com/sharedfiles/filedetails/?id=3787547731"
  "https://bambaryla-mods.github.io/AllBambaArmors/"
  "https://steamcommunity.com/sharedfiles/filedetails/?id=3782391721"
  "https://bambaryla-mods.github.io/AllBambaGuns/"
  "https://steamcommunity.com/sharedfiles/filedetails/?id=3726524693"
  "https://bambaryla-mods.github.io/AllBambaMelee/"
  "https://steamcommunity.com/sharedfiles/filedetails/?id=3800286808"
  "https://bambaryla-mods.github.io/AllBambaTurrets/"
  "https://steamcommunity.com/sharedfiles/filedetails/?id=3844019895"
  "https://bambaryla-mods.github.io/RimworldBeyondOurReach/"
  "https://steamcommunity.com/sharedfiles/filedetails/?id=3844014591"
  "https://bambaryla-mods.github.io/ResourceGeneratorFramework/"
  "https://steamcommunity.com/sharedfiles/filedetails/?id=3843741355"
  "https://bambaryla-mods.github.io/rimworldExpeditions/"
  "https://steamcommunity.com/sharedfiles/filedetails/?id=3828217997"
  "https://bambaryla-mods.github.io/RimworldTechLeveler/"
  "https://steamcommunity.com/sharedfiles/filedetails/?id=3536014093"
  "https://bambaryla-mods.github.io/EvenMoreLinkables/"
  "https://steamcommunity.com/sharedfiles/filedetails/?id=3231387549"
  "https://steamcommunity.com/sharedfiles/filedetails/?id=3231387549"
  "https://bambaryla-mods.github.io/VanillaChemfuelExpandedPlusUltra/"
  "https://steamcommunity.com/sharedfiles/filedetails/?id=3867512354"
  "https://bambaryla-mods.github.io/rimworldCommRecruiter/"
  "https://steamcommunity.com/sharedfiles/filedetails/?id=3867476637"
  "https://bambaryla-mods.github.io/outsourcing/"
  "https://steamcommunity.com/sharedfiles/filedetails/?id=3866749002"
  "https://bambaryla-mods.github.io/BambaLoadout/"
  "https://steamcommunity.com/sharedfiles/filedetails/?id=3865879077"
  "https://bambaryla-mods.github.io/bambaStuffedMechs/"
  "https://steamcommunity.com/sharedfiles/filedetails/?id=3019599757"
  "https://bambaryla-mods.github.io/m2ex-total-mod/"
  "https://github.com/bambaryla-mods"
)
while IFS= read -r url; do
  found=0
  for e in "${expected[@]}"; do
    [ "$url" = "$e" ] && found=1 && break
  done
  if [ "$found" = 0 ]; then
    echo "UNEXPECTED link: $url"
    fail=1
  fi
done < <(grep -oE 'href="https?://[^"]+"' index.html | sed 's/^href="//;s/"$//')
for e in "${expected[@]}"; do
  grep -qF "href=\"$e\"" index.html || { echo "MISSING link: $e"; fail=1; }
done

# --- 3. font file, card and button counts ---
font=$(grep -oE 'url\("[^"]+\.ttf"\)' style.css | sed 's/^url("//;s/")$//')
if [ -z "$font" ] || [ ! -f "$font" ]; then
  echo "MISSING font file: $font"
  fail=1
fi
cards=$(grep -c 'class="card"' index.html)
btns=$(grep -c 'class="btn' index.html)
[ "$cards" = 17 ] || { echo "Expected 17 cards, found $cards"; fail=1; }
[ "$btns" = 30 ] || { echo "Expected 30 buttons, found $btns"; fail=1; }

# --- 3b. HTML comments must be balanced ---
opens=$(grep -o '<!--' index.html | wc -l)
closes=$(grep -o -- '-->' index.html | wc -l)
[ "$opens" = "$closes" ] || { echo "Unbalanced HTML comments: $opens openers, $closes closers"; fail=1; }

# --- 4. active update panels must be filled in ---
python - "$0" <<'PYEOF'
import re, sys
html = open('index.html', encoding='utf-8').read()
html = re.sub(r'<!--.*?-->', '', html, flags=re.S)  # commented-out templates are inactive
panels = re.findall(r'<details class="update">.*?</details>', html, flags=re.S)
for i, p in enumerate(panels, 1):
    date = re.search(r'<p class="update-date">\s*([^<]*?)\s*</p>', p)
    texts = re.findall(r'<p>([^<]*)</p>', p)
    filled_date = date and len(date.group(1)) >= 4 and date.group(1).lower() != 'date'
    filled_text = any(len(t.strip()) >= 10 and t.strip() != 'What changed.' for t in texts)
    if not (filled_date and filled_text):
        print('UPDATE PANEL %d IS EMPTY OR PLACEHOLDER' % i)
        sys.exit(1)
print('update panels: %d active, all filled in' % len(panels))
PYEOF
[ $? = 0 ] || fail=1

if [ "$fail" = 0 ]; then
  echo "PASS: all assets resolve, all links match the expected mod URLs, font present, 17 cards / 30 buttons."
else
  echo "FAIL"
fi
exit $fail
