
# Data Dictionary

Metadata is available in [data_dictionary.csv](data_dictionary.csv).

## Business Definitions

| Table | Column | Description |
|---|---|---|
| Districts | district_id | Unique district identifier |
| Districts | district_name | Administrative district name |
| Districts | area_km2 | Illustrative district area in square kilometers |
| Cats | cat_id | Unique cat identifier |
| Cats | cat_name | Cat name, if known |
| Cats | district_id | Assigned district |
| Cats | gender | Recorded gender |
| Cats | estimated_birth_date | Estimated date of birth |
| Cats | registration_date | Date of registration |
| Cats | sterilization_date | Date of sterilization, if known |
| Cats | status | Current recorded cat status |
| Cats | sterilization_status | Current sterilization status |
| DistrictSurveys | survey_id | Unique survey identifier |
| DistrictSurveys | district_id | Surveyed district |
| DistrictSurveys | survey_date | Survey date |
| DistrictSurveys | estimated_cat_count | Estimated stray cat population |
| Facilities | facility_id | Unique facility identifier |
| Facilities | district_id | Facility district |
| Facilities | facility_type | Feeding station or shelter |
| Facilities | address | Synthetic facility location |
| Facilities | installation_date | Opening or installation date |
| Facilities | capacity | Nominal facility capacity |
| Facilities | status | Current operational status |
| Facilities | deactivation_date | Date of deactivation |
| Staff | staff_id | Unique staff identifier |
| Staff | district_id | Assigned district |
| Staff | first_name | Synthetic first name |
| Staff | last_name | Synthetic last name |
| Staff | staff_type | Employee or volunteer |
| Staff | role | Assigned responsibility |
| Staff | start_date | Employment or volunteering start date |
| Staff | end_date | End date, if applicable |
| Staff | monthly_salary | Monthly employee salary in AMD |
| FeedingLogs | feeding_id | Unique feeding event identifier |
| FeedingLogs | facility_id | Feeding facility |
| FeedingLogs | staff_id | Responsible staff member |
| FeedingLogs | feeding_datetime | Feeding event date and time |
| FeedingLogs | food_kg | Distributed food in kilograms |
| FeedingLogs | food_type | Dry, wet or mixed food |
| MedicalRecords | medical_id | Unique medical record identifier |
| MedicalRecords | cat_id | Cat receiving medical care |
| MedicalRecords | procedure_type | Type of medical procedure |
| MedicalRecords | procedure_date | Date of medical procedure |
| MedicalRecords | clinic_name | Synthetic veterinary clinic name |
| MedicalRecords | outcome | Recorded procedure outcome |
| Adoptions | adoption_id | Unique adoption identifier |
| Adoptions | cat_id | Adopted cat |
| Adoptions | staff_id | Responsible staff member |
| Adoptions | adopter_id | Synthetic adopter identifier |
| Adoptions | adoption_date | Adoption date |
| Donations | donation_id | Unique donation identifier |
| Donations | donor_id | Synthetic donor identifier |
| Donations | donor_type | Donor classification |
| Donations | district_id | Target district, if specified |
| Donations | donation_date | Donation date |
| Donations | amount | Donated amount in AMD |
| Donations | purpose | Intended use of donation |
| Expenses | expense_id | Unique expense identifier |
| Expenses | district_id | District associated with expense |
| Expenses | expense_date | Expense date |
| Expenses | expense_category | Expense classification |
| Expenses | amount | Actual expense in AMD |
| Budgets | budget_id | Unique budget identifier |
| Budgets | district_id | District receiving allocation |
| Budgets | budget_month | Budget allocation month |
| Budgets | expense_category | Budget category |
| Budgets | allocated_amount | Planned allocation in AMD |

## Interpretation Notes

- Registered cats are not equivalent to the estimated stray population.
- Distributed food does not represent measured food consumption.
- A null district identifier in financial tables represents
  an organization-wide record.
- Composite UNIQUE constraints do not imply that each
  individual column is unique.
