
# Data Model

## Database Overview

The Catun database consists of 11 relational tables
covering animal population, welfare operations,
human resources and financial activities.

## Entity Relationship Diagram

```mermaid
erDiagram
    Districts ||--o{ Cats : contains
    Districts ||--o{ DistrictSurveys : surveyed
    Districts ||--o{ Facilities : contains
    Districts ||--o{ Staff : assigns
    Districts o|--o{ Donations : receives
    Districts o|--o{ Expenses : incurs
    Districts o|--o{ Budgets : allocated
    Facilities ||--o{ FeedingLogs : records
    Staff ||--o{ FeedingLogs : performs
    Staff ||--o{ Adoptions : manages
    Cats ||--o{ MedicalRecords : receives
    Cats ||--o| Adoptions : adopted
```

## Table Grain

| Table | Grain |
|-------|-------|
| Districts | One administrative district |
| Cats | One registered cat |
| DistrictSurveys | One population estimate per district and survey date |
| Facilities | One feeding station or shelter |
| Staff | One employee or volunteer |
| FeedingLogs | One feeding event |
| MedicalRecords | One medical procedure record |
| Adoptions | One adoption event |
| Donations | One donation transaction |
| Expenses | One expense transaction |
| Budgets | One monthly budget allocation per district and expense category, or organization-wide category allocation |

## Analytical Considerations

- Registered cats and estimated stray cat populations
  represent different populations and must not be confused.
- Repeated medical procedures must not inflate cat counts.
- Feeding records represent food distributed rather than
  measured food consumption.
- Expenses and budgets must be aggregated to a compatible
  grain before comparison.
- Donations, expenses, and budgets may have no assigned
  district, representing organization-wide records.
- Current cat statuses must not be treated as historical
  monthly statuses.
- All operational records are synthetic.

## Analytical Architecture

- dbo: Original relational data
- dw: Clean and standardized analytical views
- mart: Business metrics, analytical views and reports
- dq: Data quality checks
