-- ============================================================
-- Data Cleaning with SQL (practice / portfolio project)
-- Author: Nabila Iftikhar | Tools: MySQL (XAMPP)
-- Sample data only -- errors added on purpose for learning.
-- Import messy_customers.csv into customers_raw, OR run the
-- sample INSERTs below.
-- ============================================================

CREATE DATABASE IF NOT EXISTS data_cleaning_demo;
USE data_cleaning_demo;

-- Raw table: everything as text, exactly as imported
DROP TABLE IF EXISTS customers_raw;
CREATE TABLE customers_raw (
    customer_id   INT,
    full_name     VARCHAR(100),
    email         VARCHAR(100),
    phone         VARCHAR(30),
    city          VARCHAR(50),
    signup_date   VARCHAR(30),
    total_orders  VARCHAR(10),
    order_amount  VARCHAR(20)
);

-- Sample messy rows (same as messy_customers.csv)
INSERT INTO customers_raw VALUES
(1,  ' Ayesha Khan ',  'ayesha.khan@example.com', '0300-1111111', 'lahore',    '2025-01-15', '5',  '12500'),
(2,  'Ali Raza',       'ali.raza@example.com',    '0300-2222222', 'LAHORE',    '15/01/2025', '3',  '8400'),
(3,  'Fatima Noor',    'fatima.noor@example.com', '',             'Karachi ',  'Jan 20, 2025','7', '21900'),
(4,  'Usman Tariq',    'N/A',                     '0300-4444444', 'Islamabad', '2025-02-02', '2',  '5600'),
(5,  'Zainab Ahmed',   'zainab.ahmed@example.com','0300-5555555', 'lahore',    '02/02/2025', '9',  '31250'),
(6,  'Hassan Ali',     'hassan.ali@example.com',  '0300-6666666', 'Faisalabad','Feb 10, 2025','4', '9800'),
(7,  'Ayesha Khan',    'ayesha.khan@example.com', '0300-1111111', 'Lahore',    '2025-01-15', '5',  '12500'),
(8,  '  Maryam Aslam', 'maryam.aslam@example.com','0300-7777777', 'karachi',   '2025-03-01', '6',  '17300'),
(9,  'Bilal Hussain',  'bilal.h@example.com',     'NULL',         'Multan',    '01/03/2025', '1',  '-1500'),
(10, 'Sana Iqbal',     'sana.iqbal@example.com',  '0300-9999999', 'LAHORE ',   'Mar 5, 2025','8',  '26400'),
(11, 'Ali Raza',       'ali.raza@example.com',    '0300-2222222', 'Lahore',    '15/01/2025', '3',  '8400'),
(12, 'Omar Farooq',    '',                        '0300-1212121', 'Rawalpindi','2025-03-12', '0',  '0');

-- ------------------------------------------------------------
-- STEP 1: Profile the raw data before changing anything
-- ------------------------------------------------------------
SELECT COUNT(*) AS total_rows FROM customers_raw;

SELECT
    SUM(email IS NULL OR TRIM(email) IN ('', 'N/A', 'NULL')) AS missing_email,
    SUM(phone IS NULL OR TRIM(phone) IN ('', 'N/A', 'NULL')) AS missing_phone,
    SUM(CAST(order_amount AS DECIMAL(12,2)) <= 0)            AS invalid_amounts
FROM customers_raw;

-- Duplicate emails
SELECT LOWER(TRIM(email)) AS email, COUNT(*) AS times_seen
FROM customers_raw
WHERE TRIM(email) NOT IN ('', 'N/A', 'NULL')
GROUP BY LOWER(TRIM(email))
HAVING COUNT(*) > 1;

-- ------------------------------------------------------------
-- STEP 2-6: Build the clean table
--  - trim spaces, standardise name/city casing
--  - empty / N/A / NULL  ->  real NULL
--  - parse 3 date formats into one DATE
--  - flag invalid amounts (do not silently delete)
--  - remove duplicates: keep earliest row per email
-- ------------------------------------------------------------
DROP TABLE IF EXISTS customers_clean;
CREATE TABLE customers_clean AS
SELECT
    customer_id,
    -- Title-case the trimmed name (simple approach for sample data)
    CONCAT(UPPER(LEFT(TRIM(full_name), 1)),
           LOWER(SUBSTRING(TRIM(full_name), 2)))              AS full_name,
    CASE WHEN TRIM(email) IN ('', 'N/A', 'NULL') THEN NULL
         ELSE LOWER(TRIM(email)) END                          AS email,
    CASE WHEN TRIM(phone) IN ('', 'N/A', 'NULL') THEN NULL
         ELSE TRIM(phone) END                                 AS phone,
    CONCAT(UPPER(LEFT(TRIM(city), 1)),
           LOWER(SUBSTRING(TRIM(city), 2)))                   AS city,
    CASE
        WHEN signup_date LIKE '____-__-__'
            THEN STR_TO_DATE(signup_date, '%Y-%m-%d')
        WHEN signup_date LIKE '__/__/____'
            THEN STR_TO_DATE(signup_date, '%d/%m/%Y')
        ELSE STR_TO_DATE(signup_date, '%b %d, %Y')
    END                                                       AS signup_date,
    CAST(total_orders AS UNSIGNED)                            AS total_orders,
    CAST(order_amount AS DECIMAL(12,2))                       AS order_amount,
    CASE WHEN CAST(order_amount AS DECIMAL(12,2)) <= 0
         THEN 'CHECK: invalid amount' ELSE 'OK' END           AS amount_flag
FROM (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY CASE WHEN TRIM(email) IN ('', 'N/A', 'NULL')
                                 THEN CONCAT('no-email-', customer_id)
                                 ELSE LOWER(TRIM(email)) END
               ORDER BY customer_id
           ) AS rn
    FROM customers_raw
) deduped
WHERE rn = 1;

-- ------------------------------------------------------------
-- STEP 7: Verify -- before/after counts and final data
-- ------------------------------------------------------------
SELECT (SELECT COUNT(*) FROM customers_raw)   AS raw_rows,
       (SELECT COUNT(*) FROM customers_clean) AS clean_rows;

SELECT * FROM customers_clean ORDER BY customer_id;

-- Quick analysis on clean data: customers and revenue per city
SELECT city,
       COUNT(*)            AS customers,
       SUM(total_orders)   AS total_orders,
       SUM(order_amount)   AS total_revenue
FROM customers_clean
WHERE amount_flag = 'OK'
GROUP BY city
ORDER BY total_revenue DESC;
