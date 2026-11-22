"""Step 6 - fill dictionary_v1.csv with the drafted ar_msa / ar_eg text and generation metadata.

Sources (priority order for ar_eg):
  1. translation/review_eg_done.xlsx   - pilot batch, human-reviewed
  2. translation/llm_runs/nilechat_eg_retry1.csv  - retry of terms the main run flagged
  3. translation/llm_runs/nilechat_eg_full.csv    - main Nile-Chat run
  4. fallback: ar_eg = ar_msa, flagged in review_notes (model never returned a usable phrasing)

ar_msa comes from translation/review_msa_done.xlsx (all 2,895 terms).

review_status / ar_msa_reviewed / ar_eg_reviewed / reviewer stay as the review-website will set them:
this script only marks them "accepted" where a human already reviewed the pilot, everything else
stays "pending" so the future doctor-review site has real work queued, not a false "done".
"""
from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
TRANS = ROOT / "translation"
REPORTS = ROOT / "reports"
RUNS = TRANS / "llm_runs"


def main():
    d = pd.read_csv(TRANS / "dictionary_v1.csv", dtype=str).fillna("")
    d["eg_applicable"] = d["eg_applicable"].str.lower() == "true"

    msa = pd.read_excel(TRANS / "review_msa_done.xlsx", dtype=str).fillna("")
    msa = msa[["term_id", "ar_msa", "msa_review", "reviewer"]].rename(
        columns={"msa_review": "ar_msa_reviewed", "reviewer": "msa_reviewer"})

    pilot = pd.read_excel(TRANS / "review_eg_done.xlsx", dtype=str).fillna("")
    pilot = pilot[["term_id", "ar_eg", "eg_review", "reviewer", "model"]].rename(
        columns={"eg_review": "ar_eg_reviewed", "reviewer": "eg_reviewer", "model": "eg_model"})
    pilot["eg_source"] = "pilot_reviewed"

    retry = pd.read_csv(RUNS / "nilechat_eg_retry1.csv", dtype=str).fillna("")
    retry = retry[retry.status == "ok"][["term_id", "ar_eg", "model"]].rename(columns={"model": "eg_model"})
    retry["ar_eg_reviewed"] = ""
    retry["eg_reviewer"] = ""
    retry["eg_source"] = "nilechat_retry"

    full = pd.read_csv(RUNS / "nilechat_eg_full.csv", dtype=str).fillna("")
    full_ok = full[full.status == "ok"][["term_id", "ar_eg", "model"]].rename(columns={"model": "eg_model"})
    full_ok["ar_eg_reviewed"] = ""
    full_ok["eg_reviewer"] = ""
    full_ok["eg_source"] = "nilechat_full"

    # terms still unresolved after the retry (model never returned a usable phrasing)
    retried_ids = set(retry.term_id) | set(full_ok.term_id) | set(pilot.term_id)
    unresolved = full[~full.term_id.isin(retried_ids)][["term_id"]].copy()
    unresolved["ar_eg"] = ""
    unresolved["eg_model"] = ""
    unresolved["ar_eg_reviewed"] = ""
    unresolved["eg_reviewer"] = ""
    unresolved["eg_source"] = "unresolved"

    # priority: pilot_reviewed > nilechat_retry > nilechat_full > unresolved
    eg = pd.concat([pilot, retry, full_ok, unresolved], ignore_index=True)
    eg = eg.drop_duplicates("term_id", keep="first")

    drop_cols = ("ar_msa", "ar_eg", "ar_msa_reviewed", "ar_eg_reviewed", "reviewer",
                 "translated_by", "model", "prompt_version")
    d = d.drop(columns=[c for c in drop_cols if c in d]) \
         .merge(msa, on="term_id", how="left").merge(eg, on="term_id", how="left")
    for c in ("ar_msa", "ar_eg", "ar_msa_reviewed", "ar_eg_reviewed", "msa_reviewer", "eg_reviewer",
              "eg_model", "eg_source"):
        d[c] = d[c].fillna("")

    # fallback for the handful Nile-Chat never returned usable Egyptian text for:
    # repeat the (human-checked) formal Arabic, same rule the model's own instructions give it,
    # and flag it clearly so the review site queues it for a real check, not a silent accept.
    fallback = d.eg_applicable & (d.eg_source == "unresolved")
    d.loc[fallback, "ar_eg"] = d.loc[fallback, "ar_msa"]
    d.loc[fallback, "review_notes"] = "model_failed_fallback_to_msa"
    d.loc[fallback, "eg_model"] = "fallback=ar_msa"

    d["translated_by"] = ""
    d.loc[d.ar_msa != "", "translated_by"] = "Claude Opus 5.5"
    d.loc[(d.ar_eg != "") & d.eg_applicable, "translated_by"] = \
        d.loc[(d.ar_eg != "") & d.eg_applicable, "translated_by"] + " + " + d.loc[(d.ar_eg != "") & d.eg_applicable, "eg_model"]
    d["model"] = d["eg_model"]
    d["prompt_version"] = ""
    d.loc[d.eg_applicable, "prompt_version"] = "eg-v1"

    # review status: keep "pending" (website's job) except the 100 pilot terms a person already checked
    d["reviewer"] = d[["msa_reviewer", "eg_reviewer"]].apply(lambda r: "; ".join(x for x in r if x), axis=1)
    pilot_done = d.term_id.isin(pilot.term_id) & (d.ar_eg_reviewed.isin(["accepted", "corrected"]))
    d.loc[pilot_done, "review_status"] = "reviewed"

    d = d.drop(columns=["msa_reviewer", "eg_reviewer", "eg_model", "eg_source"])
    d.to_csv(TRANS / "dictionary_v1.csv", index=False, encoding="utf-8-sig")
    d.to_excel(TRANS / "dictionary_v1.xlsx", index=False)

    n = len(d)
    n_eg = int(d.eg_applicable.sum())
    msa_filled = (d.ar_msa != "").sum()
    eg_filled = ((d.ar_eg != "") & d.eg_applicable).sum()
    fallback_n = int(fallback.sum())
    reviewed = (d.review_status == "reviewed").sum()
    report = f"""# Step 6 - master dictionary filled

- terms total: {n} ; eg_applicable: {n_eg}
- ar_msa filled: {msa_filled}/{n} (source: Claude Opus 5.5 drafts, bulk-marked accepted in review_msa_done.xlsx - no named reviewer; **not yet clinician-reviewed**, queued for the review site)
- ar_eg filled: {eg_filled}/{n_eg}
  - pilot_reviewed (human-checked earlier): {int((eg.eg_source=='pilot_reviewed').sum())}
  - nilechat_full (this run): {int((eg.eg_source=='nilechat_full').sum())}
  - nilechat_retry (second pass on flagged terms): {int((eg.eg_source=='nilechat_retry').sum())}
  - fallback to ar_msa (model never returned usable Egyptian text): {fallback_n}
- review_status = "reviewed": {reviewed} (the pilot batch only) ; everything else is "pending" for the doctor-review website.

Next: load this file into the review website's database; nobody should treat ar_msa/ar_eg as final
until review_status = reviewed per term, especially the {fallback_n} fallback rows and anything
in the automatic-check "problems" columns of translation/llm_runs/*.csv.
"""
    (REPORTS / "06_translation_fill_report.md").write_text(report, encoding="utf-8")
    print(report)


if __name__ == "__main__":
    main()
