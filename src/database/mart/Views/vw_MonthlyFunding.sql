create view mart.vw_MonthlyFunding as
with months as (
    select distinct survey_month
    from dw.vw_DistrictSurveys
),
donations as (
    select datefromparts(year(donation_date),month(donation_date),1) as donation_month,
        sum(amount) as total_donations, count(*) as donation_count,
        count(distinct donor_id) as donor_count
    from dbo.Donations
    group by datefromparts(year(donation_date),month(donation_date),1)
),
expenses as (
    select datefromparts(year(expense_date),month(expense_date),1) as expense_month,
        sum(amount) as total_expenses
    from dbo.Expenses
    group by datefromparts(year(expense_date),month(expense_date),1)
)
select m.survey_month as funding_month,
    coalesce(d.total_donations,0) as total_donations,
    coalesce(d.donation_count,0) as donation_count,
    coalesce(d.donor_count,0) as donor_count,
    coalesce(e.total_expenses,0) as total_expenses,
    coalesce(d.total_donations,0) - coalesce(e.total_expenses,0) as funding_balance,
    round(100.0 * coalesce(d.total_donations,0) / nullif(e.total_expenses,0),2) as funding_coverage_pct
from months m
left join donations d on m.survey_month = d.donation_month
left join expenses e on m.survey_month = e.expense_month;