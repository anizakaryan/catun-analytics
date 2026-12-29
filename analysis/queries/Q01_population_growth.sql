with population as (
    select *,
        first_value(estimated_cat_count) over (partition by district_id order by survey_month) as initial_population,
        row_number() over (partition by district_id order by survey_month desc) as rn
    from mart.vw_PopulationGrowth
)
select district_name, initial_population,
    estimated_cat_count as current_population,
    estimated_cat_count - initial_population as total_change,
    round(100.0 * (estimated_cat_count - initial_population) / nullif(initial_population,0),2) as total_growth_pct,
    growth_pct as latest_month_growth_pct,
    round(moving_average,2) as moving_average
from population
where rn = 1
order by total_growth_pct desc;