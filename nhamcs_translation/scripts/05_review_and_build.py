"""Step 5 - Human review sheets, final bilingual dataset, and (optional) fine-tuning data.

  python 05_review_and_build.py msa-sheet
      -> translation/review_msa.xlsx : all 2,895 terms with Claude's formal-Arabic draft. A person marks every row
         accepted / corrected. Save the finished file as translation/review_msa_done.xlsx

  python 05_review_and_build.py eg-sheet --run nilechat_eg_v1
      -> translation/review_eg.xlsx : Nile-Chat's Egyptian phrasings for review. Save as translation/review_eg_done.xlsx
  python 05_review_and_build.py eg-sheet --run nilechat_eg_v1,nilechat_eg_full --keep translation/review_eg_done.xlsx
      -> same sheet for the full run; rows you already reviewed in the pilot are kept

  python 05_review_and_build.py finetune-data --eg translation/review_eg_done.xlsx      (only if needed)
      -> translation/finetune/train.jsonl, val.jsonl : reviewed Egyptian rows as training examples

  python 05_review_and_build.py build --msa translation/review_msa_done.xlsx --eg translation/review_eg_done.xlsx
      -> data/processed/nhamcs2022_bilingual_v1.csv (+ variables_core_bilingual.csv, reports/05_review_summary.md)
"""
import argparse, importlib.util, json, random
from pathlib import Path
import pandas as pd
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.worksheet.datavalidation import DataValidation
from common import PROC, TRANS, REPORTS, CORE_VARS, NUMERIC_LABEL_VARS

spec = importlib.util.spec_from_file_location("t04", Path(__file__).with_name("04_translate_llm.py"))
t04 = importlib.util.module_from_spec(spec); spec.loader.exec_module(t04)

ERROR_TYPES = ["omission", "addition", "negation", "severity", "timing", "laterality", "number", "wrong_term",
               "register", "unnatural", "critical_omission", "critical_wrong_term", "critical_other"]
ORDER = t04.CATEGORY_ORDER


def dictionary():
    d = pd.read_csv(TRANS / "dictionary_v1.csv", dtype=str).fillna("")
    d["frequency_records"] = d.frequency_records.astype(int)
    return d


def sort_priority(df):
    return df.sort_values(["category", "frequency_records"], key=lambda s: s.map(ORDER) if s.name == "category" else -s)


def write_sheet(df, path, draft_col, final_col, review_col, rules, rtl_cols):
    with pd.ExcelWriter(path, engine="openpyxl") as xw:
        df.to_excel(xw, index=False, sheet_name="terms")
        pd.DataFrame({"instructions": rules}).to_excel(xw, index=False, sheet_name="rules")
        ws = xw.sheets["terms"]; ws.freeze_panes = "D2"; ws.auto_filter.ref = ws.dimensions
        letter = {c: ws.cell(row=1, column=i + 1).column_letter for i, c in enumerate(df.columns)}
        n = len(df) + 1
        for c in df.columns:
            ws.column_dimensions[letter[c]].width = 42 if c in rtl_cols + ["english"] else 14
        grey = PatternFill("solid", fgColor="EEEEEE")
        for row in range(2, n + 1):
            ws[f"{letter[draft_col]}{row}"].fill = grey
            for c in rtl_cols:
                ws[f"{letter[c]}{row}"].alignment = Alignment(horizontal="right", wrap_text=True)
        for cell in ws[1]:
            cell.font = Font(bold=True)
        dv = DataValidation(type="list", formula1='"accepted,corrected"', allow_blank=True)
        ws.add_data_validation(dv); dv.add(f"{letter[review_col]}2:{letter[review_col]}{n}")
        dv2 = DataValidation(type="list", formula1='"' + ",".join(ERROR_TYPES) + '"', allow_blank=True)
        ws.add_data_validation(dv2); dv2.add(f"{letter['error_type']}2:{letter['error_type']}{n}")
        xw.sheets["rules"].column_dimensions["A"].width = 120


