"""Step 4 - Generate Egyptian Arabic phrasings with Nile-Chat (run on Google Colab with a GPU).

Workflow (minimum human effort):
  formal Arabic (ar_msa)   : drafted by Claude, checked by a person   -> translation/review_msa_done.xlsx
  Egyptian Arabic (ar_eg)  : written by Nile-Chat from English + checked ar_msa  (this script, --mode eg)
  then a person reviews the Egyptian phrasings (05_review_and_build.py eg-sheet)

Only unique terms are sent to the model; codes and numbers never are.

Colab:
    !pip install -q transformers accelerate bitsandbytes pandas openpyxl
    !python scripts/04_translate_llm.py --mode eg --msa-file translation/review_msa_done.xlsx --run nilechat_eg_v1 --limit 100
    (rerun without --limit to finish; the run resumes where it stopped)

Local test without a GPU:
    python scripts/04_translate_llm.py --mode eg --backend dummy --run dummy_eg --limit 40

Models: MBZUAI-Paris/Nile-Chat-4B (default, Egyptian Arabic, Gemma 3 based), MBZUAI-Paris/Nile-Chat-12B (needs L4/A100).
--mode both : older mode that asks the model for ar_msa and ar_eg together (kept for comparison).
"""
import argparse, json, re, time
from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
TRANS = ROOT / "translation"
DEFAULT_MODEL = "MBZUAI-Paris/Nile-Chat-4B"
CATEGORY_ORDER = {"reason_for_visit": 0, "diagnosis_icd": 1, "injury_cause_icd": 2, "value_label": 3, "variable_name": 4, "status_value": 5}

SYSTEM_EG = """You are a native Egyptian Arabic speaker helping an Egyptian telemedicine app understand patients.
For each medical term you receive the English term and its formal Arabic (MSA) translation.
Write how an Egyptian patient or family member would say it in everyday Egyptian Arabic:
- 1 to 4 short phrasings separated by " / ", the most common first. Example: "وجع في البطن / مغص / بطني بتوجعني".
- Arabic script only (no Arabizi, no English words except standard abbreviations such as HIV or COVID-19).
- First person is fine ("صدري بيوجعني"). Keep it natural and short.
- Every phrasing must mean the same thing as the term. Do not add a different or vaguer complaint. Keep left/right and body parts.
- If Egyptians simply use the formal word, repeat it.
Answer with a JSON list only, same order: [{"id": "...", "ar_eg": "..."}, ...]"""

SYSTEM_BOTH = """You are a professional medical translator from English into Arabic for an Egyptian telemedicine project.
For every term return "ar_msa" (exact Modern Standard Arabic medical wording, keep every qualifier; NOS/unspecified -> غير محدد)
and, only when "eg" is true, "ar_eg" (1 to 4 everyday Egyptian Arabic phrasings separated by " / ", most common first; otherwise "").
Keep numbers and standard abbreviations. Answer with a JSON list only: [{"id": "...", "ar_msa": "...", "ar_eg": "..."}, ...]"""
PROMPT_VERSION = {"eg": "eg-v1", "both": "both-v2"}

ARABIC = re.compile(r"[؀-ۿ]")
ALLOWED_LATIN = {"COVID", "HIV", "AIDS", "ECG", "EKG", "CT", "MRI", "ICD", "NOS", "NEC", "PA", "APRN", "CHIP", "HMO", "ED", "ESA", "DOA", "AMA", "BMI", "MSA", "CSTRATM", "CPSUM", "RACER", "ETHNIC", "DVT", "PE", "DM", "FU", "SARS", "CoV", "ALL", "PTSD", "STEMI", "NSTEMI", "ST", "SS", "LDH", "PSA", "SIRS", "NSAID", "CVA", "CKD", "COPD", "CHF", "CAD", "IHD", "ESRD", "OSA", "LWBS", "LBTC", "ADD", "EEG", "CM"}


def check(english, ar_msa, ar_eg, eg_applicable):
    """Automatic checks on one term; returns a list of problems (empty = ok)."""
    probs = []
    if not ar_msa or not ARABIC.search(ar_msa):
        probs.append("msa_missing_or_not_arabic")
    if eg_applicable and (not ar_eg or not ARABIC.search(ar_eg)):
        probs.append("eg_missing")
    if ar_eg:
        parts = [p.strip() for p in ar_eg.split("/")]
        if any(not p for p in parts):
            probs.append("eg_empty_phrasing")
        if len(parts) > 5:
            probs.append("eg_too_many_phrasings")
    latin = set(re.findall(r"[A-Za-z]{2,}", (ar_msa or "") + " " + (ar_eg or ""))) - ALLOWED_LATIN
    if latin:
        probs.append("latin_words:" + "|".join(sorted(latin))[:60])
    digits_en = sorted(re.findall(r"\d+", english))
    ar_norm = (ar_msa or "").translate(str.maketrans("٠١٢٣٤٥٦٧٨٩", "0123456789"))
    if sorted(re.findall(r"\d+", ar_norm)) != digits_en:
        probs.append("numbers_changed")
    return probs


def load_examples():
    return pd.read_csv(TRANS / "seed_examples.csv").fillna("")


