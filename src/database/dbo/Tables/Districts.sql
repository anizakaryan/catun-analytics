CREATE TABLE dbo.Districts (
    district_id INT IDENTITY(1,1) PRIMARY KEY,
    district_name NVARCHAR(50) NOT NULL UNIQUE,
    area_km2 DECIMAL(6,2) NOT NULL CHECK (area_km2 > 0)
);
