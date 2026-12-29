use Catun;

-- 1. Descriptive statistics

with measurements as (
    select 'Donation amount' as metric, cast(amount as float) as value from Donations
    union all
    select 'Expense amount', cast(amount as float) from Expenses
    union all
    select 'Allocated budget', cast(allocated_amount as float) from Budgets
    union all
    select 'Monthly salary', cast(monthly_salary as float) from Staff
    union all
    select 'Distributed food (kg)', cast(food_kg as float) from FeedingLogs
    union all
    select 'Estimated cat population', cast(estimated_cat_count as float) from DistrictSurveys
    union all
    select 'Facility capacity', cast(capacity as float) from Facilities
),
percentiles as (
    select metric, value,
        percentile_cont(0.25) within group (order by value) over (partition by metric) as q1,
        percentile_cont(0.50) within group (order by value) over (partition by metric) as median,
        percentile_cont(0.75) within group (order by value) over (partition by metric) as q3
    from measurements
    where value is not null
)
select metric, count(*) as observations,
    min(value) as min_value,
    max(value) as max_value,
    round(avg(value), 2) as mean,
    round(max(median), 2) as median,
    round(var(value), 2) as variance,
    round(stdev(value), 2) as standard_deviation,
    round(max(q1), 2) as q1,
    round(max(q3), 2) as q3,
    round(max(q3) - max(q1), 2) as iqr,
    round(100.0 * stdev(value) / nullif(avg(value), 0), 2) as cv_pct
from percentiles
group by metric
order by metric;
-- 2. Frequency distributions

with distributions as (
    select 'Cat gender' as metric, gender as category, count(*) as frequency
    from Cats group by gender

    union all

    select 'Cat status', status, count(*)
    from Cats group by status

    union all

    select 'Sterilization status', sterilization_status, count(*)
    from Cats group by sterilization_status

    union all

    select 'Facility type', facility_type, count(*)
    from Facilities group by facility_type

    union all

    select 'Staff type', staff_type, count(*)
    from Staff group by staff_type

    union all

    select 'Donor type', donor_type, count(*)
    from Donations group by donor_type

    union all

    select 'Expense category', expense_category, count(*)
    from Expenses group by expense_category
)
select metric, category, frequency,
    round(100.0 * frequency / sum(frequency) over (partition by metric), 2) as percentage
from distributions
order by metric, frequency desc;