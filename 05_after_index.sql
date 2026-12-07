-- PostgreSQL Performance Optimization
-- Step 5: Measure query performance after indexing

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM employees_test
WHERE employee_id = 500000;