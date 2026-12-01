"""Step 3 - Build the translation dictionary: one row per unique English term.

Every term is translated once, reviewed once, then joined back to all records by code,
so codes and numbers never pass through the LLM.
Outputs:
  translation/dictionary_v1.csv (+ .xlsx for reviewers)
  reports/03_dictionary_report.md
"""
import re, shutil, subprocess
import pandas as pd
from common import (PROC, TRANS, REPORTS, RAW, CORE_VARS, NUMERIC_LABEL_VARS, load_raw)


def rfv_full_labels():
    """The Stata labels cut reason-for-visit text at ~40 characters ("Symptoms of face, not elsewhere class...").
    Recover the full wording from Appendix II of the NHAMCS documentation PDF (codes written there as 1046.0)."""
    pdf = RAW / "doc22-ed-508.pdf"
    if not pdf.exists() or not shutil.which("pdftotext"):
        return None
    lines = subprocess.run(["pdftotext", "-layout", str(pdf), "-"], capture_output=True, text=True).stdout.split("\n")
    start = max(i for i, l in enumerate(lines) if l.strip() == "APPENDIX II")
    end = next(i for i, l in enumerate(lines) if l.strip() == "APPENDIX III" and i > start)
    app = lines[start:end]
    code_line = re.compile(r"^\s*(\d{4})\.(\d)\s+(\S.*)$")
    out = {}
    for i, l in enumerate(app):
        m = code_line.match(l)
        if not m:
            continue
        code = int(m.group(1)) * 10 + int(m.group(2))
        t = m.group(3).strip()
        j = i + 1
        while j < len(app) and app[j].strip() and not code_line.match(app[j]) and len(t) < 200:
            nxt = app[j].strip()
            if t.endswith((",", "-", " and", " or", "/")) or (t[-1:].isalpha() and nxt[:1].islower()):
                t = f"{t} {nxt}"; j += 1
            else:
                break
        t = re.split(r"\s+-\s+Code also|\s+Code also", t)[0].strip()
        out.setdefault(code, t)
    return out


SOURCE_TYPOS = {"Post COVID-10 condition": "Post COVID-19 condition"}   # typo in the NHAMCS label

MANUAL_FULL = {   # checked by hand against Appendix II of doc22-ed-508.pdf (sub-code + its section heading)
    10460: "Symptoms of face, NEC",
    10801: "Infant crying too much, fussy, fidgety, irritable, cranky",
    13401: "Infection, inflammation, swelling of eyelids",
    16003: "Changes in size, color, shape, or odor of stools",
    16101: "Pain of liver, gallbladder, and biliary tract",
    17001: "Pain, aching, soreness, tenderness, painful erection of penis",
    17002: "Infection, inflammation, swelling of penis",
    17151: "Pain, aching, tenderness of the scrotum and testes",
    17152: "Swelling, inflammation of the scrotum and testes",
    17401: "Excessively heavy menstrual flow (menorrhagia)",
    17403: "Abnormal material in menstrual flow, including clots",
    18802: "Dryness, peeling, scaliness, roughness of skin",
    18853: "Brittle, breaking, splitting, cracked, ridged nails",
    58050: "Motor vehicle accident, type of injury unspecified",   # not printed in the PDF; completed from the label
    59300: "Complications of surgical or medical procedures and treatments",
}


