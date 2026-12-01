"""Step 3a - Choose the terms humans translate to make the fine-tuning data.

Training pairs come from our own dictionary: no public English-Egyptian Arabic medical
parallel dataset exists for these terms, so we create one.
Excludes the 200-term test (reference) set and the 19 prompt examples, so the test stays unseen.

Output: translation/training_terms_to_translate.xlsx (+ .csv)  -> humans fill ar_msa / ar_eg
"""
import pandas as pd
from common import TRANS

QUOTA = {"reason_for_visit": 400, "diagnosis_icd": 200, "injury_cause_icd": 60,
         "value_label": 40, "variable_name": 40, "status_value": 8}   # complaints first: that is what patients say
VAL_SHARE = 0.12
RULES = [
    "Fill ar_msa for every row: exact Modern Standard Arabic medical wording used by Egyptian physicians.",
    "Fill ar_eg where eg_applicable is True: 1-4 Egyptian phrasings separated by ' / ', most common first, e.g. Abdominal pain -> وجع في البطن / مغص / بطني بتوجعني. Include how a patient actually says it (first person is fine). Arabic script only.",
    "Each phrasing must mean the same thing as the English term. Leave out phrasings that are vaguer or point to a different complaint.",
    "Keep every qualifier: unspecified / NOS -> غير محدد, left/right, initial/subsequent encounter, acute/chronic, type numbers.",
    "Keep numbers and standard abbreviations (COVID-19, HIV, ECG) exactly as written.",
    "Do not use any machine translation or AI tool for these rows: they become the model's training answers.",
    "Reasons for visit and diagnoses must be checked by a clinician before training (fill checked_by).",
    "Follow the style of translation/seed_examples.csv.",
]


def main(seed=7):
    d = pd.read_csv(TRANS / "dictionary_v1.csv", dtype=str).fillna("")
    d["frequency_records"] = d.frequency_records.astype(int)
    ref = set(pd.read_csv(TRANS / "reference_set_to_translate.csv", dtype=str).term_id)
    seeds = set(pd.read_csv(TRANS / "seed_examples.csv").english.str.lower())
    pool = d[~d.term_id.isin(ref) & ~d.english.str.lower().isin(seeds)]
    parts = []
    for cat, k in QUOTA.items():
        sub = pool[pool.category == cat]
        k = min(k, len(sub))
        top = sub.nlargest(k // 2, "frequency_records")                     # most frequent half
        rnd = sub.drop(top.index).sample(k - len(top), random_state=seed)   # random half
        parts.append(pd.concat([top, rnd]))
    t = pd.concat(parts)
    val_idx = pd.concat([g.sample(max(1, round(len(g) * VAL_SHARE)), random_state=seed)
                         for _, g in t.groupby("category")]).index
    t["split"] = "train"; t.loc[val_idx, "split"] = "val"
    out = t[["term_id", "split", "category", "english", "context", "eg_applicable", "frequency_records"]].copy()
    for c in ["ar_msa", "ar_eg", "translator", "checked_by", "notes"]:
        out[c] = ""
    out.to_csv(TRANS / "training_terms_to_translate.csv", index=False, encoding="utf-8-sig")
    with pd.ExcelWriter(TRANS / "training_terms_to_translate.xlsx", engine="openpyxl") as xw:
        out.to_excel(xw, index=False, sheet_name="terms")
        pd.DataFrame({"rules": RULES}).to_excel(xw, index=False, sheet_name="rules")
        ws = xw.sheets["terms"]; ws.freeze_panes = "E2"; ws.auto_filter.ref = ws.dimensions
    print(out.groupby(["category", "split"]).size().unstack(fill_value=0).to_string())
    print(f"total {len(out)} terms -> translation/training_terms_to_translate.xlsx")


if __name__ == "__main__":
    main()
