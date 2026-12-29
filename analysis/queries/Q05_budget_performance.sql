select district_name, expense_category,
    sum(allocated_amount) as total_budget,
    sum(actual_amount) as total_expenses,
    sum(budget_variance) as net_budget_variance,
    round(100.0 * sum(actual_amount) / nullif(sum(allocated_amount),0),2) as utilization_pct,
    sum(case when budget_variance < 0 then 1 else 0 end) as months_over_budget,
    sum(case when budget_variance < 0 then -budget_variance else 0 end) as total_overrun
from mart.vw_BudgetPerformance
where district_id is not null
group by district_name, expense_category
order by total_overrun desc;