def musculoskeletal(code, label, labels):
    """RFV 19000-19749: every body part has the same sub-codes (1 pain, 2 cramps, 3 stiffness).
    The PDF prints this block as a table, so rebuild truncated ones from the pattern and the heading."""
    if not (19000 <= code < 19750):
        return None
    sub, heading = code % 50, labels.get(code // 50 * 50, "")
    part = re.sub(r"^Symptoms of |\s*symptoms$", "", heading).strip()
    prefix = label[:-3].strip()
    if sub == 1:
        return prefix[: prefix.lower().index("pain")] + "pain, ache, soreness, discomfort"
    if sub == 2:
        return prefix[: prefix.lower().index("cramps")] + "cramps, contractures, spasms"
    if sub == 3:
        return f"Limitation of movement, stiffness of {part[0].lower() + part[1:]}"
    return None


def complete(code, label, full, labels=None, fulls=None):
    """Combine a truncated label ("Contusions/abrasions/bruises of head,...") with the PDF wording
    ("Head, neck, and face") -> "Contusions/abrasions/bruises of head, neck, and face"."""
    if code in MANUAL_FULL:
        return MANUAL_FULL[code]
    prefix = label[:-3].strip()
    if not full:
        return label
    if full.lower().startswith(prefix.lower()[: min(len(prefix), 15)]):
        return full
    if "--" in prefix:                              # "Discharge from eye--tearing..." -> keep the heading
        return f"{prefix.split('--')[0].strip()}: {full}"
    first = re.sub(r"[^a-z]", "", full.split()[0].lower())
    for m in reversed(list(re.finditer(r"[A-Za-z]+", prefix))):   # where the site starts in the prefix
        w = m.group(0).lower()
        if m.start() > 0 and len(w) >= 3 and (first.startswith(w) or w.startswith(first)):
            return prefix[: m.start()] + full[0].lower() + full[1:]
    return full


RFV_MODULES = {1: "Symptom", 2: "Disease", 3: "Diagnostic/screening/preventive", 4: "Treatment",
               5: "Injury/adverse effect", 6: "Test result", 7: "Administrative", 8: "Uncodable"}

# Descriptions of columns created in step 1 (need Arabic headers too)
DERIVED = {
    "temp_c": "Temperature (deg C)", "heart_rate": "Heart rate per minute", "resp_rate": "Respiratory rate per minute",
    "sbp": "Systolic blood pressure (mmHg)", "dbp": "Diastolic blood pressure (mmHg)", "spo2": "Oxygen saturation (%)",
    "pain_0_10": "Pain score (0-10)", "chronic_status": "Chronic conditions item status",
    "disposition_status": "Disposition item status", "rfv": "Reason for visit", "diag_icd": "Diagnosis (ICD-10-CM)",
    "cause_icd": "Cause of injury (ICD-10-CM)", "status": "Measurement status", "implausible": "Implausible value flag",
}
STATUS_VALUES = {"measured": "Measured", "blank": "Blank (not recorded)", "unknown": "Unknown",
                 "not_applicable": "Not applicable", "doppler_only": "Measured by Doppler only (no number)",
                 "palpated_or_doppler": "Palpated or Doppler (no number)", "recorded": "Recorded",
                 "item_blank": "Whole item left blank"}


def main():
    df, var_labels, value_labels, var_to_set = load_raw()
    core = pd.read_csv(PROC / "nhamcs2022_valid_core_clean.csv", dtype={"ARRTIME": str})
    icd = pd.read_csv(PROC / "icd10cm_lookup.csv")
    rows = []

    def add(category, key, english, context, freq, eg_applicable):
        rows.append({"category": category, "key": str(key), "english": english, "context": context,
                     "frequency_records": int(freq), "eg_applicable": eg_applicable})

    # 1. Variable names (column headers)
    for v in CORE_VARS:
        add("variable_name", v, var_labels.get(v, v), "core variable", len(core), False)
    for k, e in DERIVED.items():
        add("variable_name", k, e, "derived column", len(core), False)

    # 2. Value labels of categorical core variables, deduplicated by English text
    seen = {}
    for v in CORE_VARS:
        s = var_to_set.get(v)
        if not s or v in NUMERIC_LABEL_VARS or s == "RFVF":
            continue
        counts = core[v].value_counts()
        for code, n in counts.items():
            text = value_labels[s].get(int(code))
            if text is None:
                continue
            if text in seen:
                seen[text]["context"].add(v); seen[text]["freq"] += n
            else:
                seen[text] = {"key": f"{s}:{int(code)}", "context": {v}, "freq": n}
    for text, d in seen.items():
        add("value_label", d["key"], text, "used in: " + ", ".join(sorted(d["context"]))[:200], d["freq"], False)

    # 3. Status values created in cleaning
    for k, e in STATUS_VALUES.items():
        add("status_value", k, e, "cleaning status", 0, False)

    # 4. Reasons for visit
    rfv = core[[f"rfv{i}" for i in range(1, 6)]]
    rfv_labels = value_labels["RFVF"]
    used = pd.unique(rfv.values.ravel())
    full = rfv_full_labels() or {}
    for code in sorted(int(c) for c in used if pd.notna(c)):
        freq = int((rfv == code).any(axis=1).sum())
        label = rfv_labels[code]
        text = label
        if label.endswith("..."):
            text = musculoskeletal(code, label, rfv_labels) or complete(code, label, full.get(code), rfv_labels, full)
        for bad, good in SOURCE_TYPOS.items():
            if bad in text:
                text = text.replace(bad, good)
                label = label + " [typo corrected]"
        ctx = f"RFV module: {RFV_MODULES.get(code // 10000, '?')}"
        if text != label and "[typo corrected]" in label:
            ctx += f"; NHAMCS label had a typo: '{label.replace(' [typo corrected]', '')}'"
        elif text != label:
            ctx += f"; NHAMCS label truncated in data file: '{label}'"
        add("reason_for_visit", code, text, ctx, freq, True)

    # 5. ICD-10-CM: diagnoses and injury causes
    dcols = [f"diag{i}_icd" for i in range(1, 6)]
    ccols = [f"cause{i}_icd" for i in range(1, 4)]
    for _, r in icd.iterrows():
        in_d = core[dcols].eq(r.code).any(axis=1).sum()
        in_c = core[ccols].eq(r.code).any(axis=1).sum()
        cat = "diagnosis_icd" if in_d >= in_c else "injury_cause_icd"
        ctx = f"ICD-10-CM {r.code_dotted}; match: {r.method}"
        add(cat, r.code, r.description_en, ctx, in_d + in_c, True)  # patients describe diagnoses and injuries too

    d = pd.DataFrame(rows)
    d.insert(0, "term_id", [f"T{i + 1:05d}" for i in range(len(d))])
    for c in ["ar_msa", "ar_eg", "translated_by", "model", "prompt_version",
              "review_status", "ar_msa_reviewed", "ar_eg_reviewed", "reviewer", "review_notes", "error_type"]:
        d[c] = ""
    d["review_status"] = "pending"
    d.to_csv(TRANS / "dictionary_v1.csv", index=False, encoding="utf-8-sig")
    with pd.ExcelWriter(TRANS / "dictionary_v1.xlsx", engine="openpyxl") as xw:
        d.to_excel(xw, index=False, sheet_name="dictionary")
        ws = xw.sheets["dictionary"]; ws.freeze_panes = "C2"; ws.auto_filter.ref = ws.dimensions

    summ = d.groupby("category").agg(terms=("term_id", "count"), records_covered=("frequency_records", "sum"))
    rep = ["# Step 3 - Translation dictionary", "", f"Total unique terms to translate: **{len(d):,}**", "",
           "| Category | Terms | Egyptian colloquial version expected |", "| --- | --- | --- |"]
    for cat, r in summ.iterrows():
        rep.append(f"| {cat} | {r.terms:,} | {'yes' if d[d.category == cat].eg_applicable.any() else 'no'} |")
    n_trunc = d.context.str.contains("truncated").sum()
    rep += ["", f"Reason-for-visit labels truncated in the Stata file and completed from Appendix II of doc22-ed-508.pdf: {n_trunc}",
            f"Still truncated (no match found): {d.english.str.endswith('...').sum()}"]
    words = d.english.str.split().str.len().sum()
    rep += ["", f"English words in all terms: {words:,} (average {words / len(d):.1f} per term).",
            "", "Top 10 reasons for visit by records:", ""]
    top = d[d.category == "reason_for_visit"].nlargest(10, "frequency_records")
    rep += [f"- {r.english} ({r.key}): {r.frequency_records:,}" for r in top.itertuples()]
    (REPORTS / "03_dictionary_report.md").write_text("\n".join(rep), encoding="utf-8")
    print("\n".join(rep))


if __name__ == "__main__":
    main()
