-- PostgreSQL Performance Optimization
-- Step 2: Generate 1 million employee records

INSERT INTO employees_test (
    employee_id,
    name,
    department,
    salary
)
SELECT
    i,
    'Employee_' || i,
    CASE
        WHEN i % 3 = 0 THEN 'IT'
        WHEN i % 3 = 1 THEN 'HR'
        ELSE 'Finance'
    END,
    30000 + (i % 70000)
FROM GENERATE_SERIES(1, 1000000) AS i;

ANALYZE employees_test;