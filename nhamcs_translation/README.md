# NHAMCS 2022 -> Egyptian Arabic (NABD)

Bilingual (English + Arabic) version of the **10,207 valid records** of the NHAMCS 2022 emergency-department public-use file.
Valid = nurse triage level recorded (IMMEDR 1-5).

**Method:** the records contain no free text, only codes. The English text sits in the code labels:
2,895 unique terms (628 reasons for visit, 1,827 diagnoses, 248 injury causes, 83 category labels,
101 column names, 8 status values). Each term is translated once, reviewed by humans,
then joined back to every record by its code. Codes and numbers never pass through the LLM.

Each term gets two Arabic versions:
- `ar_msa` - exact Modern Standard Arabic medical wording (for clinicians, reports, the paper)
- `ar_eg`  - everyday Egyptian Arabic a patient would use (reasons for visit, diagnoses and injury causes;
  1-4 phrasings separated by " / "; feeds the Safety Gateway symptom vocabulary)

## Who writes what (decided 2026-11-18)

| Column | First draft by | Checked by |
| --- | --- | --- |
| `ar_msa` (all 2,895 terms) | Claude Opus 5.5 (`translation/msa_drafts_claude.tsv`) | team + clinician: accept / correct |
| `ar_eg` (2,703 complaint, diagnosis and injury terms) | Nile-Chat-4B (MBZUAI-Paris), from English + checked `ar_msa` | team: accept / correct |

Nobody translates from scratch. Every row is marked `accepted` or `corrected`; the grey draft column is kept,
so the paper can report how often each model was right (`reports/05_review_summary.md`).
Fine-tuning Nile-Chat is optional: only if the pilot acceptance rate is low.

## Pipeline

| Step | Command | Output |
| --- | --- | --- |
| 1 clean | `python scripts/01_inspect_clean.py` | `data/processed/nhamcs2022_valid_core_clean.csv` |
| 2 English labels | `python scripts/02_export_csv.py` | `nhamcs2022_valid_core_en.csv`, lookups |
| 3 dictionary | `python scripts/03_build_dictionary.py` | `translation/dictionary_v1.csv` (2,895 terms) |
| 4a check formal Arabic | `python scripts/05_review_and_build.py msa-sheet` | `translation/review_msa.xlsx` -> save as `review_msa_done.xlsx` |
| 4b Egyptian with Nile-Chat | Colab: `scripts/04_nilechat_colab.ipynb` (pilot -> review -> optional QLoRA -> full run) | `translation/llm_runs/*.csv` |
| 4c check Egyptian | `python scripts/05_review_and_build.py eg-sheet --run ...` | `translation/review_eg.xlsx` -> save as `review_eg_done.xlsx` |
| 5 build | `python scripts/05_review_and_build.py build --msa ... --eg ...` | `data/processed/nhamcs2022_bilingual_v1.csv`, `reports/05_review_summary.md` |

`build` refuses to make a *final* file while any row is unreviewed or any Egyptian phrasing is missing
(`--allow-unreviewed` makes a clearly named `_DRAFT` file for testing).

## Status (2026-11-18)

- Steps 1-3 done. 94 truncated complaint labels completed from the NHAMCS documentation (Appendix II); source typo "COVID-10" fixed.
- Formal Arabic drafted for all 2,895 terms; all pass the automatic checks. `translation/review_msa.xlsx` is ready for review.
- Nile-Chat notebook and scripts tested end to end with a dummy model (no GPU here); real runs happen on Colab.
- Old Qwen plan files are in `scripts/old_qwen_plan/` and `translation/old/` (kept for reference, not used).
- `_to_delete/` holds test outputs made with fake review data: delete that folder.

## Cleaning decisions (details in reports/01_inspection_report.md)

1. Raw code columns are never changed; cleaned values are new columns.
2. Temperature: tenths of deg F -> deg C. Vital-sign missing codes -> NaN plus a `*_status` column.
3. Implausible vitals are flagged, not removed (data-quality bounds, not clinical thresholds).
4. Unknown is never negative: if the chronic-condition item (115 records) or disposition item (42) was left blank, its flags are NA, not "No".
5. ICD-10-CM descriptions: `simple_icd_10_cm` 1.5.0 (April 2026 release); 2,048 exact, 23 after removing the ICD placeholder "X", 4 NHAMCS special codes (ZZZx) from the NHAMCS documentation. NHAMCS 2022 used the FY2022 edition.

## Data use

NHAMCS public-use data: NCHS Data User's Agreement - statistical reporting and analysis only, no attempt to identify any person or establishment, no linkage with identifiable data. Confirm redistribution of the bilingual file with the supervisor before publishing.

## Data in this repository

The repository is private and includes the NHAMCS 2022 ED public-use file (`data/raw/ed2022-stata.dta`) and the
generated record files in `data/processed/`. NCHS data-use rules apply (statistical use only, no attempt to identify
anyone). Confirm with the supervisor before making the repository or the bilingual file public. Source:
https://www.cdc.gov/nchs/ahcd/datasets_documentation_related.htm

## Working on Colab from GitHub

Open `scripts/04_nilechat_colab.ipynb` in Colab (File -> Open notebook -> GitHub, tick "include private repos").
In step 0a choose **Option B**: it clones this repo with a GitHub token. After each run, the last cell of
step 0a pushes the new files (model runs, review sheets) back to the branch, so the next person can continue.
