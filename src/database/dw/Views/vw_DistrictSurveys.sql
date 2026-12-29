create view dw.vw_DistrictSurveys as
select s.district_id, d.district_name, s.survey_date,
       datefromparts(year(s.survey_date),month(s.survey_date),1) as survey_month,
       s.estimated_cat_count
from dbo.DistrictSurveys s
JOIN dbo.Districts d on s.district_id = d.district_id;