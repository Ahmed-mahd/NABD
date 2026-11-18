"""Step 5 - Merge LLM output for review, then build the bilingual dataset.

  python 05_join_translations.py merge --run qwen7b_v1
      -> translation/dictionary_v1_for_review.xlsx (+ .csv): dictionary with the run's Arabic filled in,
         ready for reviewers. Reviewers fill: review_status (accepted / corrected / rejected),
         ar_msa_reviewed / ar_eg_reviewed (only when corrected), reviewer, error_type, review_notes.

  python 05_join_translations.py build --dict translation/dictionary_v1_reviewed.csv
      -> data/processed/nhamcs2022_bilingual_v1.csv : every `_en` column followed by `_ar` (MSA)
         and, for reasons for visit and diagnoses, `_ar_eg` (Egyptian colloquial).
      -> data/processed/variables_core_bilingual.csv : column dictionary in English and Arabic.
     Use --allow-unreviewed to build a draft from unreviewed translations (marked as draft).
"""
import argparse
import pandas as pd
from common import PROC, TRANS, CORE_VARS, NUMERIC_LABEL_VARS, load_raw

REVIEW_STATES = {"accepted", "corrected"}


def merge(run):
    d = pd.read_csv(TRANS / "dictionary_v1.csv", dtype=str).fillna("")
    r = pd.read_csv(TRANS / "llm_runs" / f"{run}.csv", dtype=str).fillna("").drop_duplicates("term_id", keep="last")
    r = r.set_index("term_id")
    for col in ["ar_msa", "ar_eg"]:
        d[col] = d.term_id.map(r[col]).fillna("")
    d["translated_by"] = "llm"
    d["model"] = d.term_id.map(r["model"]).fillna("")
    d["prompt_version"] = d.term_id.map(r["prompt_version"]).fillna("")
    d["auto_check"] = d.term_id.map(r["problems"]).fillna("not_translated")
    # Human translations (training terms, reference set) replace model output for those terms
    human = []
    tr = TRANS / "training_terms_translated.xlsx"
    if tr.exists():
        h = pd.read_excel(tr, dtype=str).fillna("")
        h["by"] = h.get("msa_review", pd.Series("", index=h.index)).map(
            lambda x: "llm_draft_post_edited" if x in ("accepted", "corrected") else "human")
        human.append(h[["term_id", "ar_msa", "ar_eg", "by"]])
    ref = TRANS / "reference_set.csv"
    if ref.exists():
        h = pd.read_csv(ref, dtype=str).fillna("").rename(columns={"ar_msa_ref": "ar_msa", "ar_eg_ref": "ar_eg"})
        h["by"] = "human"
        human.append(h[["term_id", "ar_msa", "ar_eg", "by"]])
    if human:
        h = pd.concat(human).query("ar_msa != ''").drop_duplicates("term_id").set_index("term_id")
        m = d.term_id.isin(h.index)
        d.loc[m, "ar_msa"] = d.loc[m, "term_id"].map(h["ar_msa"])
        d.loc[m, "ar_eg"] = d.loc[m, "term_id"].map(h["ar_eg"])
        d.loc[m, "translated_by"] = d.loc[m, "term_id"].map(h["by"]); d.loc[m, "model"] = ""; d.loc[m, "auto_check"] = ""
        print(f"{m.sum()} terms taken from human translations")
    out = TRANS / "dictionary_v1_for_review"
    d.to_csv(out.with_suffix(".csv"), index=False, encoding="utf-8-sig")
    with pd.ExcelWriter(out.with_suffix(".xlsx"), engine="openpyxl") as xw:
        d.to_excel(xw, index=False, sheet_name="review")
        ws = xw.sheets["review"]; ws.freeze_panes = "D2"; ws.auto_filter.ref = ws.dimensions
        ws.sheet_view.rightToLeft = False
    print(f"merged {run}: {(d.ar_msa != '').sum()} of {len(d)} terms translated; "
          f"{(d.auto_check.isin(['', 'not_translated'])==False).sum()} flagged by automatic checks")
    print(f"-> {out.with_suffix('.xlsx')}")


def final_text(d, col):
    rev = d[f"{col}_reviewed"].where(d[f"{col}_reviewed"] != "", d[col])
    return rev


def build(dict_path, allow_unreviewed):
    d = pd.read_csv(dict_path, dtype=str).fillna("")
    reviewed = d.review_status.isin(REVIEW_STATES)
    if not allow_unreviewed and not reviewed.all():
        raise SystemExit(f"{(~reviewed).sum()} terms not reviewed (accepted/corrected). "
                         "Finish review or use --allow-unreviewed for a draft.")
    d["msa"] = final_text(d, "ar_msa")
    d["eg"] = final_text(d, "ar_eg")

    df, var_labels, value_labels, var_to_set = load_raw()
    en = pd.read_csv(PROC / "nhamcs2022_valid_core_en.csv", dtype=str, keep_default_na=False)
    out = en.copy()

    vl = d[d.category == "value_label"].set_index("english")
    rfv = d[d.category == "reason_for_visit"].set_index("key")
    icd = d[d.category.isin(["diagnosis_icd", "injury_cause_icd"])].set_index("key")
    st = d[d.category == "status_value"].set_index("key")

    def insert_after(col, new, values):
        out.insert(out.columns.get_loc(col) + 1, new, values)

    for v in CORE_VARS:
        if f"{v}_en" in out and v not in NUMERIC_LABEL_VARS and not v.startswith("RFV"):
            insert_after(f"{v}_en", f"{v}_ar", out[f"{v}_en"].map(vl["msa"]).fillna(""))
    for i in range(1, 6):
        codes = out[f"rfv{i}"]
        insert_after(f"rfv{i}", f"rfv{i}_ar_eg", codes.map(rfv["eg"]).fillna(""))
        insert_after(f"rfv{i}", f"rfv{i}_ar", codes.map(rfv["msa"]).fillna(""))
        insert_after(f"rfv{i}", f"rfv{i}_en", codes.map(rfv["english"]).fillna(""))
    for c in [x for x in out.columns if x.endswith("_icd")]:
        cat_eg = c.startswith("diag")
        if cat_eg:
            insert_after(f"{c}_en", f"{c}_ar_eg", out[c].map(icd["eg"]).fillna(""))
        insert_after(f"{c}_en", f"{c}_ar", out[c].map(icd["msa"]).fillna(""))
    for c in [x for x in out.columns if x.endswith("_status")]:
        insert_after(c, f"{c}_ar", out[c].map(st["msa"]).fillna(""))

    out.insert(1, "translation_state", "final" if reviewed.all() else "draft_unreviewed")
    path = PROC / ("nhamcs2022_bilingual_v1.csv" if reviewed.all() else "nhamcs2022_bilingual_v1_DRAFT.csv")
    out.to_csv(path, index=False, encoding="utf-8-sig")

    vn = d[d.category == "variable_name"][["key", "english", "msa"]].rename(
        columns={"key": "variable", "english": "label_en", "msa": "label_ar"})
    vn.to_csv(PROC / "variables_core_bilingual.csv", index=False, encoding="utf-8-sig")
    print(f"-> {path.name}: {out.shape[0]:,} records x {out.shape[1]} columns")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    m = sub.add_parser("merge"); m.add_argument("--run", required=True)
    b = sub.add_parser("build"); b.add_argument("--dict", required=True)
    b.add_argument("--allow-unreviewed", action="store_true")
    a = ap.parse_args()
    merge(a.run) if a.cmd == "merge" else build(a.dict, a.allow_unreviewed)
