-- 04_analysis.sql
-- Rows in each table; number of return transactions
SELECT 'customer' AS table_name, COUNT(*) AS row_count FROM customer
UNION ALL
SELECT 'prod_cat_info', COUNT(*) FROM prod_cat_info
UNION ALL
SELECT 'transactions', COUNT(*) FROM transactions
UNION ALL
SELECT 'return_transactions', COUNT(*) FROM transactions WHERE is_return = 1;
/*
	Customer - 5647 Rows
	Transactions - 23040 Rows
	Prod_cat_info - 23 Rows
	Return_transactions - 2164 Rows
*/

-- Time range covered in days, months and years
SELECT 
    MIN(tran_date) AS start_date,
    MAX(tran_date) AS end_date,
    DATEDIFF(MAX(tran_date), MIN(tran_date)) AS total_days,
    ROUND(DATEDIFF(MAX(tran_date), MIN(tran_date)) / 30.4375, 1) AS total_months,
    ROUND(DATEDIFF(MAX(tran_date), MIN(tran_date)) / 365.25, 2) AS total_years
FROM transactions;
/*
	start_date		end_date		total_days		total_months	total_years
	2011-01-25		2014-02-28		1130			37.1			3.09
*/

-- Which category does "DIY" belong to?
SELECT prod_cat, prod_subcat 
FROM prod_cat_info 
WHERE prod_subcat = 'DIY';
 /*
	prod_cat		prod_subcat
	Books			DIY
*/

-- Most used channel (Store_type)
SELECT 
    store_type, 
    COUNT(*) AS total_transactions,
    ROUND(SUM(total_amt), 2) AS net_revenue
FROM transactions
GROUP BY store_type
ORDER BY total_transactions DESC
LIMIT 1;
/*	
	store_type		total_transactions		net_revenue
	e-Shop			9304					19842623.13
*/

-- Male vs female customer count city with the most customers
SELECT 
    COALESCE(gender, 'Unknown') AS gender, 
    COUNT(*) AS customer_count
FROM customer
GROUP BY gender;
/*
 gender		customer_count
 F			2753
 M			2892
 Unknown	2
*/

-- city with the most customers
SELECT 
    city_code, 
    COUNT(*) AS customer_count
FROM customer
GROUP BY city_code
ORDER BY customer_count DESC
LIMIT 1;
/* 
	city_code	customer_count
	3			595
*/

-- 6. Subcategories under Books
SELECT prod_subcat 
FROM prod_cat_info 
WHERE prod_cat = 'Books';
/*
	prod_subcat
    Comics
	DIY
	Fiction
	Non-Fiction
	Children
	Academic
*/

--  maximum quantity ever ordered
SELECT MAX(qty) AS max_quantity_ordered 
FROM transactions;
/*
	max_quantity_ordered
	5
*/

-- Net revenue from Electronics + Books
SELECT 
    ROUND(SUM(t.total_amt), 2) AS net_revenue
FROM transactions t
JOIN prod_cat_info p 
    ON t.prod_cat_code = p.prod_cat_code 
   AND t.prod_subcat_code = p.prod_sub_cat_code
WHERE p.prod_cat IN ('Electronics', 'Books');
/*
	net_revenue
	23563298.46
*/

-- Customers with more than 10 (non-return) transactions
SELECT 
    cust_id, 
    COUNT(*) AS purchase_count
FROM transactions
WHERE is_return = 0
GROUP BY cust_id
HAVING COUNT(*) > 10;
/*	
    cust_id		purchase_count
	266794		11
	270535		11
	270803		11
	272741		11
	273014		11
	274227		11
*/

-- Electronics + Clothing revenue at Flagship stores
SELECT 
    ROUND(SUM(t.total_amt), 2) AS net_revenue
FROM transactions t
JOIN prod_cat_info p 
    ON t.prod_cat_code = p.prod_cat_code 
   AND t.prod_subcat_code = p.prod_sub_cat_code
WHERE t.store_type = 'Flagship store'
  AND p.prod_cat IN ('Electronics', 'Clothing');
/*
 	net_revenue
	3409559.27 
*/

  -- Revenue from male customers in Electronics, by subcategory
  SELECT 
    p.prod_subcat,
    ROUND(SUM(t.total_amt), 2) AS male_net_revenue
FROM transactions t
JOIN customer c 
    ON t.cust_id = c.customer_id
JOIN prod_cat_info p 
    ON t.prod_cat_code = p.prod_cat_code 
   AND t.prod_subcat_code = p.prod_sub_cat_code
WHERE c.gender = 'M' 
  AND p.prod_cat = 'Electronics'
GROUP BY p.prod_subcat
ORDER BY male_net_revenue DESC;
/*
	prod_subcat			male_net_revenue
	Mobiles				1197531.60
	Cameras				1172702.25
	Audio and video		1138983.17
	Personal Appliances	1110717.27
	Computers			1091417.34
*/

-- Store type with the highest sales value and quantity
SELECT 
    store_type,
    ROUND(SUM(total_amt), 2) AS net_sales_amt,
    SUM(qty) AS net_quantity
FROM transactions
GROUP BY store_type
ORDER BY net_sales_amt DESC, net_quantity DESC
LIMIT 1;
/*
	store_type		net_sales_amt		net_quantity
	e-Shop			19842623.13			22790
*/