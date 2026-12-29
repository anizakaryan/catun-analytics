select *,
    rank() over (order by sterilization_pct) as sterilization_gap_rank
from mart.vw_MedicalCoverage
order by sterilization_gap_rank;