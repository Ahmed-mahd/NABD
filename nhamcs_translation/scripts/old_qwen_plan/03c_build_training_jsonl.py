"""Step 3b - Turn the human-translated terms into fine-tuning files (chat JSONL).

Input : translation/training_terms_translated.xlsx (or .csv) = training_terms_to_translate filled in
        translation/reference_set.csv (optional)            = 200 human reference terms -> test file
Output: translation/finetune/train.jsonl, val.jsonl, test.jsonl, build_report.md

Each line = one chat: system rules + a batch of English terms (user) + the human Arabic (assistant),
in exactly the format 04_translate_llm.py uses at inference, so training and use match.
"""
import argparse, importlib.util, json, random
from pathlib import Path
import pandas as pd
from common import TRANS

spec = importlib.util.spec_from_file_location("t04", Path(__file__).with_name("04_translate_llm.py"))
t04 = importlib.util.module_from_spec(spec); spec.loader.exec_module(t04)

BATCH = 8          # terms per training example (inference uses up to 15; mixing sizes helps)
REPEATS = 3        # each training term appears in 3 differently-shuffled batches


def load(path):
    path = Path(path)
    df = pd.read_excel(path, dtype=str) if path.suffix == ".xlsx" else pd.read_csv(path, dtype=str)
    df = df.fillna("")
    df["eg_applicable"] = df["eg_applicable"].astype(str).str.lower() == "true"
    return df


def validate(df, name):
    problems = []
    for r in df.itertuples():
        p = t04.check(r.english, r.ar_msa, r.ar_eg, r.eg_applicable)
        if p:
            problems.append((r.term_id, r.english, ";".join(p)))
    if problems:
        print(f"{name}: {len(problems)} rows fail automatic checks (fix them first):")
        for x in problems[:20]:
            print("  ", x)
    return problems


def check_post_editing(df):
    """If ar_msa was drafted by an LLM, every row must be reviewed by a person, and the review must be consistent."""
    if "ar_msa_draft" not in df:
        return [], []
    errs = []
    for r in df.itertuples():
        changed = r.ar_msa.strip() != r.ar_msa_draft.strip()
        if r.msa_review not in ("accepted", "corrected"):
            errs.append((r.term_id, "msa_review must be 'accepted' or 'corrected'"))
        elif r.msa_review == "accepted" and changed:
            errs.append((r.term_id, "marked accepted but ar_msa differs from the draft -> mark corrected"))
        elif r.msa_review == "corrected" and not changed:
            errs.append((r.term_id, "marked corrected but ar_msa equals the draft"))
        elif r.msa_review == "corrected" and not r.error_type:
            errs.append((r.term_id, "corrected rows need an error_type"))
    acc = (df.msa_review == "accepted").sum(); cor = (df.msa_review == "corrected").sum()
    stats = [f"- AI-drafted formal Arabic reviewed by people: {acc + cor} of {len(df)} rows",
             f"- accepted unchanged: {acc} ({acc / max(len(df), 1):.1%}); corrected: {cor} ({cor / max(len(df), 1):.1%})",
             f"- critical corrections: {df.error_type.str.contains('critical').sum()}"]
    for cat, g in df.groupby("category"):
        stats.append(f"  - {cat}: {(g.msa_review == 'corrected').mean():.1%} corrected")
    et = df[df.error_type != ""].error_type.str.split(r"[;,]\s*").explode().value_counts()
    stats += [f"  - error {k}: {v}" for k, v in et.items()]
    return errs, stats


def examples(df, repeats, batch, seed):
    rows = []
    rnd = random.Random(seed)
    for rep in range(repeats):
        for cat, g in df.groupby("category"):
            idx = list(g.index); rnd.shuffle(idx)
            size = batch if rep == 0 else rnd.choice([4, 8, 12])
            for i in range(0, len(idx), size):
                b = df.loc[idx[i:i + size]]
                msgs = t04.build_messages(b, None)
                answer = [{"id": r.term_id, "ar_msa": r.ar_msa, "ar_eg": r.ar_eg if r.eg_applicable else ""}
                          for r in b.itertuples()]
                msgs.append({"role": "assistant", "content": json.dumps(answer, ensure_ascii=False)})
                rows.append({"messages": msgs})
    rnd.shuffle(rows)
    return rows


def write(rows, path):
    with open(path, "w", encoding="utf-8") as f:
        for r in rows:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--translated", default=str(TRANS / "training_terms_translated.xlsx"))
    ap.add_argument("--allow-errors", action="store_true")
    a = ap.parse_args()
    out = TRANS / "finetune"; out.mkdir(exist_ok=True)

    t = load(a.translated)
    empty = t[t.ar_msa == ""]
    if len(empty):
        raise SystemExit(f"{len(empty)} rows still have no ar_msa - finish translation first.")
    if validate(t, "training terms") and not a.allow_errors:
        raise SystemExit("Stopped. Fix the rows above or rerun with --allow-errors.")
    pe_errs, pe_stats = check_post_editing(t)
    if pe_errs:
        print(f"{len(pe_errs)} rows not properly reviewed (first 20):")
        for x in pe_errs[:20]:
            print("  ", x)
        raise SystemExit("Stopped: every AI-drafted row must be reviewed by a person (no --allow-errors for this).")

    train, val = t[t.split == "train"], t[t.split == "val"]
    tr, va = examples(train, REPEATS, BATCH, 1), examples(val, 1, BATCH, 2)
    write(tr, out / "train.jsonl"); write(va, out / "val.jsonl")
    lines = [f"- train: {len(train)} terms -> {len(tr)} chat examples ({REPEATS} shuffled passes)",
             f"- val: {len(val)} terms -> {len(va)} chat examples"]

    ref_path = TRANS / "reference_set.csv"
    if ref_path.exists():
        ref = pd.read_csv(ref_path, dtype=str).fillna("")
        ref = ref.rename(columns={"ar_msa_ref": "ar_msa", "ar_eg_ref": "ar_eg"})
        ref["eg_applicable"] = ref["eg_applicable"].str.lower() == "true"
        ref = ref[ref.ar_msa != ""]
        leak = set(ref.term_id) & set(t.term_id)
        if leak:
            raise SystemExit(f"{len(leak)} test terms also in training data - remove them.")
        te = examples(ref, 1, BATCH, 3)
        write(te, out / "test.jsonl")
        lines.append(f"- test: {len(ref)} reference terms -> {len(te)} chat examples (never used for training)")
    else:
        lines.append("- test: translation/reference_set.csv not found yet (human reference set)")
    lines += [""] + pe_stats
    (out / "build_report.md").write_text("# Fine-tuning data\n\n" + "\n".join(lines), encoding="utf-8")
    print("\n".join(lines))


if __name__ == "__main__":
    main()
