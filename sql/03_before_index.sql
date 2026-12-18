-- PostgreSQL Performance Optimization
-- Step 3: Measure query performance before indexing

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM employees_test
WHERE employee_id = 500000;