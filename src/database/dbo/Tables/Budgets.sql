CREATE TABLE dbo.Budgets (
    budget_id INT IDENTITY(1,1) PRIMARY KEY,
    district_id INT NULL REFERENCES dbo.Districts(district_id),
    budget_month DATE NOT NULL CHECK (DAY(budget_month) = 1),
    expense_category VARCHAR(30) NOT NULL CHECK (expense_category IN ('Food','Medical','Shelter','Feeding Station','Salary','Transport','Administration')),
    allocated_amount DECIMAL(12,2) NOT NULL CHECK (allocated_amount >= 0),
    UNIQUE (district_id, budget_month, expense_category)
);
