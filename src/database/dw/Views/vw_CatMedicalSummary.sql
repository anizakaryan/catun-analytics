create view dw.vw_CatMedicalSummary as
select c.cat_id, c.district_id, c.status, c.sterilization_status,
    count(m.medical_id) as medical_records
from dbo.Cats c
left join dbo.MedicalRecords m on c.cat_id = m.cat_id
group by c.cat_id, c.district_id, c.status, c.sterilization_status;