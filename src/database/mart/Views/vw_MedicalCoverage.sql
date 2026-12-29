create view mart.vw_MedicalCoverage as
select d.district_id, d.district_name, count(*) as registered_cats,
    sum(case when c.sterilization_status = 'Sterilized' then 1 else 0 end) as sterilized_cats,
    sum(case when c.sterilization_status = 'Unknown' then 1 else 0 end) as unknown_status,
    sum(case when c.medical_records > 0 then 1 else 0 end) as cats_with_medical_records,
    round(100.0 * sum(case when c.sterilization_status = 'Sterilized' then 1 else 0 end) / count(*),2) as sterilization_pct,
    round(100.0 * sum(case when c.medical_records > 0 then 1 else 0 end) / count(*),2) as medical_coverage_pct,
    sum(case when c.status = 'Stray' and c.sterilization_status = 'Not sterilized' then 1 else 0 end) as unsterilized_strays
from dw.vw_CatMedicalSummary c
join dbo.Districts d on c.district_id = d.district_id
group by d.district_id, d.district_name;