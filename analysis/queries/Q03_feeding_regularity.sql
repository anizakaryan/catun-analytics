select d.district_name,
    count(distinct f.facility_id) as feeding_stations,
    sum(f.eligible_days) as eligible_days,
    sum(f.feeding_days) as feeding_days,
    sum(f.missed_days) as missed_days,
    sum(f.total_food_kg) as distributed_food_kg,
    round(100.0 * sum(f.feeding_days) / nullif(sum(f.eligible_days),0),2) as regularity_pct
from mart.vw_FeedingRegularity f
join dbo.Districts d on f.district_id = d.district_id
where f.survey_month = '2026-11-01'
group by d.district_name
order by regularity_pct;