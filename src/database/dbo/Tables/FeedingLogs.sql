CREATE TABLE dbo.FeedingLogs (
    feeding_id INT IDENTITY(1,1) PRIMARY KEY,
    facility_id INT NOT NULL REFERENCES dbo.Facilities(facility_id),
    staff_id INT NOT NULL REFERENCES dbo.Staff(staff_id),
    feeding_datetime DATETIME2(0) NOT NULL,
    food_kg DECIMAL(6,2) NOT NULL CHECK (food_kg > 0),
    food_type VARCHAR(20) NOT NULL CHECK (food_type IN ('Dry','Wet','Mixed')),
    UNIQUE (facility_id, feeding_datetime)
);
