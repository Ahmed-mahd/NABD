# Step 6 - master dictionary filled

- terms total: 2895 ; eg_applicable: 2703
- ar_msa filled: 2895/2895 (source: Claude Opus 5.5 drafts, bulk-marked accepted in review_msa_done.xlsx - no named reviewer; **not yet clinician-reviewed**, queued for the review site)
- ar_eg filled: 2703/2703
  - pilot_reviewed (human-checked earlier): 100
  - nilechat_full (this run): 2529
  - nilechat_retry (second pass on flagged terms): 67
  - fallback to ar_msa (model never returned usable Egyptian text): 7
- review_status = "reviewed": 100 (the pilot batch only) ; everything else is "pending" for the doctor-review website.

Next: load this file into the review website's database; nobody should treat ar_msa/ar_eg as final
until review_status = reviewed per term, especially the 7 fallback rows and anything
in the automatic-check "problems" columns of translation/llm_runs/*.csv.
