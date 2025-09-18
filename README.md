# Health Data Aggregation & Analytics Assignment

## Setup Instructions
1. Create database `health` in pgAdmin.
2. Run `schema.sql` in pgAdmin Query Tool.
3. Update `seed.py` with your PostgreSQL credentials and run `python seed.py`.
4. Run `rollup_15m.sql` and `rollup_30m.sql` in Query Tool.
5. Bonus: Run `materialized_view.sql`.
6. Export CSVs via Query Tool (run queries and export results).

## Assumptions
- Data for 2025-09-12.
- ~20% missing data.
- Local PostgreSQL credentials: Adjust in `seed.py`.

## Design Decisions
- Python for data gen: Easy randomness.
- Indexes for query perf.
- generate_series for 30-min gaps.