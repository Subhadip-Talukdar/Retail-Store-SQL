-- 02_clean.sql
DROP TABLE IF EXISTS prod_cat_info;
CREATE TABLE prod_cat_info AS
SELECT DISTINCT
    CAST(prod_cat_code AS UNSIGNED) AS prod_cat_code,
    TRIM(prod_cat) AS prod_cat,
    CAST(prod_sub_cat_code AS UNSIGNED) AS prod_sub_cat_code,
    TRIM(prod_subcat) AS prod_subcat
FROM prod_cat_info_stg;

ALTER TABLE prod_cat_info 
ADD PRIMARY KEY (prod_cat_code, prod_sub_cat_code);

DROP TABLE IF EXISTS customer;
CREATE TABLE customer AS
SELECT DISTINCT
    CAST(customer_Id AS UNSIGNED) AS customer_id,
    STR_TO_DATE(REPLACE(TRIM(DOB), '/', '-'), '%d-%m-%Y') AS dob,
    NULLIF(TRIM(Gender), '') AS gender,
    CAST(NULLIF(TRIM(city_code), '') AS UNSIGNED) AS city_code
FROM customer_stg;

ALTER TABLE customer 
ADD PRIMARY KEY (customer_id);

DROP TABLE IF EXISTS transactions;
CREATE TABLE transactions AS
SELECT DISTINCT
    CAST(transaction_id AS UNSIGNED) AS transaction_id,
    CAST(cust_id AS UNSIGNED) AS cust_id,
    STR_TO_DATE(REPLACE(TRIM(tran_date), '/', '-'), '%d-%m-%Y') AS tran_date,
    CAST(prod_subcat_code AS UNSIGNED) AS prod_subcat_code,
    CAST(prod_cat_code AS UNSIGNED) AS prod_cat_code,
    CAST(Qty AS SIGNED) AS qty,
    CAST(Rate AS DECIMAL(10, 2)) AS rate,
    CAST(Tax AS DECIMAL(10, 3)) AS tax,
    CAST(total_amt AS DECIMAL(10, 3)) AS total_amt,
    TRIM(Store_type) AS store_type,
    CASE WHEN CAST(Qty AS SIGNED) < 0 THEN 1 ELSE 0 END AS is_return
FROM transactions_stg;

ALTER TABLE transactions 
ADD CONSTRAINT fk_transactions_customer 
FOREIGN KEY (cust_id) REFERENCES customer(customer_id);

CREATE INDEX idx_tran_cust ON transactions(cust_id);
CREATE INDEX idx_tran_date ON transactions(tran_date);
CREATE INDEX idx_tran_prod ON transactions(prod_cat_code, prod_subcat_code);

SELECT 'customer' AS table_name, COUNT(*) AS row_count FROM customer
UNION ALL
SELECT 'prod_cat_info', COUNT(*) FROM prod_cat_info
UNION ALL
SELECT 'transactions', COUNT(*) FROM transactions;

-- Customer - 5647 Rows
-- Transactions - 23040 Rows - 13 Rows Deleted
-- Prod_cat_info - 23 Rows

-- Cleaning Checks
-- CHECK 1: Date Formats & Date Range
-- Expected: Min = 2011-01-25, Max = 2014-02-28
SELECT 
    MIN(tran_date) AS min_tran_date,
    MAX(tran_date) AS max_tran_date
FROM transactions;

-- CHECK 2: Duplicates
-- Expected: 23,053 raw rows minus 13 duplicates = 23,040 clean rows
SELECT 
    (SELECT COUNT(*) FROM transactions_stg) AS raw_row_count,
    (SELECT COUNT(*) FROM transactions) AS clean_row_count,
    (SELECT COUNT(*) FROM transactions_stg) - (SELECT COUNT(*) FROM transactions) AS duplicates_removed;
    
-- CHECK 3: Returns & Transaction ID Reuse
-- Expected: 2177 returns on raw after cleaning 2164, 2175 transaction_ids appearing twice (sale + return)
SELECT 
    COUNT(*) AS total_returns
FROM transactions
WHERE CAST(Qty AS SIGNED) < 0;

SELECT COUNT(*) AS transaction_ids_appearing_twice
FROM (
    SELECT transaction_id
    FROM transactions
    GROUP BY transaction_id
    HAVING 
        SUM(CASE WHEN CAST(Qty AS SIGNED) > 0 THEN 1 ELSE 0 END) > 0
        AND SUM(CASE WHEN CAST(Qty AS SIGNED) < 0 THEN 1 ELSE 0 END) > 0
) t;

-- CHECK 4: Tax Integrity Rule
-- Expected: tax = 10.5% * ABS(qty * rate) across all rows (Expected: 0 invalid rows)
SELECT COUNT(*) AS tax_integrity_failures
FROM transactions
WHERE ABS(tax - (0.105 * ABS(qty * rate))) > 0.01;

-- CHECK 5: Nulls in Customer
-- Expected: Gender NULL = 2, city_code NULL = 2
SELECT 
    SUM(gender IS NULL) AS null_genders,
    SUM(city_code IS NULL) AS null_city_codes
FROM customer;

-- CHECK 6: Two-Column Join Check
-- Expected: Exactly 23,040 rows
SELECT 
    COUNT(*) AS total_joined_rows,
    SUM(p.prod_cat_code IS NULL) AS unmapped_rows
FROM transactions t
JOIN prod_cat_info p 
    ON t.prod_cat_code = p.prod_cat_code 
   AND t.prod_subcat_code = p.prod_sub_cat_code;