
# Metric Definitions

## Operational and Financial KPIs

| ID | Metric | Formula | Grain |
|---|---|---|---|
| KPI01 | Population growth rate (%) | 100 * (Current population - Previous population) / Previous population | District, month |
| KPI02 | Sterilization coverage (%) | 100 * Sterilized cats / Registered cats | District, snapshot |
| KPI03 | Medical coverage (%) | 100 * Distinct cats receiving medical care / Registered cats | District, snapshot |
| KPI04 | Feeding regularity (%) | 100 * Days with feeding events / Eligible operating days | Feeding station, month |
| KPI05 | Staff coverage | 100 * Active staff / Estimated cat population | District, snapshot |
| KPI06 | Budget utilization (%) | 100 * Actual expenses / Allocated budget | District, month, category |
| KPI07 | Budget variance (AMD) | Allocated budget - Actual expenses | District, month, category |
| KPI08 | Funding coverage (%) | 100 * Total donations / Total expenses | Organization, month |

## Statistical Metrics

| ID | Metric | Formula | Purpose |
|---|---|---|---|
| STAT01 | Coefficient of variation (%) | 100 * Standard deviation / Mean | Relative variability |
| STAT02 | Interquartile range | Q3 - Q1 | Robust measure of dispersion |
| STAT03 | Z-score | (Observation - Historical mean) / Historical standard deviation | Anomaly detection |
| STAT04 | Moving average | Average of observations within a rolling time window | Trend identification |

## Early Warning Rules


The system will identify potential problems, including:

- Unusual growth in the cat population.

- Unusual changes in monthly donations.

- Spending above the planned budget.

- Interruptions in feeding services.

Statistical alerts will be based on data from the previous six months, excluding the current month. An absolute Z-score of 2.5 or higher will trigger an alert if enough historical data is available and the standard deviation is greater than zero. Alerts highlight potential problems that need further investigation. They do not necessarily indicate errors.
## Resource Allocation

Additional resources will be distributed based on the service gaps in each district.

The proposed allocation method is:

- **Allocation share** = District service gap / Total service gap
- **Recommended allocation** = Available additional resources × Allocation share

Districts with larger service gaps will receive more resources. The final allocation will be based on the analysis results and project assumptions.