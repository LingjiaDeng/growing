"""Outfit Edit: clothes to wear for each CDC milestone, sized for the child's age.

Each milestone gets a theme (what it's like to wear for that skill) and the
catalog's in-stock apparel of that theme, in a size that fits at that age.
Used by make_shop_map.py.
"""
import re

# theme -> (note shown in the app, product types; None = by age, see EVERYDAY_*)
THEMES = {
    "floor":   ("Stretchy one-pieces that move with tummy time, reaching and rolling.",
                {"Romper", "Bodysuit / Onesie", "Footie", "Leggings", "Jumpsuit", "Sleepsuit", "Coverall"}),
    "crawl":   ("Soft-knee bottoms and grippy crawlers for scooting and pulling up.",
                {"Leggings", "Joggers", "Pants", "Romper", "Jumpsuit", "First Steps & Crawlers", "Socks"}),
    "steps":   ("Flexible first-walker shoes and grippy socks for wobbly first steps.",
                {"First Steps & Crawlers", "Sneakers", "Socks"}),
    "active":  ("Sneakers and easy-move bottoms for running, climbing and jumping.",
                {"Sneakers", "Joggers", "Sweatpants", "Shorts", "Leggings"}),
    "feeding": ("Bibs for messy, happy self-feeding.", {"Bib"}),
    "dressing":("Pull-on pants and open-front layers they can manage themselves.",
                {"Joggers", "Sweatpants", "Leggings", "Pants", "Jacket", "Cardigan", "Vest"}),
    "buttons": ("Cardigans and shirts with buttons for little fingers to practise on.",
                {"Cardigan", "Shirt", "Blouse"}),
    "pretend": ("Twirly dresses, tutus and hats for dress-up and showtime.",
                {"Dress", "Tutu", "Skirt", "Hat", "Sun Hat", "Sunglasses"}),
    "outdoor": ("Playground-ready layers, rain boots and sun hats for playing with friends.",
                {"Jacket", "Coat", "Rain Boots", "Sun Hat", "Sneakers", "Vest"}),
    "socks":   ("Pairs of socks to sort and match, a perfect first chore.", {"Socks", "Knee Socks"}),
    "cozy":    ("Soft, cozy layers made for cuddles and comfort.",
                {"Footie", "Pajama", "Sleepwear", "Sleep Sack", "Sweater", "Cardigan"}),
    "everyday":("Comfy everyday outfits in their size.", None),
}
EVERYDAY_BABY = {"Romper", "Bodysuit / Onesie", "Two-piece Set", "Footie"}
EVERYDAY_KID = {"Two-piece Set", "T-shirt", "Sweatshirt", "Joggers", "Dress", "Pants", "Long Sleeve Top"}
ONE_SIZE_OK = {"Bib", "Sunglasses", "Hat", "Sun Hat"}

MILESTONE_THEME = {}
for theme, ids in {
    "floor":   "2m-cognitive-2 2m-movement-1 2m-movement-2 2m-movement-3 4m-cognitive-2 4m-movement-1 "
               "4m-movement-2 4m-movement-3 4m-movement-5 6m-movement-1 6m-movement-2 6m-movement-3 "
               "9m-movement-2 9m-movement-4",
    "crawl":   "9m-movement-1 12m-movement-1 12m-movement-2",
    "steps":   "15m-movement-1 18m-movement-1",
    "active":  "18m-movement-6 24m-movement-1 24m-movement-2 24m-movement-3 30m-movement-3 "
               "48m-movement-1 60m-movement-2",
    "feeding": "4m-cognitive-1 4m-movement-4 6m-cognitive-1 6m-cognitive-3 9m-movement-3 12m-movement-3 "
               "12m-movement-4 15m-movement-2 18m-movement-3 18m-movement-4 18m-movement-5 "
               "24m-movement-4 36m-movement-3 48m-movement-2",
    "dressing":"18m-social-5 30m-movement-2 36m-movement-2",
    "buttons": "48m-movement-3 60m-movement-1",
    "pretend": "30m-cognitive-1 48m-social-1 60m-social-2",
    "outdoor": "30m-social-1 36m-social-2 48m-social-2 48m-social-4",
    "socks":   "60m-social-3",
    "cozy":    "2m-social-1 15m-social-4 15m-social-5 36m-social-1 48m-social-3",
}.items():
    for mid in ids.split():
        MILESTONE_THEME[mid] = theme

