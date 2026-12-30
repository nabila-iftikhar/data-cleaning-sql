# Customer Data Quality & Governance System

A customer data governance system in MySQL — profiling a messy dataset, removing duplicates, fixing missing values, standardising inconsistent formats and flagging records that fail validation, so analysis runs on trusted data.

> Practice / portfolio project. `messy_customers.csv` is sample data created for learning, with errors added on purpose.

## Problem
Real data is rarely analysis-ready. This sample customer file contains the classic problems:
- Duplicate customer rows
- Missing emails and phone numbers (empty / `NULL` / `N/A`)
- Inconsistent city names (`lahore`, `LAHORE`, `Lahore ` with spaces)
- Mixed date formats (`2025-01-15`, `15/01/2025`, `Jan 15, 2025`)
- Negative or zero order amounts
- Extra spaces and different letter cases in names

Analysing this file as-is would give wrong totals and wrong counts. It must be cleaned first.

## Tools
- MySQL (via XAMPP / phpMyAdmin)
- SQL: `TRIM`, `LOWER`, `CASE`, `ROW_NUMBER()` window function, `STR_TO_DATE`, aggregate checks

## What the cleaning script shows (`cleaning_queries.sql`)
1. **Profile the data first** — row count, missing values per column, duplicate check
2. **Standardise text** — trim spaces, fix name/city casing
3. **Handle missing values** — convert `N/A`/empty to real `NULL`, report completeness
4. **Remove duplicates** — keep the earliest record per email using `ROW_NUMBER()`
5. **Standardise dates** — parse three date formats into one `DATE` column
6. **Validate amounts** — flag negative/zero order amounts instead of silently deleting
7. **Final clean table** — `customers_clean` ready for analysis, with a before/after row count

## How to run
1. Start MySQL in XAMPP.
2. Run the `CREATE TABLE` section in `cleaning_queries.sql`.
3. Import `messy_customers.csv` into the `customers_raw` table (phpMyAdmin → Import → CSV), or run the included sample `INSERT` statements.
4. Run the cleaning steps in order and check the report queries after each step.

## Key lesson
Never clean blindly: profile first, keep the raw table untouched, clean into a new table, and verify row counts before and after — so every change can be explained and repeated.

## Author
Nabila Iftikhar — Database & Data Analyst | Lab Instructor, Lahore, Pakistan

## Files in this repository

- [`messy_customers.csv`](https://github.com/nabila-iftikhar/data-cleaning-sql/blob/main/messy_customers.csv) — messy sample input (12 rows, errors on purpose)
- [`cleaned_customers.csv`](https://github.com/nabila-iftikhar/data-cleaning-sql/blob/main/cleaned_customers.csv) — cleaned output example (10 rows after de-duplication, standardised dates/cities, quality flags)
- [`cleaning_queries.sql`](https://github.com/nabila-iftikhar/data-cleaning-sql/blob/main/cleaning_queries.sql) — MySQL cleaning script
