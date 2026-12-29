create view mart.vw_PopulationGrowth as
with population as (
    select *,
        lag(estimated_cat_count) over (partition by district_id order by survey_month) as previous_population,
        avg(1.0 * estimated_cat_count) over (partition by district_id order by survey_month rows between 2 preceding and current row) as moving_average
    from dw.vw_DistrictSurveys
)
select *,
    estimated_cat_count - previous_population as population_change,
    round(100.0 * (estimated_cat_count - previous_population) / nullif(previous_population,0),2) as growth_pct
from population;