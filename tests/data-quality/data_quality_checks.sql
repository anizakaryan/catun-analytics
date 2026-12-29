use Catun;

select 'DQ01' as rule_id, 'Birth date after registration' as rule_name, count(*) as violations
from Cats
where estimated_birth_date > registration_date

union all

select 'DQ02', 'Adoption before registration', count(*)
from Adoptions a
join Cats c on a.cat_id = c.cat_id
where a.adoption_date < c.registration_date

union all

select 'DQ03', 'Inconsistent adoption status', count(*)
from Cats c
left join Adoptions a on c.cat_id = a.cat_id
where (c.status = 'Adopted' and a.adoption_id is null) or (c.status <> 'Adopted' and a.adoption_id is not null)

union all

select 'DQ04', 'Medical procedure before registration', count(*)
from MedicalRecords m
join Cats c on m.cat_id = c.cat_id
where m.procedure_date < c.registration_date

union all

select 'DQ05', 'Feeding outside facility operating dates', count(*)
from FeedingLogs l
join Facilities f on l.facility_id = f.facility_id
where f.facility_type <> 'Feeding station' or cast(l.feeding_datetime as date) < f.installation_date or cast(l.feeding_datetime as date) >= f.deactivation_date

union all

select 'DQ06', 'Feeding outside staff working period', count(*)
from FeedingLogs l
join Staff s on l.staff_id = s.staff_id
where cast(l.feeding_datetime as date) < s.start_date or cast(l.feeding_datetime as date) > s.end_date

union all

select 'DQ07', 'Inconsistent salary records', count(*)
from Staff
where (staff_type = 'Volunteer' and monthly_salary is not null) or (staff_type = 'Employee' and (monthly_salary is null or monthly_salary <= 0))

union all

select 'DQ08', 'Expense without corresponding budget', count(*)
from Expenses e
where not exists (
    select 1
    from Budgets b
    where (b.district_id = e.district_id or (b.district_id is null and e.district_id is null)) and b.expense_category = e.expense_category and b.budget_month = datefromparts(year(e.expense_date),month(e.expense_date),1)
)

union all

select 'DQ09', 'Inconsistent donor classification', count(*)
from (
    select donor_id
    from Donations
    group by donor_id
    having count(distinct donor_type) > 1
) d

union all

select 'DQ10', 'Sterilization date without matching medical record', count(*)
from Cats c
where c.sterilization_date is not null and not exists (
    select 1
    from MedicalRecords m
    where m.cat_id = c.cat_id and m.procedure_type = 'Sterilization' and m.procedure_date = c.sterilization_date and m.outcome = 'Completed'
);