# EU shoe size -> months it usually fits; US toddler -> EU.
EU = {16: (0, 6), 17: (3, 9), 18: (6, 12), 19: (9, 15), 20: (12, 18), 21: (15, 24), 22: (18, 27),
      23: (24, 33), 24: (27, 36), 25: (30, 42), 26: (36, 48), 27: (42, 54), 28: (48, 60),
      29: (54, 66), 30: (60, 72), 31: (66, 78), 32: (72, 84)}
US_TO_EU = {1: 16, 2: 17, 3: 18, 4: 19, 5: 20, 6: 22, 7: 23, 8: 24, 9: 26, 10: 27, 11: 28, 12: 30, 13: 31}
# body height (cm) -> age in months
CM = [(50, 0), (56, 1), (62, 3), (68, 6), (74, 9), (80, 12), (86, 18), (92, 24), (98, 36),
      (104, 48), (110, 60), (116, 72), (122, 84), (128, 96)]

def cm_months(cm):
    for (c0, m0), (c1, m1) in zip(CM, CM[1:]):
        if cm <= c1:
            return m0 + (m1 - m0) * max(0, cm - c0) / (c1 - c0)
    return 120

def eu_range(a, b):
    lo, hi = EU.get(a), EU.get(b)
    return (lo[0], hi[1]) if lo and hi else None

def size_months(part, is_shoe):
    """One variant option ('12-18M', '2T', '19 (US 4)', '92/98'...) -> (from, to) months, or None."""
    p = part.strip()
    if m := re.fullmatch(r"(\d+)-(\d+)\s*M", p): return int(m[1]), int(m[2])
    if m := re.fullmatch(r"(\d+)\s*M", p): n = int(m[1]); return max(0, n - 3), n
    if m := re.fullmatch(r"(\d+)\s*[TY]", p): n = int(m[1]); return n * 12, n * 12 + 11
    if m := re.fullmatch(r"(\d+)\s*[-/]\s*(\d+)\s*[TY]", p): return int(m[1]) * 12, int(m[2]) * 12 + 11
    if m := re.fullmatch(r"Ages (\d+)-(\d+)", p): return int(m[1]) * 12, int(m[2]) * 12 + 11
    if m := re.fullmatch(r"(\d+)/(\d+)", p):
        a, b = int(m[1]), int(m[2])
        return (cm_months(a), cm_months(b)) if a >= 50 else eu_range(a, b)
    if is_shoe:
        if m := re.match(r"(\d+)\s*(\(US|M EU)", p): return eu_range(int(m[1]), int(m[1]))
        if re.fullmatch(r"\d+(\.5)?", p):
            n = float(p)
            if 16 <= n <= 35: return eu_range(int(n), int(n))
            if 1 <= n <= 13: return eu_range(US_TO_EU[int(n)], US_TO_EU[int(n)])
    return None

def variant_range(v):
    shoe = "Shoes" in v["Category"]
    for part in v["Variant"].split(" / "):
        if r := size_months(part, shoe):
            return r
    return None

def is_wearable(v):
    return "apparel" in v["Category"].lower() or v["Product Type"] == "Bib"

def outfit_edit(mid, age, variants, per_milestone=10):
    """In-stock products of the milestone's theme with a size for ages age..age+3 months."""
    theme = MILESTONE_THEME.get(mid, "everyday")
    note, types = THEMES[theme]
    if types is None:
        types = EVERYDAY_BABY if age < 12 else EVERYDAY_KID
    want = (age, age + 3)

    products = {}
    for v in variants:
        if v["Product Type"] not in types or not is_wearable(v):
            continue
        try:
            inv = int(v["Inventory (all locations)"] or 0)
        except ValueError:
            continue
        if inv <= 0:
            continue
        r = variant_range(v)
        if r is None:
            if v["Product Type"] not in ONE_SIZE_OK:
                continue
        elif r[1] < want[0] or r[0] > want[1]:
            continue
        p = products.setdefault(v["Website URL"], dict(v, inv=0))
        p["inv"] += inv

    # Best stocked first, mixing product types so it's not all socks.
    by_type = {}
    for p in sorted(products.values(), key=lambda p: -p["inv"]):
        by_type.setdefault(p["Product Type"], []).append(p)
    queues = sorted(by_type.values(), key=lambda q: -q[0]["inv"])
    picked = []
    while len(picked) < per_milestone and any(queues):
        for q in queues:
            if q and len(picked) < per_milestone:
                picked.append(q.pop(0))
    return theme, note, picked
