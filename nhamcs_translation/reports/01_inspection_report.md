# Step 1 - Inspection and cleaning report

Source: `ed2022-stata.dta` (16,025 rows x 913 variables).

## Selection

| Step | Records |
| --- | --- |
| All ED visits in public-use file | 16,025 |
| Valid: triage level recorded (IMMEDR 1-5) | 10,207 |

## Triage level (valid records)

| IMMEDR | Label | Records | % |
| --- | --- | --- | --- |
| 1 | Immediate | 139 | 1.4% |
| 2 | Emergent | 1,595 | 15.6% |
| 3 | Urgent | 5,340 | 52.3% |
| 4 | Semi-urgent | 2,826 | 27.7% |
| 5 | Nonurgent | 307 | 3.0% |

## Missing-value codes in core variables

Counts of NHAMCS special codes. These are kept as codes and become explicit labels (blank / unknown / not applicable), never zero or normal.

| Variable | Label | -9 blank | -8 unknown | -7 not applicable |
| --- | --- | --- | --- | --- |
| ARRTIME | Arrival time (military time) | 82 | 0 | 0 |
| WAITTIME | Wait time to first provider (Physician/APRN/PA) contact, in  | 1,232 | 0 | 337 |
| LOS | If admitted, length of stay in hospital in days | 55 | 0 | 8,815 |
| RESIDNCE | Patient residence | 45 | 71 | 0 |
| PAYTYPER | Recoded primary expected source of payment for this visit (b | 56 | 707 | 0 |
| ARREMS | Arrival by ambulance | 67 | 98 | 0 |
| AMBTRANSFER | Was the patient transferred from another hospital or urgent  | 243 | 128 | 8,226 |
| SEEN72 | Was patient seen in this ED within the last 72 hours? | 90 | 547 | 0 |
| EPISODE | Episode of care | 110 | 669 | 0 |
| TEMPF | Initial vital signs: Temperature (Fahrenheit) | 299 | 0 | 0 |
| PULSE | Initial vital signs: Heart rate per minute | 168 | 0 | 0 |
| RESPR | Initial vital signs: Respiratory rate per minute | 239 | 0 | 0 |
| BPSYS | Initial vital signs: Blood pressure - Systolic | 828 | 0 | 0 |
| BPDIAS | Initial vital signs: Blood pressure - Diastolic | 843 | 0 | 0 |
| POPCT | Initial vital signs: Pulse oximetry (percent) | 219 | 0 | 0 |
| PAINSCALE | Pain scale (0-10) | 353 | 2,631 | 0 |
| RFV1 | Patient's complaint, symptom, or other reason for visit #1 - | 6 | 0 | 0 |
| RFV2 | Patient's complaint, symptom, or other reason for visit #2 - | 3,144 | 0 | 0 |
| RFV3 | Patient's complaint, symptom, or other reason for visit #3 - | 5,557 | 0 | 0 |
| RFV4 | Patient's complaint, symptom, or other reason for visit #4 - | 7,351 | 0 | 0 |
| RFV5 | Patient's complaint, symptom, or other reason for visit #5 - | 8,561 | 0 | 0 |
| INJURY | Is visit related to an injury/trauma, overdose/poisoning, or | 67 | 329 | 0 |
| INJPOISAD | Is visit related to an injury/trauma, overdose/poisoning or  | 67 | 329 | 0 |
| INJURY72 | Did the injury/trauma, overdose/poisoning, or adverse effect | 7,736 | 59 | 0 |
| INTENT15 | Is this injury/trauma or overdose/poisoning intentional or u | 6,885 | 339 | 0 |
| INJURY_ENC | Type of encounter for injury visits | 7,584 | 0 | 0 |
| CAUSE1 | Cause #1 of injury/trauma, overdose/poisoning, or adverse ef | 8,048 | 0 | 0 |
| CAUSE2 | Cause #2 of injury/trauma, overdose/poisoning, or adverse ef | 9,314 | 0 | 0 |
| CAUSE3 | Cause #3 of injury/trauma, overdose/poisoning, or adverse ef | 10,086 | 0 | 0 |
| DIAG1 | Diagnosis #1 | 144 | 0 | 0 |
| DIAG2 | Diagnosis #2 | 4,649 | 0 | 0 |
| DIAG3 | Diagnosis #3 | 7,273 | 0 | 0 |
| DIAG4 | Diagnosis #4 | 8,580 | 0 | 0 |
| DIAG5 | Diagnosis #5 | 9,295 | 0 | 0 |
| TOTCHRON | Total number of chronic conditions | 115 | 0 | 0 |
| ADMIT | Admitted to: | 17 | 127 | 8,815 |

## Vital signs after cleaning

| Measure | Measured | Missing | Median | IQR | Implausible (flagged) |
| --- | --- | --- | --- | --- | --- |
| temp_c | 9,908 | 299 | 36.7 | 36.5-37.0 | 0 |
| heart_rate | 10,001 | 206 | 89.0 | 77.0-103.0 | 9 |
| resp_rate | 9,968 | 239 | 18.0 | 17.0-20.0 | 21 |
| sbp | 9,379 | 828 | 133.0 | 118.0-149.0 | 3 |
| dbp | 9,363 | 844 | 79.0 | 70.0-88.0 | 1 |
| spo2 | 9,988 | 219 | 98.0 | 97.0-99.0 | 32 |
| pain_0_10 | 7,223 | 2,984 | 5.0 | 0.0-8.0 | 0 |

Diastolic >= systolic (flagged): 1

## Checkbox items recorded as entirely blank

- Chronic conditions item blank (NOCHRON = 2): 115 records. Their condition flags are set to unknown (NA) in `has_*` columns, not 'No'.
- Disposition item blank (NODISP = 1): 42 records. Their disposition flags are set to unknown (NA) in `disp_*` columns.

## Coded text fields (what needs translation)

- Unique reason-for-visit codes used: 628
- Unique diagnosis codes used: 1,828
- Unique injury-cause codes used: 248
- Records with no reason for visit: 6
- Records with no diagnosis: 144

## Duplicates

- Fully duplicated rows among valid records: 0

## Cleaning decisions

1. Valid = IMMEDR 1-5. Blank/unknown triage and EDs without nursing triage are excluded.
2. Raw code columns are kept unchanged; cleaned values live in new columns.
3. Temperature converted from tenths of deg F to deg C (1 decimal).
4. Vital-sign codes -9/-8 -> NaN with an explicit `*_status`; 998 (Doppler/palpated) -> NaN with its own status.
5. Implausible vitals are flagged, not changed or dropped. Bounds are data-quality bounds, not clinical thresholds.
6. Blank checkbox items (chronic conditions, disposition) -> NA, never 'No'.
7. ICD-10-CM codes normalised: NHAMCS '-' padding removed; no dot (R079 = R07.9).
8. AGE is top-coded at 94 by NCHS; kept as is.
