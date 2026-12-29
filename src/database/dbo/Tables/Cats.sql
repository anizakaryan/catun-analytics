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
