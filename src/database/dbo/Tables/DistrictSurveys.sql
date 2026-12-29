CREATE TABLE dbo.DistrictSurveys (
    survey_id INT IDENTITY(1,1) PRIMARY KEY,
    district_id INT NOT NULL REFERENCES dbo.Districts(district_id),
    survey_date DATE NOT NULL,
    estimated_cat_count INT NOT NULL CHECK (estimated_cat_count >= 0),
    UNIQUE (district_id, survey_date)
);
