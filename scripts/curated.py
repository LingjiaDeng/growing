"""Hand-picked product categories per milestone (the user's manual lists).

Reads growingivy-dev/references/manual-crafted/*milestone-product-category.csv:
one row per CDC milestone, with comma-separated terms in the "Outfit Edit" and
"Play Edit" columns. Each term maps to a catalog product type or category (TERMS),
and each edit is shown in the app as one group per type: every in-stock product
of that type (clothes only in a size for the age).

Used by make_shop_map.py. Curated milestones replace the automatic picks.
"""
import csv, re
from pathlib import Path

from outfits import variant_range

# term in the CSV -> (group title shown in the app, rule). Terms with the same
# title are merged into one group. Rule: product types and/or category leaf names.
TERMS = {
    "bodysuit":            ("Bodysuits & onesies", {"types": {"Bodysuit / Onesie", "Bodysuit"}}),
    "onesie":              ("Bodysuits & onesies", {"types": {"Bodysuit / Onesie", "Bodysuit"}}),
    "footie":              ("Footies",             {"types": {"Footie"}}),
    "swaddle":             ("Swaddles",            {"types": {"Swaddle Blanket"}}),
    "sleep sack":          ("Sleep sacks",         {"types": {"Sleep Sack"}}),
    "rattle":              ("Rattles",             {"types": {"Rattle"}, "leaves": {"Rattles"}}),
    "soft book/fabric book": ("Soft books",        {"types": {"Fabric Book"}}),
    "activity mat/play mat": ("Play mats",         {"leaves": {"Play Mats", "Play Mats & Gyms"}}),
    "baby gym":            ("Play mats",           {"leaves": {"Play Mats", "Play Mats & Gyms"}}),
    "kick and play":       ("Kick & play toys",    {"types": {"Kick Piano"}}),  # none in the catalog yet
}
OUTFIT_COL, PLAY_COL = "Outfit Edit", "Play Edit"

# group title -> one line shown under the title on its category page
BLURBS = {
    "Bodysuits & onesies": "Snap-on one-pieces that keep tummy time and diaper changes easy.",
    "Footies": "Cozy one-pieces with feet, so there are no socks to lose.",
    "Swaddles": "Soft, breathable wraps that help a little one feel snug and calm.",
    "Sleep sacks": "Wearable blankets for safe, cozy sleep without loose bedding.",
    "Rattles": "Easy-grip rattles to shake, listen to and follow with their eyes.",
    "Soft books": "Crinkly fabric books to look at, touch and talk about together.",
    "Play mats": "A soft, clean spot for tummy time and watching the world.",
    "Kick & play toys": "Toys that light up or play music when baby kicks.",
}


def age_months(label):
    """'2个月' -> 2, '1岁' -> 12, '18 months' -> 18."""
    n = int(re.search(r"\d+", label)[0])
    return n * 12 if ("岁" in label or "year" in label.lower()) else n


def terms(cell):
    return [t.strip().lower() for t in (cell or "").split(",") if t.strip()]


def matches(v, rule):
    leaf = v["Category"].split(" > ")[-1]
    return v["Product Type"] in rule.get("types", ()) or leaf in rule.get("leaves", ())


def fits(v, age):
    """Clothes must come in a size for age..age+3 months; a sized item we can't parse is left out."""
    if "apparel" not in v["Category"].lower():
        return True
    r = variant_range(v) or title_range(v["Product Name"])
    if r is None:
        return False
    return not (r[1] < age or r[0] > age + 3)


def title_range(name):
    if m := re.search(r"(\d+)-(\d+)\s*M\b", name):
        return int(m[1]), int(m[2])
    return None


def groups_for(cell, age, variants, product_json, unknown):
    """One edit cell -> [{"title", "products"}], best stocked first within each group."""
    order, rules = [], {}
    for t in terms(cell):
        if t not in TERMS:
            unknown.add(t)
            continue
        title, rule = TERMS[t]
        if title not in rules:
            order.append(title)
            rules[title] = rule
    out = []
    for title in order:
        stock = {}
        for v in variants:
            if not matches(v, rules[title]) or not fits(v, age):
                continue
            try:
                inv = int(v["Inventory (all locations)"] or 0)
            except ValueError:
                continue
            if inv > 0:
                p = stock.setdefault(v["Website URL"], dict(v, inv=0))
                p["inv"] += inv
        products = sorted(stock.values(), key=lambda p: -p["inv"])
        out.append({"title": title, "blurb": BLURBS.get(title, ""),
                    "products": [product_json(p) for p in products]})
    return out


def load(dev, by_key, norm, variants, product_json):
    """-> ({milestone id: {"playGroups", "outfitGroups"}}, problems)"""
    out, problems, unknown = {}, [], set()
    for path in sorted((dev / "references/manual-crafted").glob("*milestone-product-category.csv")):
        for row in csv.DictReader(open(path, encoding="utf-8-sig")):
            age = age_months(row["月龄"])
            text = norm(row["CDC 原文（English）"])
            mid = next((i for (a, _, t), i in by_key.items() if a == age and t == text), None)
            if not mid:
                problems.append(f"{path.name}: no app milestone for {age}m '{row['CDC 原文（English）']}'")
                continue
            out[mid] = {
                "playGroups": groups_for(row[PLAY_COL], age, variants, product_json, unknown),
                "outfitGroups": groups_for(row[OUTFIT_COL], age, variants, product_json, unknown),
            }
    problems += [f"unknown term (add it to TERMS in scripts/curated.py): {t}" for t in sorted(unknown)]
    return out, problems