def msa_sheet():
    d = dictionary()
    dr = pd.read_csv(TRANS / "msa_drafts_claude.tsv", sep="\t", header=None, names=["term_id", "ar_msa_draft"], dtype=str, quoting=3)
    d = d.merge(dr, on="term_id", how="left").fillna({"ar_msa_draft": ""})
    d["ar_msa"] = d.ar_msa_draft
    for c in ["msa_review", "error_type", "reviewer", "notes"]:
        d[c] = ""
    d["auto_check"] = [";".join(t04.check(e, a, "", False)) for e, a in zip(d.english, d.ar_msa_draft)]
    d = sort_priority(d)[["term_id", "category", "english", "context", "frequency_records", "ar_msa_draft", "ar_msa",
                          "msa_review", "error_type", "reviewer", "notes", "auto_check"]]
    rules = [
        "CHECK THE FORMAL ARABIC (ar_msa), ROW BY ROW",
        "- ar_msa is pre-filled with an AI draft (Claude Opus 5.5). Read the English and the context.",
        "- Correct and complete -> msa_review = accepted.",
        "- Anything wrong or missing -> edit ar_msa, set msa_review = corrected, pick an error_type.",
        "- Never edit ar_msa_draft (grey): it is kept to measure how accurate the AI draft was.",
        "- Keep qualifiers: unspecified/NOS -> غير محدد ; NEC -> غير مصنف في موضع آخر ; left/right ; acute/chronic ; numbers.",
        "- critical_* = the draft could have changed a clinical decision (e.g. fainting written as dizziness).",
        "- Rows are sorted by importance: complaints first, most frequent first. A clinician should check complaints and diagnoses.",
        "WHEN FINISHED: save as translation/review_msa_done.xlsx",
    ]
    write_sheet(d, TRANS / "review_msa.xlsx", "ar_msa_draft", "ar_msa", "msa_review", rules, ["ar_msa_draft", "ar_msa"])
    print(f"{len(d)} terms -> translation/review_msa.xlsx; failing automatic checks: {(d.auto_check != '').sum()}")
    print(d.category.value_counts().to_string())


def eg_sheet(runs, keep=""):
    """runs: comma list of llm_runs names (later runs win). keep: an earlier review_eg_done.xlsx whose reviewed rows are kept."""
    r = pd.concat([pd.read_csv(TRANS / "llm_runs" / f"{x}.csv", dtype=str) for x in runs.split(",")]).fillna("")
    r = r.drop_duplicates("term_id", keep="last")
    d = dictionary()[["term_id", "context", "frequency_records"]]
    r = r.merge(d, on="term_id", how="left")
    r["ar_eg_draft"] = r.ar_eg
    for c in ["eg_review", "error_type", "reviewer", "notes"]:
        r[c] = ""
    cols = ["term_id", "category", "english", "ar_msa", "frequency_records", "ar_eg_draft", "ar_eg",
            "eg_review", "error_type", "reviewer", "notes", "problems", "model"]
    if keep:
        k = t04.read_table(keep)
        k = k[k.eg_review.isin(["accepted", "corrected"])]
        r = pd.concat([k.reindex(columns=cols).fillna(""), r[~r.term_id.isin(k.term_id)]])
        print(f"kept {len(k)} already-reviewed rows from {Path(keep).name}")
    r = sort_priority(r.assign(frequency_records=r.frequency_records.astype(int)))[cols]
    rules = [
        "CHECK THE EGYPTIAN PHRASINGS (ar_eg), ROW BY ROW",
        "- ar_eg was written by Nile-Chat: 1-4 ways an Egyptian patient would say the term, separated by ' / '.",
        "- All phrasings natural and with the same meaning -> eg_review = accepted.",
        "- Otherwise edit ar_eg (fix, delete a bad phrasing, add a missing common one), set eg_review = corrected, pick an error_type.",
        "- 'unnatural' = correct meaning but no Egyptian would say it that way.",
        "- Never edit ar_eg_draft (grey).",
        "- Rows with a value in 'problems' failed an automatic check: look at them first.",
        "WHEN FINISHED: save as translation/review_eg_done.xlsx",
    ]
    write_sheet(r, TRANS / "review_eg.xlsx", "ar_eg_draft", "ar_eg", "eg_review", rules, ["ar_msa", "ar_eg_draft", "ar_eg"])
    todo = ~r.eg_review.isin(["accepted", "corrected"])
    print(f"{len(r)} terms -> translation/review_eg.xlsx; still to review: {todo.sum()}; flagged by automatic checks: {((r.problems != '') & todo).sum()}")