def build_messages(batch, examples=None, mode="eg"):
    """Prompt shared by inference AND fine-tuning. examples=None -> no few-shot (use with a fine-tuned adapter)."""
    if mode == "eg":
        items = [{"id": r.term_id, "term": r.english, "msa": r.ar_msa} for r in batch.itertuples()]
        msgs = [{"role": "system", "content": SYSTEM_EG}]
        if examples is not None:
            ex = examples[examples.ar_eg != ""]
            msgs += [{"role": "user", "content": json.dumps([{"id": f"E{i}", "term": r.english, "msa": r.ar_msa}
                                                             for i, r in enumerate(ex.itertuples())], ensure_ascii=False)},
                     {"role": "assistant", "content": json.dumps([{"id": f"E{i}", "ar_eg": r.ar_eg}
                                                                  for i, r in enumerate(ex.itertuples())], ensure_ascii=False)}]
        return msgs + [{"role": "user", "content": json.dumps(items, ensure_ascii=False)}]
    items = [{"id": r.term_id, "category": r.category, "term": r.english, "eg": bool(r.eg_applicable)} for r in batch.itertuples()]
    msgs = [{"role": "system", "content": SYSTEM_BOTH}]
    if examples is not None:
        msgs += [{"role": "user", "content": json.dumps([{"id": f"E{i}", "category": r.category, "term": r.english, "eg": bool(r.ar_eg)}
                                                         for i, r in enumerate(examples.itertuples())], ensure_ascii=False)},
                 {"role": "assistant", "content": json.dumps([{"id": f"E{i}", "ar_msa": r.ar_msa, "ar_eg": r.ar_eg}
                                                              for i, r in enumerate(examples.itertuples())], ensure_ascii=False)}]
    return msgs + [{"role": "user", "content": json.dumps(items, ensure_ascii=False)}]


def parse(text, batch):
    """Extract the JSON list; return {term_id: dict}.
    Some models (observed with Qwen2.5) emit near-valid JSON with a stray brace or
    similar slip; json_repair fixes these without silently inventing content."""
    m = re.search(r"\[.*\]", text, re.S)
    if not m:
        return {}
    try:
        data = json.loads(m.group(0))
    except json.JSONDecodeError:
        try:
            from json_repair import repair_json
            data = json.loads(repair_json(m.group(0)))
        except Exception:
            return {}
    if not isinstance(data, list):
        return {}
    ids = set(batch.term_id)
    return {d.get("id"): d for d in data if isinstance(d, dict) and d.get("id") in ids}


class DummyBackend:
    name = "dummy"
    def generate(self, messages):
        items = json.loads(messages[-1]["content"])
        return json.dumps([{"id": i["id"], "ar_msa": "ترجمة تجريبية " + " ".join(re.findall(r"\d+", i["term"])),
                            "ar_eg": "عامية تجريبية / كلام تاني"} for i in items], ensure_ascii=False)


class HFBackend:
    def __init__(self, model_id, load_4bit, max_new_tokens, adapter=None, device_map="auto"):
        import torch
        from transformers import AutoModelForCausalLM, AutoTokenizer, BitsAndBytesConfig
        self.name = model_id
        self.tok = AutoTokenizer.from_pretrained(model_id)
        bf16 = torch.cuda.is_available() and torch.cuda.is_bf16_supported()
        dtype = torch.bfloat16 if bf16 else torch.float16
        kw = {"device_map": device_map, "torch_dtype": dtype}
        if load_4bit:
            kw["quantization_config"] = BitsAndBytesConfig(load_in_4bit=True, bnb_4bit_compute_dtype=dtype, bnb_4bit_quant_type="nf4")
        self.model = AutoModelForCausalLM.from_pretrained(model_id, **kw)
        if adapter:                                    # fine-tuned LoRA weights
            from peft import PeftModel
            self.model = PeftModel.from_pretrained(self.model, adapter)
            self.name = f"{model_id}+{Path(adapter).name}"
        self.max_new_tokens = max_new_tokens

    def generate(self, messages):
        import torch
        try:
            prompt = self.tok.apply_chat_template(messages, tokenize=False, add_generation_prompt=True)
        except Exception:
            # some chat templates reject a "system" role: fold it into the first user turn
            merged = [dict(m) for m in messages if m["role"] != "system"]
            merged[0]["content"] = "\n\n".join(m["content"] for m in messages if m["role"] == "system") + "\n\n" + merged[0]["content"]
            prompt = self.tok.apply_chat_template(merged, tokenize=False, add_generation_prompt=True)
        inputs = self.tok(prompt, return_tensors="pt", add_special_tokens=False).to(self.model.device)
        with torch.no_grad():
            out = self.model.generate(**inputs, max_new_tokens=self.max_new_tokens, do_sample=False)
        return self.tok.decode(out[0][inputs["input_ids"].shape[1]:], skip_special_tokens=True)


