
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
