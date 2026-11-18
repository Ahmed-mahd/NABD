"""Step 2 - Export CSVs: codes side by side with English labels.

Outputs (data/processed/):
  nhamcs2022_valid_core_en.csv  core variables: code column + `_en` label column
  variables_core.csv            variable dictionary (English labels, label set, translate?)
  value_labels_all.csv          every NHAMCS value-label set
  icd10cm_lookup.csv            ICD-10-CM code -> English description, with match method
"""
import pandas as pd
import simple_icd_10_cm as cm
from common import (PROC, REPORTS, CORE_VARS, VAR_GROUP, NUMERIC_LABEL_VARS, SPECIAL_ICD, load_raw)

ICD_SOURCE = "ICD-10-CM via simple_icd_10_cm 1.5.0 (April 2026 release)"


def icd_lookup(code):
    """Return (description, matched_code, method). Exact match first, then documented fallbacks."""
    if code in SPECIAL_ICD:
        return SPECIAL_ICD[code], code, "nhamcs_special_code"
    if cm.is_valid_item(code):
        return cm.get_description(code), code, "exact"
    stripped = code.rstrip("X")                # X = ICD placeholder character (e.g. W19X -> W19)
    if stripped != code and cm.is_valid_item(stripped):
        return cm.get_description(stripped), stripped, "placeholder_X_removed"
    if cm.is_valid_item(code[:3]):
        return cm.get_description(code[:3]), code[:3], "fallback_3char_category"
    return None, None, "not_found"


def main():
    df, var_labels, value_labels, var_to_set = load_raw()
    core = pd.read_csv(PROC / "nhamcs2022_valid_core_clean.csv", dtype=str, keep_default_na=False)  # keep codes exactly as written

    # ---- value labels, all sets ----
    rows = [{"label_set": s, "code": c, "label_en": t} for s, d in value_labels.items() for c, t in d.items()]
    pd.DataFrame(rows).to_csv(PROC / "value_labels_all.csv", index=False, encoding="utf-8-sig")

    # ---- variable dictionary (core) ----
    vrows = []
    for v in CORE_VARS:
        s = var_to_set.get(v)
        is_icd = v.startswith(("DIAG", "CAUSE"))
        vrows.append({"variable": v, "group": VAR_GROUP[v], "label_en": var_labels.get(v, ""),
                      "value_label_set": s or ("ICD-10-CM" if is_icd else ""),
                      "n_value_labels": len(value_labels.get(s, {})) if s else 0,
                      "translate_values": bool(s) and v not in NUMERIC_LABEL_VARS or is_icd})
    vdf = pd.DataFrame(vrows)
    vdf.to_csv(PROC / "variables_core.csv", index=False, encoding="utf-8-sig")

    # ---- ICD-10-CM lookup ----
    icd_cols = [c for c in core.columns if c.endswith("_icd")]
    codes = sorted({c for c in core[icd_cols].values.ravel() if c})
    lk = []
    for c in codes:
        desc, matched, method = icd_lookup(c)
        lk.append({"code": c, "code_dotted": c if len(c) <= 3 or c.startswith("ZZZ") else f"{c[:3]}.{c[3:]}",
                   "description_en": desc, "matched_code": matched, "method": method,
                   "source": "NHAMCS documentation" if method == "nhamcs_special_code" else ICD_SOURCE})
    icd = pd.DataFrame(lk)
    icd.to_csv(PROC / "icd10cm_lookup.csv", index=False, encoding="utf-8-sig")
    icd_map = dict(zip(icd.code, icd.description_en))

    # ---- English-labelled core file: every code column followed by its label ----
    out = core.copy()
    for v in CORE_VARS:
        s = var_to_set.get(v)
        if s and v not in NUMERIC_LABEL_VARS:
            labels = value_labels[s]
            pos = out.columns.get_loc(v) + 1
            out.insert(pos, f"{v}_en", out[v].map(lambda x: labels.get(int(float(x))) if x != "" else ""))
    for c in icd_cols:
        out.insert(out.columns.get_loc(c) + 1, f"{c}_en", out[c].map(icd_map).fillna(""))
    out.to_csv(PROC / "nhamcs2022_valid_core_en.csv", index=False, encoding="utf-8-sig")

    # unlabelled codes check
    missing_lab = {}
    for v in CORE_VARS:
        if f"{v}_en" in out:
            m = (out[v] != "") & (out[f"{v}_en"].fillna("") == "")
            if m.any():
                missing_lab[v] = sorted(out.loc[m, v].unique().tolist())[:10]

    rep = ["# Step 2 - Export report", "",
           f"- Core English file: {out.shape[0]:,} records x {out.shape[1]} columns",
           f"- Core variables: {len(vdf)}; with translatable value labels: {int(vdf.translate_values.sum())}",
           f"- Value-label sets exported: {len(value_labels)} ({len(rows):,} labels)",
           f"- ICD-10-CM codes looked up: {len(icd):,}", "", "| Match method | Codes |", "| --- | --- |"]
    rep += [f"| {k} | {v} |" for k, v in icd.method.value_counts().items()]
    rep += ["", f"Codes used in the data but missing a value label: {missing_lab or 'none'}", "",
            f"Note: descriptions come from the {ICD_SOURCE}; NHAMCS 2022 was coded with the FY2022 edition. "
            "Codes matched only at 3-character category level are less specific than the original."]
    (REPORTS / "02_export_report.md").write_text("\n".join(rep), encoding="utf-8")
    print("\n".join(rep))


if __name__ == "__main__":
    main()