def read_table(path):
    path = Path(path)
    return (pd.read_excel(path, dtype=str) if path.suffix == ".xlsx" else pd.read_csv(path, dtype=str)).fillna("")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--mode", choices=["eg", "both"], default="eg")
    ap.add_argument("--backend", choices=["hf", "dummy"], default="hf")
    ap.add_argument("--model", default=DEFAULT_MODEL)
    ap.add_argument("--run", required=True, help="name of this run, e.g. nilechat_eg_v1")
    ap.add_argument("--msa-file", default="", help="eg mode: file with term_id + checked ar_msa (default: Claude drafts)")
    ap.add_argument("--batch-size", type=int, default=12)
    ap.add_argument("--load-4bit", action="store_true")
    ap.add_argument("--device-map", default="auto", help='e.g. "cuda:0" to force everything onto one GPU')
    ap.add_argument("--max-new-tokens", type=int, default=1536)
    ap.add_argument("--limit", type=int, default=0, help="only the first N pending terms (pilot)")
    ap.add_argument("--categories", default="", help="comma list, e.g. reason_for_visit")
    ap.add_argument("--adapter", default="", help="fine-tuned LoRA adapter folder")
    ap.add_argument("--no-shots", action="store_true", help="no few-shot examples (use with an adapter)")
    ap.add_argument("--terms-file", default="", help="CSV/XLSX with term_id: only these terms")
    ap.add_argument("--exclude-file", default="", help="CSV/XLSX with term_id: skip these terms")
    a = ap.parse_args()

    d = pd.read_csv(TRANS / "dictionary_v1.csv", dtype=str).fillna("")
    d["eg_applicable"] = d["eg_applicable"].str.lower() == "true"
    d["frequency_records"] = d["frequency_records"].astype(int)
    if a.mode == "eg":
        d = d[d.eg_applicable]
        if a.msa_file:
            msa = read_table(a.msa_file)[["term_id", "ar_msa"]]
        else:
            msa = pd.read_csv(TRANS / "msa_drafts_claude.tsv", sep="\t", header=None, names=["term_id", "ar_msa"], dtype=str, quoting=3)
            print("NOTE: using unchecked Claude drafts for ar_msa (pass --msa-file after review)")
        d = d.drop(columns=[c for c in ("ar_msa", "ar_eg") if c in d]).merge(msa, on="term_id", how="left").fillna({"ar_msa": ""})
    if a.categories:
        d = d[d.category.isin(a.categories.split(","))]
    if a.terms_file:
        d = d[d.term_id.isin(read_table(a.terms_file).term_id)]
    if a.exclude_file:
        d = d[~d.term_id.isin(read_table(a.exclude_file).term_id)]
    d = d.sort_values(["category", "frequency_records"], key=lambda s: s.map(CATEGORY_ORDER) if s.name == "category" else -s)

    out_dir = TRANS / "llm_runs"; out_dir.mkdir(exist_ok=True)
    out_path = out_dir / f"{a.run}.csv"
    done = set(pd.read_csv(out_path, dtype=str).query("status == 'ok'").term_id) if out_path.exists() else set()
    todo = d[~d.term_id.isin(done)]
    if a.limit:
        todo = todo.head(a.limit)
    print(f"{len(d)} terms in scope, {len(done)} already done, generating {len(todo)}  [mode={a.mode}]")

    backend = DummyBackend() if a.backend == "dummy" else HFBackend(a.model, a.load_4bit, a.max_new_tokens, a.adapter or None, a.device_map)
    examples = None if a.no_shots else load_examples()

    def run_batch(batch):
        raw = backend.generate(build_messages(batch, examples, a.mode))
        got = parse(raw, batch)
        recs = []
        for r in batch.itertuples():
            g = got.get(r.term_id)
            msa = r.ar_msa if a.mode == "eg" else (g or {}).get("ar_msa", "")
            eg = str((g or {}).get("ar_eg", "")).strip()
            probs = check(r.english if a.mode == "both" else "", msa if a.mode == "both" else "س", eg, r.eg_applicable) if g else ["not_returned"]
            recs.append({"term_id": r.term_id, "category": r.category, "english": r.english, "ar_msa": msa, "ar_eg": eg,
                         "status": "ok" if not probs else "check", "problems": ";".join(probs), "model": backend.name,
                         "prompt_version": PROMPT_VERSION[a.mode], "run": a.run, "time": time.strftime("%Y-%m-%d %H:%M:%S")})
        return recs

    t0 = time.time()
    for start in range(0, len(todo), a.batch_size):
        batch = todo.iloc[start:start + a.batch_size]
        recs = run_batch(batch)
        missing = [r["term_id"] for r in recs if r["problems"] == "not_returned"]
        if missing and len(batch) > 1:          # retry dropped terms one by one
            for tid in missing:
                single = run_batch(batch[batch.term_id == tid])
                recs = [x for x in recs if x["term_id"] != tid] + single
        pd.DataFrame(recs).to_csv(out_path, mode="a", header=not out_path.exists(), index=False, encoding="utf-8-sig")
        n = start + len(batch)
        print(f"{n}/{len(todo)} done  ({(time.time() - t0) / n:.1f}s per term)", flush=True)

    res = pd.read_csv(out_path, dtype=str).drop_duplicates("term_id", keep="last")
    print(res.status.value_counts().to_string())


if __name__ == "__main__":
    main()
