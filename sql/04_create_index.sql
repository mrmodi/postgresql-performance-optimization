-- PostgreSQL Performance Optimization
-- Step 4: Create an index on employee_id

CREATE INDEX idx_employees_test_id
ON employees_test (employee_id);