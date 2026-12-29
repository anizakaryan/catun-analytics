use Catun;

select 'T01' as test_id, 'Negative feeding gaps' as test_name,
    case when count(*) = 0 then 'PASS' else 'FAIL' end as result
from mart.vw_FeedingRegularity
where missed_days < 0

union all

select 'T02', 'Invalid sterilization coverage',
    case when count(*) = 0 then 'PASS' else 'FAIL' end
from mart.vw_MedicalCoverage
where sterilization_pct < 0 or sterilization_pct > 100

union all

select 'T03', 'Invalid medical coverage',
    case when count(*) = 0 then 'PASS' else 'FAIL' end
from mart.vw_MedicalCoverage
where medical_coverage_pct < 0 or medical_coverage_pct > 100

union all

select 'T04', 'District coverage',
    case when count(*) = 12 then 'PASS' else 'FAIL' end
from mart.vw_StaffDistribution

union all

select 'T05', 'Donation totals reconciliation',
    case when
        (select sum(total_donations) from mart.vw_MonthlyFunding) =
        (select sum(amount) from dbo.Donations)
    then 'PASS' else 'FAIL' end

union all

select 'T06', 'Expense totals reconciliation',
    case when
        (select sum(actual_amount) from mart.vw_BudgetPerformance) =
        (select sum(amount) from dbo.Expenses)
    then 'PASS' else 'FAIL' end;