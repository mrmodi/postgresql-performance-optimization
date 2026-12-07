# PostgreSQL Performance Optimization

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-18.7-336791?logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/Language-SQL-blue)
![Records](https://img.shields.io/badge/Dataset-1%20Million-blue)
![Performance](https://img.shields.io/badge/Execution%20Time%20Reduction-99.88%25-success)

## Project Overview

A database performance optimization project demonstrating how B-tree indexing can improve selective query execution in PostgreSQL.

The project uses one million synthetic employee records to compare query execution plans, execution times and buffer accesses before and after implementing an index.

The experiment demonstrates practical database optimization techniques relevant to data engineering and large-scale data processing.

## Key Achievements

| Metric | Result |
|---|---:|
| Dataset size | 1,000,000 records |
| Execution time before indexing | 71.060 ms |
| Execution time after indexing | 0.085 ms |
| Execution time reduction | 99.88% |
| Execution speedup | 836× |
| Execution buffer access reduction | 99.95% |

These results were measured on a local PostgreSQL 18.7 database for a specific employee lookup query.

## Business Problem

As datasets grow, retrieving individual records without appropriate indexes can require scanning large portions of a database.

This can lead to:

- Increased query execution time
- Unnecessary database page accesses
- Higher computational overhead
- Reduced application responsiveness

The objective of this project is to evaluate how indexing can improve a selective lookup on a large relational dataset.

## Technologies Used

| Technology | Purpose |
|---|---|
| PostgreSQL 18.7 | Relational database management |
| SQL | Data generation, querying and optimization |
| B-tree Index | Efficient record lookup |
| EXPLAIN ANALYZE | Query execution plan analysis |
| BUFFERS | Database buffer access analysis |
| GENERATE_SERIES | Synthetic dataset generation |
| VS Code | SQL development |
| psql | PostgreSQL command-line interface |
| Git and GitHub | Version control and documentation |

## Project Architecture

```mermaid
flowchart TD
    A[Generate 1 Million Employee Records] --> B[PostgreSQL Employee Table]
    B --> C[Execute Baseline Query]
    C --> D[Parallel Sequential Scan]
    D --> E[Record Baseline Metrics]
    E --> F[Create B-tree Index]
    F --> G[Execute Identical Query]
    G --> H[Index Scan]
    H --> I[Compare Performance Metrics]
    I --> J[Document Benchmark Results]
```

## Dataset

The dataset contains one million synthetic employee records generated using PostgreSQL's GENERATE_SERIES function.

### Table Schema

| Column | Data Type | Description |
|---|---|---|
| employee_id | INTEGER | Employee identifier |
| name | VARCHAR(100) | Generated employee name |
| department | VARCHAR(50) | IT, HR or Finance |
| salary | NUMERIC(10,2) | Generated employee salary |

### Sample Records

| employee_id | name | department | salary |
|---:|---|---|---:|
| 1 | Employee_1 | HR | 30001.00 |
| 2 | Employee_2 | Finance | 30002.00 |
| 3 | Employee_3 | IT | 30003.00 |
| 4 | Employee_4 | HR | 30004.00 |
| 5 | Employee_5 | Finance | 30005.00 |

The dataset is generated programmatically, so no large CSV file is required.

## Project Structure

```text
postgresql_perfomance_optimization/
├── 01_create_table.sql
├── 02_generate_data.sql
├── 03_before_index.sql
├── 04_create_index.sql
├── 05_after_index.sql
├── benchmark_results.md
└── README.md
```

## Implementation

### 1. Create the Benchmark Table

```sql
CREATE TABLE employees_test (
    employee_id INTEGER NOT NULL,
    name VARCHAR(100),
    department VARCHAR(50),
    salary NUMERIC(10, 2)
);
```

A primary key is intentionally omitted to prevent PostgreSQL from automatically creating an index before the baseline benchmark.

In a production database, appropriate primary keys and constraints should normally be implemented.

### 2. Generate One Million Records

```sql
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
```

Verify the dataset:

```sql
SELECT COUNT(*)
FROM employees_test;
```

Result:

```text
1000000
```

### 3. Measure Baseline Performance

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM employees_test
WHERE employee_id = 500000;
```

PostgreSQL selected a Parallel Sequential Scan with two additional workers.

| Metric | Baseline Result |
|---|---:|
| Execution time | 71.060 ms |
| Planning time | 0.264 ms |
| Shared buffers hit | 7,692 |
| Matching records | 1 |

### 4. Create a B-tree Index

```sql
CREATE INDEX idx_employees_test_id
ON employees_test (employee_id);
```

The index provides an efficient access path for selective employee ID lookups.

### 5. Measure Optimized Performance

The identical benchmark query was executed after index creation.

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM employees_test
WHERE employee_id = 500000;
```

PostgreSQL selected an Index Scan using idx_employees_test_id.

| Metric | Optimized Result |
|---|---:|
| Execution time | 0.085 ms |
| Planning time | 1.918 ms |
| Shared buffers hit | 1 |
| Shared buffers read | 3 |
| Matching records | 1 |

## Performance Comparison

| Metric | Before Index | After Index |
|---|---:|---:|
| Dataset size | 1,000,000 | 1,000,000 |
| Execution plan | Parallel Seq Scan | Index Scan |
| Execution time | 71.060 ms | 0.085 ms |
| Planning time | 0.264 ms | 1.918 ms |
| Shared buffers hit | 7,692 | 1 |
| Shared buffers read | 0 | 3 |
| Execution buffer accesses | 7,692 | 4 |
| Additional parallel workers | 2 | 0 |
| Records returned | 1 | 1 |

### Performance Improvement

```mermaid
flowchart LR
    A["Before Index: 71.060 ms"] --> B["B-tree Index"]
    B --> C["After Index: 0.085 ms"]
    C --> D["99.88% Execution Time Reduction"]
```

The indexed lookup achieved approximately 836 times faster execution in this benchmark.

For detailed execution plans, calculations and technical explanations, see [Benchmark Results](benchmark_results.md).

## How to Run This Project

### Prerequisites

- PostgreSQL installed locally
- Access to the psql command-line interface
- Git
- A PostgreSQL database for testing

### Clone the Repository

```bash
git clone https://github.com/mrmodi/data-engineering-practice.git
```

Navigate to the project directory:

```bash
cd data-engineering-practice/src/postgresql_perfomance_optimization
```

Connect to your PostgreSQL practice database:

```bash
psql -U postgres -d practice
```

The practice database must already exist.

### Execute the SQL Scripts

Run the following commands inside psql in the specified order:

```sql
\i 01_create_table.sql
\i 02_generate_data.sql
\i 03_before_index.sql
\i 04_create_index.sql
\i 05_after_index.sql
```

Use a fresh benchmark table when reproducing the experiment. Do not execute the data generation script repeatedly against the same populated table, as this will insert duplicate records.

## Engineering Concepts Demonstrated

- Relational database design
- Large-scale synthetic data generation
- SQL query optimization
- B-tree indexing
- Sequential and parallel sequential scans
- Index scans
- Query execution plan analysis
- PostgreSQL planner statistics
- Database buffer analysis
- Performance benchmarking
- Reproducible technical documentation

## Indexing Trade-offs

Indexes can significantly improve selective read operations, but they also introduce engineering trade-offs.

### Advantages

- Faster selective queries
- Reduced unnecessary table scanning
- Fewer buffer accesses for suitable queries
- Improved lookup efficiency

### Disadvantages

- Additional storage requirements
- Index maintenance overhead
- Additional costs during INSERT, UPDATE and DELETE operations

Indexes should be selected based on query patterns and workload requirements rather than created on every column.

## Benchmark Limitations

- Results were measured on a local PostgreSQL environment.
- The experiment uses synthetic employee data.
- The recorded results represent one execution before and one execution after indexing.
- Cache conditions, hardware and concurrent workloads can influence execution times.
- Performance improvement applies to this specific selective lookup.
- Planning time is reported separately from execution time.

## Future Improvements

- Repeat benchmark measurements and compare median execution times.
- Compare performance across different dataset sizes.
- Evaluate index storage requirements.
- Measure index maintenance overhead during write operations.
- Compare single-column and composite indexes.
- Evaluate queries with different selectivity levels.

## Conclusion

This project demonstrates the practical impact of database indexing and query execution plan analysis on a one-million-row PostgreSQL dataset.

By implementing a B-tree index, the measured execution time decreased from 71.060 ms to 0.085 ms, achieving a 99.88% reduction for the tested query.

The experiment highlights the importance of understanding database access patterns, measuring performance and selecting appropriate optimization strategies in data engineering.

## Author

**Manan Modi**

Data Engineering Portfolio Project

GitHub: [mrmodi](https://github.com/mrmodi)

Repository: [data-engineering-practice](https://github.com/mrmodi/data-engineering-practice)