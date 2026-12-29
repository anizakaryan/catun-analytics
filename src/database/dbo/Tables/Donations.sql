CREATE TABLE dbo.Donations (
    donation_id INT IDENTITY(1,1) PRIMARY KEY,
    donor_id INT NOT NULL CHECK (donor_id > 0),
    donor_type VARCHAR(20) NOT NULL CHECK (donor_type IN ('Individual','Business','Grant')),
    district_id INT NULL REFERENCES dbo.Districts(district_id),
    donation_date DATE NOT NULL,
    amount DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    purpose VARCHAR(30) NOT NULL CHECK (purpose IN ('Food','Medical','Shelter','General'))
);
