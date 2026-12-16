"""Build growing/shop_map.json: CDC milestone id -> in-stock Growing Ivy products.

Two edits per milestone:
  play   - toys and gear, from the product-group rules of the GEO coverage analysis
           (growingivy-dev/scripts/milestone_pages/coverage/groups.py + milestones.py)
  outfit - clothes to wear for the milestone, sized for the age (scripts/outfits.py)
Both read the same catalog export.

Usage: python3 scripts/make_shop_map.py <path/to/growingivy-dev> [per_milestone=10]
"""
import csv, json, os, re, sys
from pathlib import Path

APP = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(APP / "scripts"))
from outfits import outfit_edit
from curated import load as load_curated
CATALOG = "data/catalog_2026-12-03/growingivy_catalog_2026-12-03.csv"  # same file groups.py reads
AREA = {"S": "social", "L": "language", "C": "cognitive", "M": "movement"}

def norm(text: str) -> str:
    text = text.replace("“", '"').replace("”", '"').replace("’", "'").replace("‘", "'")
    return re.sub(r"\s+", " ", text).strip().lower()

def age_months(label: str) -> int:
    n = int(label.split()[0])
    return n * 12 if "year" in label else n

def product_json(v):
    return {
        "handle": v["Website URL"].rstrip("/").split("/products/")[-1],
        "name": v["Product Name"],
        "vendor": v["Vendor"],
        "price": float(v["Price (USD)"] or 0),
    }

def main(dev_dir: str, per_milestone: int = 10) -> None:
    dev = Path(dev_dir).resolve()
    os.chdir(dev)  # groups.py reads the catalog by relative path
    sys.path.insert(0, str(dev / "scripts/milestone_pages/coverage"))
    from groups import G
    from milestones import M

    variants = list(csv.DictReader(open(CATALOG, encoding="utf-8-sig")))
    app_milestones = json.loads((APP / "growing/milestones.json").read_text())
    by_key = {(m["ageMonths"], m["category"], norm(m["text"])): m["id"] for m in app_milestones}

    out, unmatched = {}, []
    for age, area, text, groups in M:
        key = (age_months(age), AREA[area], norm(text))
        mid = by_key.get(key)
        if not mid:
            unmatched.append(f"{age} {area} {text}")
            continue
        pool = {v["Website URL"]: v for g in groups for v in G.get(g, []) if v["inv"] > 0}
        ranked = sorted(pool.values(), key=lambda v: -v["inv"])[:per_milestone]
        theme, note, outfits = outfit_edit(mid, key[0], variants, per_milestone)
        out[mid] = {
            "play": [product_json(v) for v in ranked],
            "outfit": [product_json(v) for v in outfits],
            "outfitTheme": theme,
            "outfitNote": note,
        }

    # Hand-picked categories (references/manual-crafted/) replace the automatic picks.
    curated, problems = load_curated(dev, by_key, norm, variants, product_json)
    for mid, edits in curated.items():
        for edit in ("playGroups", "outfitGroups"):
            for g in edits[edit]:
                if not g["products"]:
                    problems.append(f"no products in stock (group hidden): {mid} {g['title']}")
            edits[edit] = [g for g in edits[edit] if g["products"]]
        out[mid] = {
            "play": [p for g in edits["playGroups"] for p in g["products"]],
            "outfit": [p for g in edits["outfitGroups"] for p in g["products"]],
            "outfitTheme": "curated",
            "outfitNote": "Easy snap-on one-pieces for this stage, in their size.",
            **edits,
        }
    print(f"curated: {len(curated)} milestones")
    for p in problems:
        print("  ", p)

    dest = APP / "growing/shop_map.json"
    dest.write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")
    play = sum(1 for v in out.values() if v["play"])
    outfit = sum(1 for v in out.values() if v["outfit"])
    print(f"wrote {dest}: {len(out)} milestones, {play} with play products, {outfit} with outfits")
    for mid, v in out.items():
        if len(v["outfit"]) < 4:
            print(f"  few outfits: {mid} ({v['outfitTheme']}): {len(v['outfit'])}")
    if unmatched:
        print("UNMATCHED:", *unmatched, sep="\n  ")

if __name__ == "__main__":
    main(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 10)
