with funding as (
    select *,
        lag(total_donations) over (order by funding_month) as previous_donations,
        avg(total_donations) over (order by funding_month rows between 2 preceding and current row) as moving_average
    from mart.vw_MonthlyFunding
)
select funding_month, total_donations, donation_count, donor_count, total_expenses,
    funding_balance, funding_coverage_pct,
    round(100.0 * (total_donations - previous_donations) / nullif(previous_donations,0),2) as donation_growth_pct,
    round(moving_average,2) as moving_average,
    round(avg(total_donations) over (),2) as mean_monthly_donations,
    round(stdev(total_donations) over (),2) as monthly_std,
    round(100.0 * stdev(total_donations) over () / nullif(avg(total_donations) over (),0),2) as monthly_cv_pct
from funding
order by funding_month;