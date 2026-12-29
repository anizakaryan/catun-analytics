create view mart.vw_FeedingRegularity as
with feeding as (
    select facility_id,
        datefromparts(year(feeding_datetime),month(feeding_datetime),1) as feeding_month,
        count(distinct cast(feeding_datetime as date)) as feeding_days,
        sum(food_kg) as total_food_kg
    from dbo.FeedingLogs
    group by facility_id, datefromparts(year(feeding_datetime),month(feeding_datetime),1)
)
select p.facility_id, p.district_id, p.survey_month, p.eligible_days,
    coalesce(f.feeding_days,0) as feeding_days,
    p.eligible_days - coalesce(f.feeding_days,0) as missed_days,
    coalesce(f.total_food_kg,0) as total_food_kg,
    round(100.0 * coalesce(f.feeding_days,0) / nullif(p.eligible_days,0),2) as regularity_pct
from dw.vw_FeedingStationMonths p
left join feeding f on p.facility_id = f.facility_id and p.survey_month = f.feeding_month;