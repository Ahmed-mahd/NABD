"""Step 3a+ - Put LLM-drafted formal Arabic (ar_msa) into the training-terms file for human post-editing.

Machine-translation post-editing: an LLM drafts ar_msa, a person checks EVERY row and either accepts
it or corrects it. Egyptian phrasings (ar_eg) are written by the team from scratch.
The 200 test (reference) terms are NOT drafted: they stay fully human.

Input : translation/training_terms_to_translate.csv, translation/msa_drafts_claude.tsv (term_id <TAB> Arabic)
Output: translation/training_terms_review.xlsx  -> team edits, then saves as training_terms_translated.xlsx
"""
import importlib.util
from pathlib import Path
import pandas as pd
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.worksheet.datavalidation import DataValidation
from common import TRANS

spec = importlib.util.spec_from_file_location("t04", Path(__file__).with_name("04_translate_llm.py"))
t04 = importlib.util.module_from_spec(spec); spec.loader.exec_module(t04)

DRAFT_MODEL = "Claude Opus 5.5 (claude-opus-5-5), 2026-11-18"
ERROR_TYPES = ["omission", "addition", "negation", "severity", "timing", "laterality", "number",
               "wrong_term", "register", "critical_omission", "critical_wrong_term", "critical_other"]
RULES = [
    "WHAT TO DO, ROW BY ROW",
    "1. Read the English term and its context.",
    "2. Formal Arabic (ar_msa) is pre-filled with an AI draft. If it is correct and complete, set msa_review = accepted.",
    "   If anything is wrong or missing, edit ar_msa, set msa_review = corrected and pick an error_type.",
    "   Never edit ar_msa_draft (the grey column): we compare it with your final text to measure the AI's accuracy.",
    "3. Write ar_eg (where eg_applicable is True): 1-4 Egyptian phrasings separated by ' / ', most common first.",
    "   Example: Abdominal pain -> وجع في البطن / مغص / بطني بتوجعني. First person is fine. Arabic script only.",
    "   Write ar_eg yourself - no AI. Every phrasing must mean the same thing as the English term.",
    "4. Fill translator (your name). Clinicians fill checked_by for reason_for_visit and diagnosis_icd rows.",
    "",
    "FORMAL ARABIC RULES",
    "- Keep every qualifier: unspecified / NOS -> غير محدد; NEC -> غير مصنف في موضع آخر; left/right; acute/chronic; type and stage numbers.",
    "- Keep numbers and standard abbreviations (COVID-19, HIV, DVT) exactly as written.",
    "- critical_* error types: the draft could have changed a clinical decision (e.g. fainting translated as dizziness).",
    "",
    "WHEN FINISHED: save the file as translation/training_terms_translated.xlsx and run scripts/03c_build_training_jsonl.py",
]


def main():
    t = pd.read_csv(TRANS / "training_terms_to_translate.csv", dtype=str).fillna("")
    dr = pd.read_csv(TRANS / "msa_drafts_claude.tsv", sep="\t", header=None, names=["term_id", "ar_msa_draft"],
                     dtype=str, quoting=3)
    t = t.merge(dr, on="term_id", how="left").fillna({"ar_msa_draft": ""})
    missing = (t.ar_msa_draft == "").sum()
    t["auto_check"] = [";".join(t04.check(e, a, "", False)) for e, a in zip(t.english, t.ar_msa_draft)]
    t["ar_msa"] = t.ar_msa_draft
    t["msa_source"] = DRAFT_MODEL
    for c in ["msa_review", "error_type", "ar_eg", "translator", "checked_by", "notes"]:
        t[c] = ""
    t["frequency_records"] = t.frequency_records.astype(int)
    order = {"reason_for_visit": 0, "diagnosis_icd": 1, "injury_cause_icd": 2, "value_label": 3, "variable_name": 4, "status_value": 5}
    t = t.sort_values(["category", "frequency_records"], key=lambda s: s.map(order) if s.name == "category" else -s)
    cols = ["term_id", "split", "category", "english", "context", "frequency_records", "ar_msa_draft", "ar_msa",
            "msa_review", "error_type", "eg_applicable", "ar_eg", "translator", "checked_by", "notes", "auto_check", "msa_source"]
    t = t[cols]
    out = TRANS / "training_terms_review.xlsx"
    with pd.ExcelWriter(out, engine="openpyxl") as xw:
        t.to_excel(xw, index=False, sheet_name="terms")
        pd.DataFrame({"instructions": RULES}).to_excel(xw, index=False, sheet_name="rules")
        ws = xw.sheets["terms"]
        ws.freeze_panes = "E2"; ws.auto_filter.ref = ws.dimensions
        widths = {"A": 9, "B": 6, "C": 15, "D": 45, "E": 30, "F": 8, "G": 40, "H": 40, "I": 12, "J": 16,
                  "K": 8, "L": 40, "M": 12, "N": 12, "O": 20, "P": 10, "Q": 12}
        for col, w in widths.items():
            ws.column_dimensions[col].width = w
        grey = PatternFill("solid", fgColor="EEEEEE")
        n = len(t) + 1
        for row in range(2, n + 1):
            ws[f"G{row}"].fill = grey
            for c in "GHL":
                ws[f"{c}{row}"].alignment = Alignment(horizontal="right", wrap_text=True)
        for cell in ws[1]:
            cell.font = Font(bold=True)
        dv = DataValidation(type="list", formula1='"accepted,corrected"', allow_blank=True)
        ws.add_data_validation(dv); dv.add(f"I2:I{n}")
        dv2 = DataValidation(type="list", formula1='"' + ",".join(ERROR_TYPES) + '"', allow_blank=True)
        ws.add_data_validation(dv2); dv2.add(f"J2:J{n}")
        xw.sheets["rules"].column_dimensions["A"].width = 120
    print(f"{len(t)} rows -> {out.name}; drafts missing: {missing}; failing automatic checks: {(t.auto_check != '').sum()}")
    print(t.groupby("category").size().to_string())


if __name__ == "__main__":
    main()
