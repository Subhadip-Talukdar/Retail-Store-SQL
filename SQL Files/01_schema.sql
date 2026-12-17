-- 01_schema.sql
CREATE DATABASE IF NOT EXISTS retail_analytics;
USE retail_analytics;

-- 1. Staging table for Customer.csv
DROP TABLE IF EXISTS customer_stg;
CREATE TABLE customer_stg (
    customer_id VARCHAR(50),
    dob VARCHAR(50),
    gender VARCHAR(10),
    city_code VARCHAR(50)
);

-- 2. Staging table for Transactions.csv
DROP TABLE IF EXISTS transactions_stg;
CREATE TABLE transactions_stg (
    transaction_id VARCHAR(50),
    cust_id VARCHAR(50),
    tran_date VARCHAR(50),
    prod_subcat_code VARCHAR(50),
    prod_cat_code VARCHAR(50),
    qty VARCHAR(50),
    rate VARCHAR(50),
    tax VARCHAR(50),
    total_amt VARCHAR(50),
    store_type VARCHAR(50)
);

-- 3. Staging table for prod_cat_info.csv
DROP TABLE IF EXISTS prod_cat_info_stg;
CREATE TABLE prod_cat_info_stg (
    prod_cat_code VARCHAR(50),
    prod_cat VARCHAR(100),
    prod_sub_cat_code VARCHAR(50),
    prod_subcat VARCHAR(100)
);

-- 4. LOAD DATA LOCAL INFILE
LOAD DATA LOCAL INFILE "C:/Users/ASUS/Downloads/DataAnalyticsProjrectIdeas-main/06_Retail_Store_SQL/data/Customer.csv"
INTO TABLE customer_stg
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'C:/Users/ASUS/Downloads/DataAnalyticsProjrectIdeas-main/06_Retail_Store_SQL/data/Transactions.csv'
INTO TABLE transactions_stg
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'C:/Users/ASUS/Downloads/DataAnalyticsProjrectIdeas-main/06_Retail_Store_SQL/data/prod_cat_info.csv'
INTO TABLE prod_cat_info_stg
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT 'customer_stg' AS table_name, COUNT(*) AS total_rows FROM customer_stg
UNION ALL
SELECT 'transactions_stg', COUNT(*) FROM transactions_stg                          
UNION ALL
SELECT 'prod_cat_info_stg', COUNT(*) FROM prod_cat_info_stg;

-- Customer_stg - 5647 Rows
-- Transactions_stg - 23053 Rows
-- Prod_cat_info_stg - 23 Rows