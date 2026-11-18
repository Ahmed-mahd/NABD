"""Shared paths and helpers for the NHAMCS 2022 -> Egyptian Arabic pipeline."""
from pathlib import Path
import re
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"
PROC = ROOT / "data" / "processed"
TRANS = ROOT / "translation"
REPORTS = ROOT / "reports"
DTA = RAW / "ed2022-stata.dta"
DOFILE = RAW / "ed2022.do"

# NHAMCS special missing codes (see doc22-ed-508.pdf)
MISSING_CODES = {-9: "blank", -8: "unknown", -7: "not_applicable"}

# Core variables carried into the bilingual dataset (v1).
CORE = {
    "survey": ["VMONTH", "VDAYR", "ARRTIME", "WAITTIME", "LOS", "PATWT", "CSTRATM", "CPSUM", "REGION", "MSA"],
    "demographics": ["AGE", "AGER", "SEX", "RACERETH", "RESIDNCE", "PAYTYPER"],
    "arrival": ["ARREMS", "AMBTRANSFER", "SEEN72", "EPISODE"],
    "triage": ["IMMEDR", "TEMPF", "PULSE", "RESPR", "BPSYS", "BPDIAS", "POPCT", "PAINSCALE"],
    "reasons": ["RFV1", "RFV2", "RFV3", "RFV4", "RFV5"],
    "injury": ["INJURY", "INJPOISAD", "INJURY72", "INTENT15", "INJURY_ENC", "CAUSE1", "CAUSE2", "CAUSE3"],
    "diagnoses": ["DIAG1", "DIAG2", "DIAG3", "DIAG4", "DIAG5"],
    "chronic": ["ETOHAB", "ALZHD", "ASTHMA", "CANCER", "CEBVD", "CKD", "COPD", "CHF", "CAD", "DEPRN",
                "DIABTYP1", "DIABTYP2", "DIABTYP0", "ESRD", "HPE", "EDHIV", "HYPLIPID", "HTN", "OBESITY",
                "OSA", "OSTPRSIS", "SUBSTAB", "NOCHRON", "TOTCHRON"],
    "disposition": ["NODISP", "NOFU", "RETRNED", "RETREFFU", "LWBS", "LBTC", "LEFTAMA", "DOA", "DIEDED",
                    "TRANNH", "TRANPSYC", "TRANOTH", "ADMITHOS", "OBSHOS", "OBSDIS", "OTHDISP", "ADMIT"],
}
CORE_VARS = [v for group in CORE.values() for v in group]
VAR_GROUP = {v: g for g, vs in CORE.items() for v in vs}

RFV_COLS = CORE["reasons"]
DIAG_COLS = CORE["diagnoses"]
CAUSE_COLS = ["CAUSE1", "CAUSE2", "CAUSE3"]
ICD_COLS = DIAG_COLS + CAUSE_COLS
# Value labels of these are numbers/measurements, not words: never translated.
NUMERIC_LABEL_VARS = {"AGE", "TEMPF", "PULSE", "RESPR", "BPSYS", "BPDIAS", "POPCT", "PAINSCALE",
                      "WAITTIME", "LOS", "TOTCHRON", "ARRTIME", "PATWT", "CSTRATM", "CPSUM"}

# NHAMCS-only diagnosis codes (doc22-ed-508.pdf, DIAG1 item)
SPECIAL_ICD = {
    "ZZZ0": "Noncodable diagnosis, insufficient information for coding, illegible diagnosis",
    "ZZZ1": "Left before being seen, walked out, eloped, left against medical advice",
    "ZZZ2": "Discharge disposition entered as diagnosis (e.g., return to nursing home, transfer)",
    "ZZZ3": "Insurance/HMO will not authorize treatment",
    "ZZZ4": "Entry of none, no diagnosis, no disease or healthy as the only entry",
    "ZZZ5": "Entry of NA, not available, not applicable or blank",
}


def load_raw():
    """Return (dataframe with raw codes, variable labels, value-label sets, var->label-set map)."""
    reader = pd.io.stata.StataReader(DTA)
    value_labels = {k: {int(c): str(t) for c, t in v.items()} for k, v in reader.value_labels().items()}
    var_labels = reader.variable_labels()
    df = pd.read_stata(DTA, convert_categoricals=False)
    dotext = DOFILE.read_text(encoding="latin-1")
    var_to_set = dict(re.findall(r"label values\s+(\w+)\s+(\w+)", dotext))
    return df, var_labels, value_labels, var_to_set


def normalize_icd(code):
    """NHAMCS writes ICD-10-CM without the dot and pads masked digits with '-'."""
    if not isinstance(code, str):
        return None
    code = code.strip()
    if not code or code.startswith("-"):
        return None
    return code.rstrip("-")
