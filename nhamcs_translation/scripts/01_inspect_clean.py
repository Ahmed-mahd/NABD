"""Step 1 - Inspect and clean NHAMCS 2022 ED public-use data.

Valid record = nurse triage level recorded (IMMEDR 1-5).
Raw codes are never overwritten; cleaned values go in new columns.
Outputs:
  data/processed/nhamcs2022_valid_core_clean.csv
  data/processed/nhamcs2022_valid_all_raw.csv   (all 913 variables, raw codes)
  reports/01_inspection_report.md
"""
import numpy as np
import pandas as pd
from common import (PROC, REPORTS, CORE_VARS, CORE, RFV_COLS, DIAG_COLS, CAUSE_COLS,
                    MISSING_CODES, load_raw, normalize_icd)

# Data-quality plausibility bounds (flag only, never used clinically, never used to drop rows)
PLAUSIBLE = {"temp_c": (30, 44), "heart_rate": (20, 250), "resp_rate": (4, 70),
             "sbp": (50, 280), "dbp": (20, 180), "spo2": (50, 100), "pain_0_10": (0, 10)}


def vital(raw, special=None):
    """Return (value, status) series for a vital-sign column with NHAMCS missing codes."""
    special = special or {}
    status = pd.Series("measured", index=raw.index, dtype="object")
    value = raw.astype("float")
    for code, name in {**MISSING_CODES, **special}.items():
        mask = raw == code
        status[mask] = name
        value[mask] = np.nan
    return value, status


