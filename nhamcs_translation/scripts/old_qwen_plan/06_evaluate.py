"""Step 6 - Evaluate translations and check dataset integrity.

  python 06_evaluate.py make-reference --n 200
      -> translation/reference_set_to_translate.csv : stratified sample for HUMAN reference translation
         (fill ar_msa_ref / ar_eg_ref without looking at any model output).

  python 06_evaluate.py compare --runs qwen7b_v1 other_model_v1
      -> reports/06_model_comparison.md : each run vs the human reference (exact match, chrF),
         automatic-check failure rates.

  python 06_evaluate.py review --dict translation/dictionary_v1_reviewed.csv
      -> reports/06_review_summary.md : accepted / corrected / rejected, error types, by category.

  python 06_evaluate.py integrity --bilingual data/processed/nhamcs2022_bilingual_v1.csv
      -> reports/06_integrity.md : record count, ids, codes and numbers unchanged, coverage of Arabic.
"""
import argparse, re
from collections import Counter
import pandas as pd
from common import PROC, TRANS, REPORTS

ARABIC = re.compile(r"[؀-ۿ]")


def chrf(hyp, ref, n=6, beta=2.0):
    """Character n-gram F-score (chrF, Popovic 2015), spaces removed."""
    hyp, ref = hyp.replace(" ", ""), ref.replace(" ", "")
    if not hyp or not ref:
        return 0.0
    precs, recs = [], []
    for k in range(1, n + 1):
        h = Counter(hyp[i:i + k] for i in range(len(hyp) - k + 1))
        r = Counter(ref[i:i + k] for i in range(len(ref) - k + 1))
        if not h or not r:
            continue
        overlap = sum((h & r).values())
        precs.append(overlap / sum(h.values())); recs.append(overlap / sum(r.values()))
    if not precs:
        return 0.0
    p, r = sum(precs) / len(precs), sum(recs) / len(recs)
    return 0.0 if p + r == 0 else 100 * (1 + beta ** 2) * p * r / (beta ** 2 * p + r)


def phrasings(text):
    return [p.strip() for p in text.split("/") if p.strip()]


def eg_score(model_text, ref_text):
    """Several Egyptian phrasings per term: each reference phrasing is matched to its closest model phrasing."""
    hyp, ref = phrasings(model_text), phrasings(ref_text)
    if not hyp or not ref:
        return 0.0
    return sum(max(chrf(h, r) for h in hyp) for r in ref) / len(ref)


