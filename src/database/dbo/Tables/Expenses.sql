CREATE TABLE dbo.Expenses (
    expense_id INT IDENTITY(1,1) PRIMARY KEY,
    district_id INT NULL REFERENCES dbo.Districts(district_id),
    expense_date DATE NOT NULL,
    expense_category VARCHAR(30) NOT NULL CHECK (expense_category IN ('Food','Medical','Shelter','Feeding Station','Salary','Transport','Administration')),
    amount DECIMAL(12,2) NOT NULL CHECK (amount > 0)
);
