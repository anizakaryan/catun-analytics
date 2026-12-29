CREATE TABLE dbo.MedicalRecords (
    medical_id INT IDENTITY(1,1) PRIMARY KEY,
    cat_id INT NOT NULL REFERENCES dbo.Cats(cat_id),
    procedure_type VARCHAR(30) NOT NULL CHECK (procedure_type IN ('Sterilization','Vaccination','Deworming','Checkup','Treatment','Surgery')),
    procedure_date DATE NOT NULL,
    clinic_name NVARCHAR(100) NOT NULL,
    outcome VARCHAR(20) NOT NULL CHECK (outcome IN ('Completed','Follow-up required','Ongoing'))
);
