use Catun;

-- 1. Row counts, missing values and distinct values

declare @sql nvarchar(max);

select @sql = string_agg(cast(
    'select ' + quotename(table_name, '''') + ' as table_name, ' +
    quotename(column_name, '''') + ' as column_name,
    count(*) as total_rows,
    count(*) - count(' + quotename(column_name) + ') as null_count,
    count(distinct ' + quotename(column_name) + ') as distinct_count,
    cast(100.0 * (count(*) - count(' + quotename(column_name) + '))
    / nullif(count(*), 0) as decimal(5,2)) as null_pct
    from dbo.' + quotename(table_name)
as nvarchar(max)), ' union all ')
from information_schema.columns
where table_schema = 'dbo';

set @sql = @sql + ' order by table_name, column_name';

exec sp_executesql @sql;


-- 2. Duplicate business keys

select 'DistrictSurveys' as table_name, count(*) as duplicate_groups
from (
    select district_id, survey_date
    from DistrictSurveys
    group by district_id, survey_date
    having count(*) > 1
) d

union all

select 'FeedingLogs', count(*)
from (
    select facility_id, feeding_datetime
    from FeedingLogs
    group by facility_id, feeding_datetime
    having count(*) > 1
) d

union all

select 'Adoptions', count(*)
from (
    select cat_id
    from Adoptions
    group by cat_id
    having count(*) > 1
) d

union all

select 'Budgets', count(*)
from (
    select district_id, budget_month, expense_category
    from Budgets
    group by district_id, budget_month, expense_category
    having count(*) > 1
) d;