# PostgreSQL Performance Optimization

A PostgreSQL indexing experiment demonstrating the impact of B-tree indexes on selective queries over one million synthetic employee records.

## Benchmark results

| Metric | Before indexing | After indexing |
|---|---:|---:|
| Dataset size | 1,000,000 | 1,000,000 |
| Execution time | 71.060 ms | 0.085 ms |
| Planning time | 0.264 ms | 1.918 ms |
| Shared buffer accesses during execution | 7,692 | 4 |
| Matching records | 1 | 1 |
| Execution plan | Parallel Sequential Scan | Index Scan |

- **Execution speedup:** 836x
- **Execution time reduction:** 99.88%
- **Execution buffer access reduction:** 99.95%

Results represent one recorded before-and-after experiment on a local PostgreSQL database.

## Objective

Evaluate how a B-tree index changes query execution plans, execution time and buffer activity when retrieving a single employee from a large relational dataset.

## Technologies

- PostgreSQL 18.7
- SQL
- B-tree indexing
- EXPLAIN ANALYZE
- PostgreSQL buffer analysis
- Synthetic data generation using GENERATE_SERIES

## Benchmark workflow

```mermaid
flowchart TD
    A[Create benchmark table] --> B[Generate one million records]
    B --> C[Analyze table statistics]
    C --> D[Measure unindexed query]
    D --> E[Create B-tree index]
    E --> F[Measure identical indexed query]
    F --> G[Compare execution plans and buffers]
```

## Repository structure

```text
postgresql-performance-optimization/
├── sql/
│   ├── 01_create_table.sql
│   ├── 02_generate_data.sql
│   ├── 03_before_index.sql
│   ├── 04_create_index.sql
│   └── 05_after_index.sql
├── reports/
│   └── benchmark_results.md
├── .gitignore
└── README.md
```

## Reproduce the experiment

### Prerequisites

- PostgreSQL installed and running
- PostgreSQL command-line tools available
- Permission to create a dedicated local database

Clone the repository:

```bash
git clone https://github.com/mrmodi/postgresql-performance-optimization.git
cd postgresql-performance-optimization
```

Create a new benchmark database:

```bash
createdb -U postgres postgresql_index_benchmark
```

If the database already exists, choose another unused database name. Do not run the benchmark against an existing application database.

Connect to the new database:

```bash
psql -U postgres -d postgresql_index_benchmark -v ON_ERROR_STOP=1
```

Execute the scripts in order from the repository root:

```text
\i sql/01_create_table.sql
\i sql/02_generate_data.sql
\i sql/03_before_index.sql
\i sql/04_create_index.sql
\i sql/05_after_index.sql
```

Verify the dataset:

```sql
SELECT COUNT(*) FROM employees_test;
```

Expected result: 1,000,000 records.

Run the data generation script only once per fresh benchmark table.

## Engineering considerations

- The benchmark table deliberately omits a primary key to prevent automatic index creation before the baseline measurement.
- Both benchmark stages use the same equality lookup.
- Table statistics are refreshed before benchmarking.
- Execution timing is evaluated separately from planning timing.
- Indexes improve selective lookups but require storage and maintenance resources.

## Detailed benchmark report

[View recorded execution plans and benchmark report](reports/benchmark_results.md)

## Limitations

The measurements represent a single before-and-after experiment using synthetic data. Hardware, database configuration, caching and concurrent workloads can affect execution times.

Index creation time, index storage and write overhead were not measured. These results should not be interpreted as a universal PostgreSQL performance guarantee.

## Author

Manan Modi

[GitHub](https://github.com/mrmodi)