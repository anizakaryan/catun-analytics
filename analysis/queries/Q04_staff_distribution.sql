select *, rank() over (order by staff_per_100_cats) as shortage_rank
from mart.vw_StaffDistribution
order by shortage_rank;