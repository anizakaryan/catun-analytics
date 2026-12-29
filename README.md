
#  Catun
### Resource Allocation & Early Warning System

## Overview

Catun is a SQL Server analytics project designed to support
the management of stray cat welfare programs in Yerevan, Armenia.

The project explores how a fictional animal welfare organization
can identify operational problems and allocate limited resources
more effectively through data-driven decision-making.

## Project Objectives

- Analyze stray cat population dynamics.
- Evaluate the distribution of financial and human resources.
- Identify gaps in feeding and medical services.
- Develop resource allocation recommendations.
- Build an early warning system for operational risks.

## Dataset

- 12 administrative districts of Yerevan
- 11 relational tables
- 87,337 records
- Period: January 2024 - November 2026

All operational data is synthetic and does not represent
actual conditions in Yerevan.

## Technologies

- Microsoft SQL Server
- T-SQL
- SQL Server Management Studio (SSMS)
- Python (synthetic data generation)
- Git & GitHub

## Repository Structure

| Directory | Description |
|-----------|-------------|
| setup/ | Database creation and data insertion |
| docs/ | Project documentation |
| profiling/ | Data profiling scripts and results |
| src/ | Analytical SQL objects |
| analysis/ | Business queries and results |
| tests/ | Data quality and unit tests |

## Setup

1. Run `setup/01_create_database.sql`.
2. Run `setup/02_insert_data.sql`.
3. Follow the analytical workflow in the documentation.

## Author

Ani Zakaryan


## Key Results

- 8 analytical business questions answered
- 10 data quality checks passed
- 6 analytical tests passed
- 83 operational alerts identified in November 2026
- 100 additional feeding visits allocated across 12 districts
- 11.44% modeled reduction in the recorded feeding service gap

## Decision Support System

Catun provides two parameterized stored procedures:

- `mart.usp_GetEarlyWarnings`
- `mart.usp_AllocateResources`

The system combines statistical anomaly detection,
operational thresholds and proportional resource allocation
using the Largest Remainder Method.

## Documentation

- [Project Charter](docs/01-project-charter.md)
- [Business Questions](docs/02-business-questions.md)
- [Data Model](docs/03-data-model.md)
- [Data Dictionary](docs/04-data-dictionary.md)
- [Profiling Report](docs/05-data-profiling-report.md)
- [Metric Definitions](docs/06-metric-definitions.md)
- [Data Quality](docs/07-data-quality-rules.md)
- [Analysis Catalog](docs/08-analysis-catalog.md)
- [Test Plan](docs/10-test-plan.md)
- [Findings and Insights](docs/11-findings-and-insights.md)

## SQL Project Build

```bash
dotnet build src/database/Catun.sqlproj
```

The repository includes a GitHub Actions workflow
for automated SQL project builds.

