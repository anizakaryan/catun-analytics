-- Catun: synthetic analytics database, SQL Server / SSMS.
-- Creates a new database if needed; never deletes an existing database.
USE master;
GO
IF DB_ID(N'Catun') IS NULL
    EXEC(N'CREATE DATABASE Catun');
GO
USE Catun;
GO
SET XACT_ABORT ON;
IF EXISTS (SELECT 1 FROM sys.tables WHERE schema_id = SCHEMA_ID('dbo')
    AND name IN ('Districts','Cats','DistrictSurveys','Facilities','FeedingLogs','MedicalRecords','Adoptions','Staff','Donations','Expenses','Budgets'))
    THROW 50001, 'Project tables already exist. This setup script is for an empty project database.', 1;
BEGIN TRY
BEGIN TRANSACTION;
CREATE TABLE dbo.Districts (
    district_id INT IDENTITY(1,1) PRIMARY KEY,
    district_name NVARCHAR(50) NOT NULL UNIQUE,
    area_km2 DECIMAL(6,2) NOT NULL CHECK (area_km2 > 0)
);
CREATE TABLE dbo.Cats (
    cat_id INT IDENTITY(1,1) PRIMARY KEY,
    cat_name NVARCHAR(50) NULL,
    district_id INT NOT NULL REFERENCES dbo.Districts(district_id),
    gender VARCHAR(10) NOT NULL CHECK (gender IN ('Male','Female','Unknown')),
    estimated_birth_date DATE NULL,
    registration_date DATE NOT NULL,
    sterilization_date DATE NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('Stray','Adopted','Fostered','Missing','Deceased')),
    sterilization_status VARCHAR(20) NOT NULL CHECK (sterilization_status IN ('Sterilized','Not sterilized','Unknown')),
    CHECK (estimated_birth_date <= registration_date),
    CHECK (sterilization_date IS NULL OR (sterilization_status = 'Sterilized' AND
        (estimated_birth_date IS NULL OR sterilization_date >= estimated_birth_date)))
);
CREATE TABLE dbo.DistrictSurveys (
    survey_id INT IDENTITY(1,1) PRIMARY KEY,
    district_id INT NOT NULL REFERENCES dbo.Districts(district_id),
    survey_date DATE NOT NULL,
    estimated_cat_count INT NOT NULL CHECK (estimated_cat_count >= 0),
    UNIQUE (district_id, survey_date)
);
CREATE TABLE dbo.Facilities (
    facility_id INT IDENTITY(1,1) PRIMARY KEY,
    district_id INT NOT NULL REFERENCES dbo.Districts(district_id),
    facility_type VARCHAR(20) NOT NULL CHECK (facility_type IN ('Feeding station','Shelter')),
    address NVARCHAR(150) NOT NULL,
    installation_date DATE NOT NULL,
    capacity INT NOT NULL CHECK (capacity > 0),
    status VARCHAR(20) NOT NULL CHECK (status IN ('Active','Maintenance','Inactive')),
    deactivation_date DATE NULL,
    CHECK (deactivation_date >= installation_date),
    CHECK ((status = 'Inactive' AND deactivation_date IS NOT NULL) OR
           (status <> 'Inactive' AND deactivation_date IS NULL))
);
CREATE TABLE dbo.Staff (
    staff_id INT IDENTITY(1,1) PRIMARY KEY,
    district_id INT NOT NULL REFERENCES dbo.Districts(district_id),
    first_name NVARCHAR(50) NOT NULL,
    last_name NVARCHAR(50) NOT NULL,
    staff_type VARCHAR(15) NOT NULL CHECK (staff_type IN ('Employee','Volunteer')),
    role VARCHAR(50) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NULL,
    monthly_salary DECIMAL(12,2) NULL,
    CHECK (end_date >= start_date),
    CHECK ((staff_type = 'Volunteer' AND monthly_salary IS NULL) OR
        (staff_type = 'Employee' AND monthly_salary IS NOT NULL AND monthly_salary > 0))
);
CREATE TABLE dbo.FeedingLogs (
    feeding_id INT IDENTITY(1,1) PRIMARY KEY,
    facility_id INT NOT NULL REFERENCES dbo.Facilities(facility_id),
    staff_id INT NOT NULL REFERENCES dbo.Staff(staff_id),
    feeding_datetime DATETIME2(0) NOT NULL,
    food_kg DECIMAL(6,2) NOT NULL CHECK (food_kg > 0),
    food_type VARCHAR(20) NOT NULL CHECK (food_type IN ('Dry','Wet','Mixed')),
    UNIQUE (facility_id, feeding_datetime)
);
CREATE TABLE dbo.MedicalRecords (
    medical_id INT IDENTITY(1,1) PRIMARY KEY,
    cat_id INT NOT NULL REFERENCES dbo.Cats(cat_id),
    procedure_type VARCHAR(30) NOT NULL CHECK (procedure_type IN ('Sterilization','Vaccination','Deworming','Checkup','Treatment','Surgery')),
    procedure_date DATE NOT NULL,
    clinic_name NVARCHAR(100) NOT NULL,
    outcome VARCHAR(20) NOT NULL CHECK (outcome IN ('Completed','Follow-up required','Ongoing'))
);
CREATE TABLE dbo.Adoptions (
    adoption_id INT IDENTITY(1,1) PRIMARY KEY,
    cat_id INT NOT NULL UNIQUE REFERENCES dbo.Cats(cat_id),
    staff_id INT NOT NULL REFERENCES dbo.Staff(staff_id),
    adopter_id INT NOT NULL CHECK (adopter_id > 0),
    adoption_date DATE NOT NULL
);
CREATE TABLE dbo.Donations (
    donation_id INT IDENTITY(1,1) PRIMARY KEY,
    donor_id INT NOT NULL CHECK (donor_id > 0),
    donor_type VARCHAR(20) NOT NULL CHECK (donor_type IN ('Individual','Business','Grant')),
    district_id INT NULL REFERENCES dbo.Districts(district_id),
    donation_date DATE NOT NULL,
    amount DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    purpose VARCHAR(30) NOT NULL CHECK (purpose IN ('Food','Medical','Shelter','General'))
);
CREATE TABLE dbo.Expenses (
    expense_id INT IDENTITY(1,1) PRIMARY KEY,
    district_id INT NULL REFERENCES dbo.Districts(district_id),
    expense_date DATE NOT NULL,
    expense_category VARCHAR(30) NOT NULL CHECK (expense_category IN ('Food','Medical','Shelter','Feeding Station','Salary','Transport','Administration')),
    amount DECIMAL(12,2) NOT NULL CHECK (amount > 0)
);
CREATE TABLE dbo.Budgets (
    budget_id INT IDENTITY(1,1) PRIMARY KEY,
    district_id INT NULL REFERENCES dbo.Districts(district_id),
    budget_month DATE NOT NULL CHECK (DAY(budget_month) = 1),
    expense_category VARCHAR(30) NOT NULL CHECK (expense_category IN ('Food','Medical','Shelter','Feeding Station','Salary','Transport','Administration')),
    allocated_amount DECIMAL(12,2) NOT NULL CHECK (allocated_amount >= 0),
    UNIQUE (district_id, budget_month, expense_category)
);
COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
GO
USE Catun;

SELECT name
FROM sys.tables
ORDER BY name;