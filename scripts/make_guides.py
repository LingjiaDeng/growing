"""Build growing/guides.json: milestone id -> Theory and Practice text.

Reads the "Theory" and "Practice" columns of the hand-written per-age CSVs in
growingivy-dev/references/manual-crafted/*milestone-product-category.csv (the
same files scripts/curated.py reads). Each cell is split on blank lines into
short paragraphs, shown one per card in the app.

Usage: python3 scripts/make_guides.py <path/to/growingivy-dev>
"""
import csv, json, re, sys
from pathlib import Path

APP = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(APP / "scripts"))
from curated import age_months


def norm(text):
    text = text.replace("“", '"').replace("”", '"').replace("’", "'").replace("‘", "'")
    return re.sub(r"\s+", " ", text).strip().lower()


def paragraphs(cell):
    return [re.sub(r"\s+", " ", p).strip() for p in re.split(r"\n\s*\n", cell or "") if p.strip()]


def main(dev_dir):
    dev = Path(dev_dir).resolve()
    ids = {(m["ageMonths"], norm(m["text"])): m["id"]
           for m in json.loads((APP / "growing/milestones.json").read_text())}
    out, problems = {}, []
    for path in sorted((dev / "references/manual-crafted").glob("*milestone-product-category.csv")):
        for row in csv.DictReader(open(path, encoding="utf-8-sig")):
            cdc = row["CDC 原文（English）"]
            mid = ids.get((age_months(row["月龄"]), norm(cdc)))
            if not mid:
                problems.append(f"{path.name}: no app milestone for '{cdc}'")
                continue
            entry = {k: paragraphs(row.get(col)) for k, col in (("theory", "Theory"), ("practice", "Practice"))}
            if any(entry.values()):
                out[mid] = entry
            else:
                problems.append(f"{mid}: no Theory or Practice text")
    dest = APP / "growing/guides.json"
    dest.write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"wrote {dest}: {len(out)} milestones")
    for p in problems:
        print("  ", p)


if __name__ == "__main__":
    main(sys.argv[1])
