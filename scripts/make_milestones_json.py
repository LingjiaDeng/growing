"""Convert the CDC milestone CSV into growing/milestones.json for the app.

Usage: python3 scripts/make_milestones_json.py <path/to/claude_cdc_mapping.csv>
"""
import csv, json, re, sys
from pathlib import Path

CATEGORIES = {
    "社交情感": "social",
    "语言沟通": "language",
    "认知": "cognitive",
    "运动与身体发育": "movement",
}

def age_months(label: str) -> int:
    n = int(re.match(r"\d+", label).group())
    return n * 12 if label.endswith("岁") else n

def main(src: str) -> None:
    out = []
    counters: dict[tuple, int] = {}
    with open(src, encoding="utf-8-sig") as f:
        for row in csv.reader(f):
            if not row or row[0] == "月龄" or not row[0].strip():
                continue
            months, cat = age_months(row[0]), CATEGORIES[row[1]]
            key = (months, cat)
            counters[key] = counters.get(key, 0) + 1
            out.append({
                "id": f"{months}m-{cat}-{counters[key]}",
                "ageMonths": months,
                "category": cat,
                "text": row[-1].strip(),
            })
    dest = Path(__file__).resolve().parent.parent / "growing" / "milestones.json"
    dest.write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"wrote {len(out)} milestones to {dest}")

if __name__ == "__main__":
    main(sys.argv[1])