def review_errors(df, draft, final, review):
    errs = []
    for x in df.itertuples():
        changed = getattr(x, final).strip() != getattr(x, draft).strip()
        rv = getattr(x, review)
        if rv not in ("accepted", "corrected"):
            errs.append((x.term_id, f"{review} empty"))
        elif rv == "accepted" and changed:
            errs.append((x.term_id, "marked accepted but text was edited -> mark corrected"))
        elif rv == "corrected" and not changed:
            errs.append((x.term_id, "marked corrected but text equals the draft"))
        elif rv == "corrected" and not x.error_type:
            errs.append((x.term_id, "corrected rows need an error_type"))
    return errs


def summary(df, review, label):
    n = len(df); acc = (df[review] == "accepted").sum(); cor = (df[review] == "corrected").sum()
    L = [f"## {label}", "", f"- reviewed: {acc + cor} of {n}", f"- accepted unchanged: {acc} ({acc / max(n, 1):.1%})",
         f"- corrected: {cor} ({cor / max(n, 1):.1%})", f"- critical corrections: {df.error_type.str.contains('critical').sum()}", "",
         "| Category | Terms | Accepted | Corrected |", "| --- | --- | --- | --- |"]
    for cat, g in df.groupby("category"):
        L.append(f"| {cat} | {len(g)} | {(g[review] == 'accepted').mean():.1%} | {(g[review] == 'corrected').mean():.1%} |")
    et = df[df.error_type != ""].error_type.str.split(r"[;,]\s*").explode().value_counts()
    L += ["", "Error types: " + (", ".join(f"{k} {v}" for k, v in et.items()) or "none"), ""]
    return L


def finetune_data(eg_path, val_share=0.1, seed=1):
    t = t04.read_table(eg_path)
    t = t[t.eg_review.isin(["accepted", "corrected"])]
    if t.empty:
        raise SystemExit("No reviewed rows yet.")
    ids = list(t.term_id); random.Random(seed).shuffle(ids)
    val_ids = set(ids[: max(1, int(len(ids) * val_share))])
    out = TRANS / "finetune"; out.mkdir(exist_ok=True)
    for split, part in [("train", t[~t.term_id.isin(val_ids)]), ("val", t[t.term_id.isin(val_ids)])]:
        rows = []
        for rep in range(3 if split == "train" else 1):          # each term in 3 differently shuffled batches
            idx = list(part.index); random.Random(seed + rep).shuffle(idx)
            for i in range(0, len(idx), 8):
                b = part.loc[idx[i:i + 8]]
                msgs = t04.build_messages(b, None, "eg")
                msgs.append({"role": "assistant", "content": json.dumps([{"id": r.term_id, "ar_eg": r.ar_eg} for r in b.itertuples()], ensure_ascii=False)})
                rows.append({"messages": msgs})
        with open(out / f"{split}.jsonl", "w", encoding="utf-8") as f:
            for r in rows:
                f.write(json.dumps(r, ensure_ascii=False) + "\n")
        print(f"{split}: {len(part)} reviewed terms -> {len(rows)} examples")
    corr = (t.eg_review == "corrected").sum()
    print(f"({corr} of {len(t)} training answers were corrected by a person)")


