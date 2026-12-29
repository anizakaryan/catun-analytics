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
