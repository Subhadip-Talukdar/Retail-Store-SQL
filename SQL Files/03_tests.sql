-- 03_tests.sql
-- Row count
-- Expected: 23,040 rows 
SELECT COUNT(*) AS actual_val,
    23040 AS expected_val 
FROM transactions;

-- Orphan Customers 
-- Expected: 0 rows 
SELECT 
    COUNT(*) AS actual_val,
    0 AS expected_val
FROM transactions t
LEFT JOIN customer c ON t.cust_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Test 3: Orphan Products
-- Expected: 0 unmapped rows 
SELECT 
    COUNT(*) AS actual_val,
    0 AS expected_val
FROM transactions t
LEFT JOIN prod_cat_info p 
    ON t.prod_cat_code = p.prod_cat_code 
   AND t.prod_subcat_code = p.prod_sub_cat_code
WHERE p.prod_cat_code IS NULL;

-- Test 4: Tax Calculation Integrity Check
-- Criteria: tax = 10.5% * ABS(qty * rate)
-- Expected: 0 violations
SELECT 
    COUNT(*) AS actual_val,
    0 AS expected_val
FROM transactions
WHERE ABS(tax - (0.105 * ABS(qty * rate))) > 0.01;

-- Test 5: Total Amount Calculation Integrity Check
-- Criteria: ABS(total_amt) = ABS(qty * rate) + tax
-- Expected: 0 violations
SELECT 
    COUNT(*) AS actual_val,
    0 AS expected_val
FROM transactions
WHERE ABS(ABS(total_amt) - (ABS(qty * rate) + tax)) > 0.01;

-- Orphan Returns Check
-- Criteria: Identify return transactions without an existing sale row ID
-- Expected: Exactly 2 orphan returns 
SELECT 
    COUNT(*) AS actual_val,
    2 AS expected_val
FROM transactions r
WHERE r.is_return = 1
  AND NOT EXISTS (
      SELECT 1 
      FROM transactions s 
      WHERE s.transaction_id = r.transaction_id 
        AND s.is_return = 0
  );
  
-- Revenue Reconciliation Check
-- Criteria: Gross Sales + Returns = Net Revenue
-- Expected: EQUAL
SELECT 
    ROUND(SUM(CASE WHEN is_return = 0 THEN total_amt ELSE 0 END), 2) AS gross_sales,
    ROUND(SUM(CASE WHEN is_return = 1 THEN total_amt ELSE 0 END), 2) AS return_amt,
    ROUND(SUM(total_amt), 2) AS net_revenue,
    CASE 
        WHEN (SUM(total_amt) = (
            SUM(CASE WHEN is_return = 0 THEN total_amt ELSE 0 END) + 
            SUM(CASE WHEN is_return = 1 THEN total_amt ELSE 0 END)
        ))
        THEN 'Equal' 
        ELSE 'Not Equal' 
    END AS status
FROM transactions;