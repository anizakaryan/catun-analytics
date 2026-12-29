create view mart.vw_StaffDistribution as
with population as (
    select district_id, district_name, estimated_cat_count,
        row_number() over (partition by district_id order by survey_date desc) as rn
    from dw.vw_DistrictSurveys
),
staff_count as (
    select district_id, count(*) as total_staff,
        sum(case when staff_type = 'Employee' then 1 else 0 end) as employees,
        sum(case when staff_type = 'Volunteer' then 1 else 0 end) as volunteers
    from dbo.Staff
    where start_date <= '2026-11-30' and (end_date is null or end_date >= '2026-11-30')
    group by district_id
)
select p.district_id, p.district_name, p.estimated_cat_count,
    coalesce(s.employees,0) as employees,
    coalesce(s.volunteers,0) as volunteers,
    coalesce(s.total_staff,0) as total_staff,
    round(100.0 * coalesce(s.total_staff,0) / nullif(p.estimated_cat_count,0),2) as staff_per_100_cats,
    round(1.0 * p.estimated_cat_count / nullif(s.total_staff,0),2) as cats_per_staff
from population p
left join staff_count s on p.district_id = s.district_id
where p.rn = 1;