
# Data Profiling Report

## Dataset Overview

- 11 relational tables
- 66 columns
- 87,337 records
- 3,000 registered cats
- 60,000 feeding events
- 12 administrative districts

## Missing Values

| Table.Column | Null count | Null % | Interpretation |
|---|---:|---:|---|
| Cats.cat_name | 726 | 24.20 | Unknown or unassigned names |
| Cats.estimated_birth_date | 119 | 3.97 | Unknown birth dates |
| Cats.sterilization_date | 1529 | 50.97 | Missing or non-applicable dates |
| Staff.monthly_salary | 74 | 49.33 | Consistent with volunteer count |
| Staff.end_date | 131 | 87.33 | No recorded end date |
| Facilities.deactivation_date | 170 | 94.44 | No recorded deactivation |
| Donations.district_id | 4463 | 63.76 | Organization-wide donations |
| Expenses.district_id | 206 | 2.58 | Organization-wide expenses |
| Budgets.district_id | 35 | 1.18 | Organization-wide allocations |

Missing values should not be removed or replaced automatically.
Their interpretation depends on the business meaning of each column.

## Duplicate Checks

| Table | Duplicate business-key groups |
|---|---:|
| DistrictSurveys | 0 |
| FeedingLogs | 0 |
| Adoptions | 0 |
| Budgets | 0 |

No duplicate groups were detected.

## Descriptive Statistics

| Metric | Mean | Median | Standard deviation | CV % |
|---|---:|---:|---:|---:|
| Donation amount | 93620.54 | 40200 | 343854.27 | 367.29 |
| Allocated budget | 214815.39 | 91000 | 374178.18 | 174.19 |
| Expense amount | 80861.44 | 32000 | 94115.44 | 116.39 |
| Distributed food (kg) | 1.49 | 1.39 | 0.64 | 43.02 |
| Estimated cat population | 413.53 | 450 | 107.01 | 25.88 |
| Facility capacity | 11.69 | 10 | 8.29 | 70.86 |
| Monthly salary | 226160.53 | 217200 | 52238.53 | 23.10 |

Financial amounts are expressed in AMD.

## First Findings

### Financial Changes

Donation amounts vary significantly.The mean is considerably higher than the median, suggesting
a right-skewed distribution. Median and IQR should complement mean and standard deviation
when identifying unusual financial observations.

Financial data includes different types of expenses and donors. These groups should be analyzed separately.

### Sterilization Rate 

- Sterilized: 55.8%
- Not sterilized: 37.2%
- Unknown: 7.0%

These percentages describe registered cats rather than
the entire estimated stray cat population.

### Medical Coverage

Medical records cover 2,521 distinct registered cats. The remaining 479 cats have no recorded medical procedures
in this dataset.

### Donation Structure

Individual donors make 95.03% of all donations, but this does not mean they contribute 95.03% of the total donation amount.

### Human Resources

The organization has 76 employees and 74 volunteers.