def main():
    df, var_labels, value_labels, var_to_set = load_raw()
    n_all = len(df)
    df.insert(0, "record_id", [f"NH22-{i + 1:05d}" for i in range(n_all)])

    funnel = [("All ED visits in public-use file", n_all)]
    valid = df[df["IMMEDR"].between(1, 5)].copy()
    funnel.append(("Valid: triage level recorded (IMMEDR 1-5)", len(valid)))

    # ---- all variables, raw codes (for completeness / later work) ----
    valid.to_csv(PROC / "nhamcs2022_valid_all_raw.csv", index=False)

    # ---- core cleaned frame ----
    core = valid[["record_id"] + CORE_VARS].copy()

    # Vitals: units converted, missing made explicit
    t, core["temp_c_status"] = vital(valid["TEMPF"])
    core["temp_c"] = ((t / 10 - 32) * 5 / 9).round(1)          # stored as tenths of deg F
    core["heart_rate"], core["heart_rate_status"] = vital(valid["PULSE"], {998: "doppler_only"})
    core["resp_rate"], core["resp_rate_status"] = vital(valid["RESPR"])
    core["sbp"], core["sbp_status"] = vital(valid["BPSYS"])
    core["dbp"], core["dbp_status"] = vital(valid["BPDIAS"], {998: "palpated_or_doppler"})
    core["spo2"], core["spo2_status"] = vital(valid["POPCT"])
    core["pain_0_10"], core["pain_0_10_status"] = vital(valid["PAINSCALE"])

    flags = []
    for col, (lo, hi) in PLAUSIBLE.items():
        f = core[col].notna() & ((core[col] < lo) | (core[col] > hi))
        core[f"{col}_implausible"] = f
        flags.append((col, int(f.sum())))
    bp_inv = core["sbp"].notna() & core["dbp"].notna() & (core["dbp"] >= core["sbp"])
    core["bp_dbp_ge_sbp"] = bp_inv

    # Reasons for visit and ICD codes
    for i, c in enumerate(RFV_COLS, 1):
        core[f"rfv{i}"] = valid[c].where(valid[c] > 0).astype("Int64")
    for i, c in enumerate(DIAG_COLS, 1):
        core[f"diag{i}_icd"] = valid[c].map(normalize_icd)
    for i, c in enumerate(CAUSE_COLS, 1):
        core[f"cause{i}_icd"] = valid[c].map(normalize_icd)

    # Unknown is never negative: blank checkbox items become NA, not "No"
    chronic_flags = [v for v in CORE["chronic"] if v not in ("NOCHRON", "TOTCHRON")]
    chronic_blank = valid["NOCHRON"] == 2
    core["chronic_status"] = np.where(chronic_blank, "item_blank", "recorded")
    for v in chronic_flags:
        core[f"has_{v.lower()}"] = valid[v].astype("Int64").mask(chronic_blank)
    disp_flags = [v for v in CORE["disposition"] if v not in ("NODISP", "ADMIT")]
    disp_blank = valid["NODISP"] == 1
    core["disposition_status"] = np.where(disp_blank, "item_blank", "recorded")
    for v in disp_flags:
        core[f"disp_{v.lower()}"] = valid[v].astype("Int64").mask(disp_blank)

    core.to_csv(PROC / "nhamcs2022_valid_core_clean.csv", index=False)

    # ---------------- report ----------------
    L = ["# Step 1 - Inspection and cleaning report", "",
         f"Source: `ed2022-stata.dta` ({n_all:,} rows x {df.shape[1] - 1} variables).", "",
         "## Selection", "", "| Step | Records |", "| --- | --- |"]
    L += [f"| {a} | {b:,} |" for a, b in funnel]
    L += ["", "## Triage level (valid records)", "", "| IMMEDR | Label | Records | % |", "| --- | --- | --- | --- |"]
    lab = value_labels[var_to_set["IMMEDR"]]
    vc = valid["IMMEDR"].value_counts().sort_index()
    L += [f"| {k} | {lab.get(k, '')} | {v:,} | {v / len(valid):.1%} |" for k, v in vc.items()]

    L += ["", "## Missing-value codes in core variables", "",
          "Counts of NHAMCS special codes. These are kept as codes and become explicit labels "
          "(blank / unknown / not applicable), never zero or normal.", "",
          "| Variable | Label | -9 blank | -8 unknown | -7 not applicable |", "| --- | --- | --- | --- | --- |"]
    for v in CORE_VARS:
        s = valid[v]
        if s.dtype == object:
            b = int((s.str.strip() == "-9").sum()); u = na = 0
        else:
            b, u, na = (int((s == c).sum()) for c in (-9, -8, -7))
        if b or u or na:
            L.append(f"| {v} | {var_labels.get(v, '')[:60]} | {b:,} | {u:,} | {na:,} |")

    L += ["", "## Vital signs after cleaning", "",
          "| Measure | Measured | Missing | Median | IQR | Implausible (flagged) |", "| --- | --- | --- | --- | --- | --- |"]
    fl = dict(flags)
    for col in PLAUSIBLE:
        s = core[col]
        q = s.quantile([.25, .5, .75])
        L.append(f"| {col} | {s.notna().sum():,} | {s.isna().sum():,} | {q[.5]:.1f} | {q[.25]:.1f}-{q[.75]:.1f} | {fl[col]} |")
    L.append(f"\nDiastolic >= systolic (flagged): {int(bp_inv.sum())}")

    L += ["", "## Checkbox items recorded as entirely blank", "",
          f"- Chronic conditions item blank (NOCHRON = 2): {int(chronic_blank.sum()):,} records. "
          "Their condition flags are set to unknown (NA) in `has_*` columns, not 'No'.",
          f"- Disposition item blank (NODISP = 1): {int(disp_blank.sum()):,} records. "
          "Their disposition flags are set to unknown (NA) in `disp_*` columns."]

    rfv_codes = pd.unique(core[[f"rfv{i}" for i in range(1, 6)]].values.ravel())
    rfv_codes = [c for c in rfv_codes if pd.notna(c)]
    dcodes = pd.unique(core[[f"diag{i}_icd" for i in range(1, 6)]].values.ravel())
    ccodes = pd.unique(core[[f"cause{i}_icd" for i in range(1, 4)]].values.ravel())
    L += ["", "## Coded text fields (what needs translation)", "",
          f"- Unique reason-for-visit codes used: {len(rfv_codes):,}",
          f"- Unique diagnosis codes used: {sum(pd.notna(dcodes)):,}",
          f"- Unique injury-cause codes used: {sum(pd.notna(ccodes)):,}",
          f"- Records with no reason for visit: {int(core['rfv1'].isna().sum()):,}",
          f"- Records with no diagnosis: {int(core['diag1_icd'].isna().sum()):,}",
          "", "## Duplicates", "",
          f"- Fully duplicated rows among valid records: {int(valid.drop(columns='record_id').duplicated().sum())}",
          "", "## Cleaning decisions", "",
          "1. Valid = IMMEDR 1-5. Blank/unknown triage and EDs without nursing triage are excluded.",
          "2. Raw code columns are kept unchanged; cleaned values live in new columns.",
          "3. Temperature converted from tenths of deg F to deg C (1 decimal).",
          "4. Vital-sign codes -9/-8 -> NaN with an explicit `*_status`; 998 (Doppler/palpated) -> NaN with its own status.",
          "5. Implausible vitals are flagged, not changed or dropped. Bounds are data-quality bounds, not clinical thresholds.",
          "6. Blank checkbox items (chronic conditions, disposition) -> NA, never 'No'.",
          "7. ICD-10-CM codes normalised: NHAMCS '-' padding removed; no dot (R079 = R07.9).",
          "8. AGE is top-coded at 94 by NCHS; kept as is.", ""]
    (REPORTS / "01_inspection_report.md").write_text("\n".join(L), encoding="utf-8")
    print("\n".join(L))


if __name__ == "__main__":
    main()
