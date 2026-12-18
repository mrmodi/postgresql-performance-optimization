# PostgreSQL Performance Optimization — Benchmark Results

## 1. Objective

Evaluate the effect of a B-tree index on a selective employee lookup in a PostgreSQL table containing 1,000,000 synthetic records.

## 2. Environment and methodology

- PostgreSQL: 18.7
- Operating system: Windows
- Database: `practice`
- Table: `employees_test`
- Dataset: 1,000,000 synthetic employee records generated using `GENERATE_SERIES()`
- Tool: PostgreSQL `psql` in the VS Code terminal
- Benchmark method: `EXPLAIN (ANALYZE, BUFFERS)`
- Measurement: one recorded execution before and one after index creation

The table deliberately has no primary key or initial index so that the unindexed lookup can be measured. Table statistics were updated using `ANALYZE employees_test` after loading the data.

## 3. Benchmark query

The same query was executed before and after index creation:

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM employees_test
WHERE employee_id = 500000;
```

- `EXPLAIN` displays the execution plan selected by the query planner.
- `ANALYZE` executes the query and reports actual timing and row counts.
- `BUFFERS` reports buffer activity, including shared buffer hits and reads.
- The filter selects one employee from the million-row dataset.

## 4. Before indexing

### Recorded execution plan

```text
Gather  (cost=1000.00..13900.43 rows=1 width=29) (actual time=42.208..71.018 rows=1.00 loops=1)
  Workers Planned: 2
  Workers Launched: 2
  Buffers: shared hit=7692
  ->  Parallel Seq Scan on employees_test  (cost=0.00..12900.33 rows=1 width=29) (actual time=21.260..28.580 rows=0.33 loops=3)
        Filter: (employee_id = 500000)
        Rows Removed by Filter: 333333
        Buffers: shared hit=7692
Planning:
  Buffers: shared hit=17
Planning Time: 0.264 ms
Execution Time: 71.060 ms
```

### Explanation

PostgreSQL selected a parallel sequential scan because there was no suitable index. Two additional workers and the leader participated in scanning the table. The Gather node collected the matching result.

The scan node reports averages across three loops: approximately 333,333 rejected rows per participant and 0.33 returned rows per loop. These rounded averages correspond to one matching row overall. Work is distributed dynamically rather than necessarily equally.

The Gather and child scan buffer counts describe the same inclusive execution activity and must not be added together. The execution accessed 7,692 shared buffers, all reported as hits. Planning accessed another 17 shared buffers, reported separately.

The estimated `cost` values are planner cost units, not milliseconds. The final `Execution Time` is the measured execution duration, separate from planning time.

## 5. Index creation

```sql
CREATE INDEX idx_employees_test_id
ON employees_test (employee_id);
```

PostgreSQL uses a B-tree index by default. This index organizes employee IDs into a searchable structure, allowing a selective equality lookup to locate matching entries without scanning the entire table. Because the query selects all columns, the index scan also retrieves the matching table row.

The index was verified using `\d employees_test`:

```text
Indexes:
    "idx_employees_test_id" btree (employee_id)
```

## 6. After indexing

### Recorded execution plan

```text
Index Scan using idx_employees_test_id on employees_test  (cost=0.42..8.44 rows=1 width=29) (actual time=0.059..0.060 rows=1.00 loops=1)
  Index Cond: (employee_id = 500000)
  Index Searches: 1
  Buffers: shared hit=1 read=3
Planning:
  Buffers: shared hit=10 read=1
Planning Time: 1.918 ms
Execution Time: 0.085 ms
```

### Explanation

The query planner selected an Index Scan using `idx_employees_test_id`. The `Index Cond` identifies the equality condition applied to the index. One index search returned one matching employee.

Execution required four shared buffer accesses: one hit and three reads. A hit means the block was already in PostgreSQL shared buffers; a read means it had to be brought into shared buffers, potentially from the operating system cache rather than physical disk.

Planning time increased in this run. Index metadata, alternative access paths and cache conditions may contribute, but a single measurement cannot establish the cause.

## 7. Performance comparison

| Metric | Before indexing | After indexing |
| --- | ---: | ---: |
| Dataset rows | 1,000,000 | 1,000,000 |
| Scan type | Parallel Seq Scan | Index Scan |
| Execution time | 71.060 ms | 0.085 ms |
| Planning time | 0.264 ms | 1.918 ms |
| Execution shared buffer hits | 7,692 | 1 |
| Execution shared buffer reads | 0 | 3 |
| Total execution shared buffer accesses | 7,692 | 4 |
| Additional parallel workers launched | 2 | 0 |
| Matching rows | 1 | 1 |

## 8. Performance calculations

### Execution time reduction

```text
((71.060 - 0.085) / 71.060) × 100 = 99.88% (rounded)
```

### Execution speedup factor

```text
71.060 / 0.085 = 836×
```

### Execution shared buffer access reduction

```text
((7692 - 4) / 7692) × 100 = 99.95% (rounded)
```

The indexed lookup reduced measured execution time by 99.88% and execution shared buffer accesses by 99.95%. These calculations exclude planning time and planning buffer activity. They do not represent end-to-end application latency or unique disk pages read.

## 9. Engineering trade-offs

- Indexes are particularly useful for selective lookups that return a small fraction of a large table.
- Sequential scans can be more efficient when a query retrieves a large portion of a table.
- Indexes consume storage and add maintenance overhead to inserts, deletes and updates affecting indexed data.
- Index creation itself requires resources; its duration and storage cost were not measured in this experiment.
- The planner chooses an access method based on estimated costs and available statistics.

## 10. Reproduction instructions

Connect to a fresh, dedicated PostgreSQL benchmark database using `psql`. From the project directory, run these files in order:

```text
\i sql/01_create_table.sql
\i sql/02_generate_data.sql
\i sql/03_before_index.sql
\i sql/04_create_index.sql
\i sql/05_after_index.sql
```

Use a fresh benchmark table with no existing index. Run the data generation script only once per fresh table to avoid duplicate records. Do not delete existing tables or indexes belonging to other projects.

Verify the dataset using:

```sql
SELECT COUNT(*) FROM employees_test;
```

Expected result: `1000000`.

## 11. Limitations and future improvements

This is a single before-and-after experiment on a local Windows environment using synthetic data. Cache state, hardware, PostgreSQL configuration, concurrent activity and data distribution can influence the results. The measured speedup is specific to this lookup and is not a guarantee for other queries or production workloads.

A more rigorous benchmark would repeat both conditions, compare median execution times, control cache conditions where practical, and measure index size, creation time and write overhead. Those additional measurements have not been performed in this project.

## 12. Conclusion

The experiment demonstrated how a B-tree index can improve a selective PostgreSQL lookup. On a dataset of one million synthetic employee records, the observed execution plan changed from a Parallel Sequential Scan to an Index Scan, reducing measured execution time from 71.060 ms to 0.085 ms (99.88% reduction; 836× execution speedup in this run).

The project demonstrates SQL, synthetic data generation, PostgreSQL indexing, query execution plan interpretation and performance benchmarking.
