create view mart.vw_BudgetPerformance as
with expenses as (
    select district_id, expense_category,
        datefromparts(year(expense_date),month(expense_date),1) as expense_month,
        sum(amount) as actual_amount
    from dbo.Expenses
    group by district_id, expense_category, datefromparts(year(expense_date),month(expense_date),1)
)
select b.district_id, coalesce(d.district_name,'Organization-wide') as district_name,
    b.budget_month, b.expense_category, b.allocated_amount,
    coalesce(e.actual_amount,0) as actual_amount,
    b.allocated_amount - coalesce(e.actual_amount,0) as budget_variance,
    round(100.0 * coalesce(e.actual_amount,0) / nullif(b.allocated_amount,0),2) as utilization_pct
from dbo.Budgets b
left join expenses e on (b.district_id = e.district_id or (b.district_id is null and e.district_id is null)) and b.expense_category = e.expense_category and b.budget_month = e.expense_month
left join dbo.Districts d on b.district_id = d.district_id;