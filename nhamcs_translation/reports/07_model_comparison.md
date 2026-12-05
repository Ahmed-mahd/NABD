# Step 7 - Model comparison: Nile-Chat-4B vs Qwen2.5-3B-Instruct vs Gemma-3-4B-it

Three local models were run on the same hardware (RTX 3050 Ti, 4GB VRAM, 4-bit NF4
quantization) to generate the Egyptian Arabic (`ar_eg`) column, each given the same
checked Modern Standard Arabic (`ar_msa`) as context and the same few-shot prompt
(`--mode eg`, `scripts/04_translate_llm.py`). Raw outputs: `translation/llm_runs/
{nilechat,qwen,gemma}_eg_full.csv`.

**Scope caveat**: Nile-Chat was run on 2026-11-22, before a later fix to
`03_build_dictionary.py` recovered 94 previously-truncated reason-for-visit labels.
Its run therefore covers 2,603 terms, not the current 2,703 `eg_applicable` terms;
Qwen and Gemma cover the full, current 2,703. The percentages below are each
model's own ok-rate over its own scope and are directly comparable; absolute counts
are not (Nile-Chat is missing ~100 terms the other two have).

## Summary

| Model | Terms attempted | ok | check | ok rate | Observed speed (batch=10, 4-bit) | Wall time |
| --- | --- | --- | --- | --- | --- | --- |
| Nile-Chat-4B | 2,603 | 2,529 | 74 | **97.2%** | 3.7s/term (stable throughout) | 2h 41m |
| Qwen2.5-3B-Instruct | 2,703 | 2,549 | 154 | 94.3% | 7.5s/term (steady-state; see note) | ~6.5h (incl. one restart) |
| Gemma-3-4B-it | 2,703 | 2,697 | 6 | **99.8%** | 4.4s/term (stable throughout) | 3h 16m |

Qwen's wall time includes a session interruption (the host was restarted mid-run;
the pipeline resumed cleanly with no data loss) and two restarts while tuning
`--max-new-tokens` down from 1536 to 400 to cut the cost of its rambling failures
(see "Failure modes" below). Its steady-state throughput even after that tuning
was still ~2x slower per term than the other two models — not an artifact of the
interruption.

## Failure modes (what "check" actually means per model)

Every output is machine-checked (`check()` in `04_translate_llm.py`) for: Arabic
script present, no stray Latin words, no silently-dropped generation, and a
sane phrasing count (≤5 phrasings separated by " / "). "check" means it failed at
least one of these and needs human review — it does not mean the translation is
necessarily wrong, only unverified. The three models fail in very different ways:

| Problem | Nile-Chat (74) | Qwen (154) | Gemma (6) |
| --- | --- | --- | --- |
| `eg_missing` (no colloquial phrasing produced at all) | 69 | 1 | 0 |
| `eg_too_many_phrasings` (>5 phrasings) | 1 | 67 | 0 |
| `latin_words` (stray English leaked into the Arabic) | 0 | 52 | 6 |
| `not_returned` (generation failed/timed out even after a single-item retry) | 4 | 34 | 0 |

- **Nile-Chat** almost never hallucinates or leaks English; when it fails, it
  simply declines to produce a colloquial phrasing (`eg_missing`).
- **Qwen** is the only model with a real, previously-undiagnosed bug: it would
  reliably emit a JSON list with one stray extra `}` before the closing `]`
  (`...}}]`), which failed strict parsing. Patched by retrying malformed JSON
  through `json_repair.repair_json()` before giving up (see commit history). A
  small, consistent set of ~30-40 terms also reliably loop/ramble to the full
  token budget on retry regardless of the cap — a genuine model limitation, not
  a bug, and the main reason it is slower.
- **Gemma** essentially never fails outside of an occasional stray Latin word
  (e.g. a medication name); it never produced `eg_missing`, excess phrasings,
  or an unparseable response across all 2,703 terms.

## Quality beyond the automated checks

The automated checks catch formatting problems, not meaning. Spot-checking a
random sample plus a few terms known to be hard surfaced real content issues the
"ok" status does not catch:

| Term (English) | Nile-Chat | Qwen | Gemma |
| --- | --- | --- | --- |
| Sneezing | عطسة / عطست | عط**شان** / عطسة / عطس في الأنف الشوكي | العطس / عطست / عندي عطس |
| Acute bronchiolitis due to RSV | التهاب القصيبات الحاد بسبب الفيروس المخلوي التنفسي / قصبي اتصاب | التهاب القصبات / قصباتي بتلوث / قصباتي ملوثة | التهاب قصيبات / قصبي بتوجعني / **الدنيا بتلف** |
| Other secondary pulmonary hypertension | ارتفاع ضغط دم رئوي ثانوي تاني | ارتفاع ضغط رئوي ثانوي / ضغط رئوي ثانوي آخر / ضغط رئوي ثانوي مختلف | ارتفاع ضغط رئوي / ضغط في الرئة / **ريحي** |
| Diarrhea (reported earlier, see 04_translate_llm.py debugging) | — | **mistranslated `ar_msa` as "nausea and cramping"** | — |

Notable issues found:
- **Qwen** produced "عطشان" ("thirsty") as its first phrasing for *Sneezing* — a
  clear hallucination unrelated to the term — and used register that drifts from
  colloquial into odd medical-sounding phrases ("قصباتي ملوثة" = "my bronchi are
  polluted", for a viral bronchiolitis). It separately mistranslated "Diarrhea"
  at the `ar_msa` stage as nausea/cramping, caught during interactive debugging.
- **Gemma**, despite the best automated pass rate, produced at least two
  phrasings that read as wrong or off-topic for the clinical term: "ريحي" (an
  ambiguous colloquial fragment) for pulmonary hypertension, and "الدنيا بتلف"
  ("the world is spinning", a dizziness phrase) for bronchiolitis — neither is
  obviously what an Egyptian patient would say for these specific diagnoses.
- **Nile-Chat** stayed closest to literal, safe phrasings in all sampled cases;
  it is the most conservative of the three (consistent with being purpose-built
  for Egyptian Arabic rather than a general instruction model).

**This is exactly why the doctor-review website step cannot be skipped**: no
model, including the best-scoring one by automated checks (Gemma), can be
trusted on clinical meaning without a human pass. The "ok" rate measures
*format*, not *correctness*.

## Recommendation

- Automated-check pass rate ranking: **Gemma (99.8%) > Nile-Chat (97.2%) > Qwen
  (94.3%)**.
- Speed ranking: **Nile-Chat (3.7s) ≈ Gemma (4.4s) < Qwen (7.5s)**, on this GPU.
- On both axes, **Gemma-3-4B-it is the strongest general-purpose model of the
  three** for this task, with Nile-Chat a close second (and the lowest-risk
  choice for Egyptian-specific register, being purpose-built for it). Qwen is
  the weakest fit here: slowest, highest failure rate, and the only model with
  a clear hallucination observed in spot-checking.
- None of this replaces human review. All three models' raw outputs still carry
  `review_status = "pending"` and are intended as draft input to the
  doctor-review website, not as final translations.

## Files

- `translation/llm_runs/nilechat_eg_full.csv` — Nile-Chat-4B raw output (2,603 terms)
- `translation/llm_runs/qwen_eg_full.csv` — Qwen2.5-3B-Instruct raw output (2,703 terms)
- `translation/llm_runs/gemma_eg_full.csv` — Gemma-3-4B-it raw output (2,703 terms)
- `translation/review_eg_done_nilechat.xlsx` — the only one of the three with a
  completed human review pass so far (100-term pilot, done before this benchmark
  was scoped out)
