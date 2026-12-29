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
