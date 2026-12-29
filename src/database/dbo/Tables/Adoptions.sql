CREATE TABLE dbo.Adoptions (
    adoption_id INT IDENTITY(1,1) PRIMARY KEY,
    cat_id INT NOT NULL UNIQUE REFERENCES dbo.Cats(cat_id),
    staff_id INT NOT NULL REFERENCES dbo.Staff(staff_id),
    adopter_id INT NOT NULL CHECK (adopter_id > 0),
    adoption_date DATE NOT NULL
);
