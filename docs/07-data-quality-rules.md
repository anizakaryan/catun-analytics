
# Data Quality Rules

| Rule ID | Validation rule | Expected violations |
|---|---|---:|
| DQ01 | Birth date must not exceed registration date | 0 |
| DQ02 | Adoption must not precede registration | 0 |
| DQ03 | Adoption records must match recorded cat status | 0 |
| DQ04 | Medical procedures must not precede registration | 0 |
| DQ05 | Feeding events must occur within facility operating dates | 0 |
| DQ06 | Feeding events must occur within staff working periods | 0 |
| DQ07 | Salary records must match staff classification | 0 |
| DQ08 | Expenses must have corresponding budget records | 0 |
| DQ09 | Donor classification must remain consistent | 0 |
| DQ10 | Known sterilization dates must match medical records | 0 |

## Validation Policy
- Zero violations mean the check passed.
- Any violations should be investigated.
- Keep NULL values when they have meaning.
- Do not change original data without a valid reason.