def make_reference(n, seed=42):
    d = pd.read_csv(TRANS / "dictionary_v1.csv", dtype=str).fillna("")
    d["frequency_records"] = d.frequency_records.astype(int)
    seeds = set(pd.read_csv(TRANS / "seed_examples.csv").english.str.lower())
    d = d[~d.english.str.lower().isin(seeds)]          # never test on the prompt's own examples
    share = {"reason_for_visit": .50, "diagnosis_icd": .25, "injury_cause_icd": .10, "value_label": .10, "variable_name": .05}
    parts = []
    for cat, s in share.items():
        sub = d[d.category == cat]
        k = min(len(sub), round(n * s))
        top = sub.nlargest(k // 2, "frequency_records")                    # half most frequent
        rest = sub.drop(top.index).sample(k - len(top), random_state=seed)  # half random
        parts += [top, rest]
    ref = pd.concat(parts)[["term_id", "category", "english", "context", "eg_applicable"]]
    ref["ar_msa_ref"] = ""; ref["ar_eg_ref"] = ""; ref["translator"] = ""
    ref.to_csv(TRANS / "reference_set_to_translate.csv", index=False, encoding="utf-8-sig")
    print(f"reference set: {len(ref)} terms -> translation/reference_set_to_translate.csv")


def compare(runs):
    ref = pd.read_csv(TRANS / "reference_set.csv", dtype=str).fillna("")
    L = ["# Model comparison against human reference", "", f"Reference terms: {len(ref)}", "",
         "| Run | MSA exact | MSA chrF | EG phrasing match (chrF) | Auto-check failures (all terms) |", "| --- | --- | --- | --- | --- |"]
    for run in runs:
        r = pd.read_csv(TRANS / "llm_runs" / f"{run}.csv", dtype=str).fillna("").drop_duplicates("term_id", keep="last")
        m = ref.merge(r[["term_id", "ar_msa", "ar_eg"]], on="term_id", how="left").fillna("")
        exact = (m.ar_msa.str.strip() == m.ar_msa_ref.str.strip()).mean()
        c_msa = m.apply(lambda x: chrf(x.ar_msa, x.ar_msa_ref), axis=1).mean()
        eg = m[m.ar_eg_ref != ""]
        c_eg = eg.apply(lambda x: eg_score(x.ar_eg, x.ar_eg_ref), axis=1).mean() if len(eg) else float("nan")
        fail = (r.status != "ok").mean()
        L.append(f"| {run} | {exact:.1%} | {c_msa:.1f} | {c_eg:.1f} | {fail:.1%} |")
    L += ["", "chrF is a rough automatic signal for short terms; the human review is the real measure."]
    (REPORTS / "06_model_comparison.md").write_text("\n".join(L), encoding="utf-8")
    print("\n".join(L))


def review(dict_path):
    d = pd.read_csv(dict_path, dtype=str).fillna("")
    L = ["# Review summary", "", "| Category | Terms | Accepted | Corrected | Rejected | Pending |", "| --- | --- | --- | --- | --- | --- |"]
    for cat, g in d.groupby("category"):
        c = g.review_status.value_counts()
        L.append(f"| {cat} | {len(g)} | {c.get('accepted', 0)} | {c.get('corrected', 0)} | {c.get('rejected', 0)} | {c.get('pending', 0)} |")
    acc = (d.review_status == "accepted").mean()
    L += ["", f"Accepted without change: {acc:.1%}", "", "Error types among corrected terms:", ""]
    et = d[d.error_type != ""].error_type.value_counts()
    L += [f"- {k}: {v}" for k, v in et.items()] or ["- none recorded"]
    crit = d.error_type.str.contains("critical", case=False).sum()
    L += ["", f"Critical errors (could change clinical meaning): {crit}"]
    (REPORTS / "06_review_summary.md").write_text("\n".join(L), encoding="utf-8")
    print("\n".join(L))


def integrity(bilingual_path):
    b = pd.read_csv(bilingual_path, dtype=str, keep_default_na=False)
    c = pd.read_csv(PROC / "nhamcs2022_valid_core_clean.csv", dtype=str, keep_default_na=False)
    checks = []
    checks.append(("Record count unchanged (10,207)", len(b) == len(c) == 10207, f"{len(b):,}"))
    checks.append(("Record ids identical and in order", b.record_id.tolist() == c.record_id.tolist(), ""))
    same = [col for col in c.columns if col in b.columns and not b[col].equals(c[col])]
    checks.append(("All original code and numeric columns unchanged", not same, ", ".join(same[:10])))
    gaps, notar = [], []
    for col in [x for x in b.columns if x.endswith("_ar") or x.endswith("_ar_eg")]:
        src = col.replace("_ar_eg", "_en").replace("_ar", "_en")
        if src not in b:
            src = col.rsplit("_ar", 1)[0]
        has_src = b[src] != "" if src in b else pd.Series(True, index=b.index)
        miss = int(((b[col] == "") & has_src).sum())
        if miss:
            gaps.append(f"{col}:{miss}")
        bad = int(((b[col] != "") & ~b[col].str.contains(ARABIC)).sum())
        if bad:
            notar.append(f"{col}:{bad}")
    checks.append(("Every English value has an Arabic value", not gaps, "; ".join(gaps[:10])))
    checks.append(("Arabic columns contain Arabic script", not notar, "; ".join(notar[:10])))
    L = ["# Integrity checks", "", f"File: `{bilingual_path}`", "", "| Check | Result | Detail |", "| --- | --- | --- |"]
    L += [f"| {n} | {'PASS' if ok else 'FAIL'} | {det} |" for n, ok, det in checks]
    (REPORTS / "06_integrity.md").write_text("\n".join(L), encoding="utf-8")
    print("\n".join(L))


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("make-reference"); s.add_argument("--n", type=int, default=200)
    s = sub.add_parser("compare"); s.add_argument("--runs", nargs="+", required=True)
    s = sub.add_parser("review"); s.add_argument("--dict", required=True)
    s = sub.add_parser("integrity"); s.add_argument("--bilingual", required=True)
    a = ap.parse_args()
    {"make-reference": lambda: make_reference(a.n), "compare": lambda: compare(a.runs),
     "review": lambda: review(a.dict), "integrity": lambda: integrity(a.bilingual)}[a.cmd]()