def build(msa_path, eg_path, allow_unreviewed):
    d = dictionary()[["term_id", "category", "key", "english", "context", "frequency_records", "eg_applicable"]]
    msa = t04.read_table(msa_path); eg = t04.read_table(eg_path) if eg_path else pd.DataFrame(columns=["term_id"])
    problems = review_errors(msa, "ar_msa_draft", "ar_msa", "msa_review")
    if len(eg):
        problems += review_errors(eg, "ar_eg_draft", "ar_eg", "eg_review")
    need_eg = set(d[d.eg_applicable.str.lower() == "true"].term_id) - set(eg.term_id)
    problems += [(t, "no Egyptian phrasing yet") for t in sorted(need_eg)]
    problems += [(t, "no formal Arabic") for t in sorted(set(d.term_id) - set(msa.term_id))]
    if problems and not allow_unreviewed:
        for p in problems[:20]:
            print("  ", p)
        raise SystemExit(f"{len(problems)} review problems. Finish the review or use --allow-unreviewed for a DRAFT.")
    d = d.merge(msa[["term_id", "ar_msa"]], on="term_id", how="left")
    d = d.merge(eg[["term_id", "ar_eg"]] if len(eg) else pd.DataFrame(columns=["term_id", "ar_eg"]), on="term_id", how="left").fillna("")
    d = d.rename(columns={"ar_msa": "msa", "ar_eg": "eg"})

    out = pd.read_csv(PROC / "nhamcs2022_valid_core_en.csv", dtype=str, keep_default_na=False)
    vl = d[d.category == "value_label"].set_index("english")
    rfv = d[d.category == "reason_for_visit"].set_index("key")
    icd = d[d.category.isin(["diagnosis_icd", "injury_cause_icd"])].set_index("key")
    st = d[d.category == "status_value"].set_index("key")

    def ins(after, new, values):
        out.insert(out.columns.get_loc(after) + 1, new, values.fillna(""))

    for v in CORE_VARS:
        if f"{v}_en" in out and v not in NUMERIC_LABEL_VARS and not v.startswith("RFV"):
            ins(f"{v}_en", f"{v}_ar", out[f"{v}_en"].map(vl["msa"]))
    for i in range(1, 6):
        c = out[f"rfv{i}"]
        ins(f"rfv{i}", f"rfv{i}_ar_eg", c.map(rfv["eg"])); ins(f"rfv{i}", f"rfv{i}_ar", c.map(rfv["msa"]))
        ins(f"rfv{i}", f"rfv{i}_en", c.map(rfv["english"]))
    for c in [x for x in out.columns if x.endswith("_icd")]:
        ins(f"{c}_en", f"{c}_ar_eg", out[c].map(icd["eg"])); ins(f"{c}_en", f"{c}_ar", out[c].map(icd["msa"]))
    for c in [x for x in out.columns if x.endswith("_status")]:
        ins(c, f"{c}_ar", out[c].map(st["msa"]))
    final = not problems
    out.insert(1, "translation_state", "final" if final else "draft_unreviewed")
    path = PROC / ("nhamcs2022_bilingual_v1.csv" if final else "nhamcs2022_bilingual_v1_DRAFT.csv")
    out.to_csv(path, index=False, encoding="utf-8-sig")
    vn = d[d.category == "variable_name"][["key", "english", "msa"]].rename(columns={"key": "variable", "english": "label_en", "msa": "label_ar"})
    vn.to_csv(PROC / "variables_core_bilingual.csv", index=False, encoding="utf-8-sig")
    L = ["# Review summary", "", "Formal Arabic drafted by Claude Opus 5.5; Egyptian phrasings generated by Nile-Chat; all reviewed by people.", ""]
    L += summary(msa, "msa_review", "Formal Arabic (ar_msa)")
    if len(eg):
        L += summary(eg, "eg_review", "Egyptian Arabic (ar_eg)")
    (REPORTS / "05_review_summary.md").write_text("\n".join(L), encoding="utf-8")
    print(f"-> {path.name}: {out.shape[0]:,} records x {out.shape[1]} columns; reports/05_review_summary.md")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("msa-sheet")
    s = sub.add_parser("eg-sheet"); s.add_argument("--run", required=True, help="one run or a comma list")
    s.add_argument("--keep", default="", help="earlier review_eg_done.xlsx: keep its reviewed rows")
    s = sub.add_parser("finetune-data"); s.add_argument("--eg", required=True)
    s = sub.add_parser("build"); s.add_argument("--msa", required=True); s.add_argument("--eg", default="")
    s.add_argument("--allow-unreviewed", action="store_true")
    a = ap.parse_args()
    if a.cmd == "msa-sheet": msa_sheet()
    elif a.cmd == "eg-sheet": eg_sheet(a.run, a.keep)
    elif a.cmd == "finetune-data": finetune_data(a.eg)
    else: build(a.msa, a.eg, a.allow_unreviewed)
