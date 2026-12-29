create view dw.vw_FeedingStationMonths as
with months as (
    select distinct survey_month
    from dw.vw_DistrictSurveys
),
periods as (
    select f.facility_id, f.district_id, m.survey_month,
        case when f.installation_date > m.survey_month then f.installation_date
             else m.survey_month end as start_date,
        case when f.deactivation_date <= eomonth(m.survey_month) then dateadd(day,-1,f.deactivation_date)
             else eomonth(m.survey_month) end as end_date
    from dbo.Facilities f
    cross join months m
    where f.facility_type = 'Feeding station' and f.installation_date <= eomonth(m.survey_month)
)
select facility_id, district_id, survey_month,
    datediff(day,start_date,end_date) + 1 as eligible_days
from periods
where end_date >= start_date;