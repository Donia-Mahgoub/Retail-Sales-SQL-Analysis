/* ============================================================
   Retail Sales Analysis - SQL Server (T-SQL)
   Tool    : SQL Server Express + SQL Server Management Studio (SSMS)
   Dataset : retail_sales.csv (2,000 raw rows, 1,997 after cleaning)
   Period  : 2022-01-01 to 2023-12-31
   ============================================================ */


/* ------------------------------------------------------------
   1. DATABASE SETUP
   Run CREATE DATABASE once. Then import the CSV using:
   SSMS > right-click the database > Tasks > Import Flat File
   - Table name: retail_sales
   - Allow NULLs on all columns except transactions_id
   - Fix the column name "quantiy" -> "quantity"
   ------------------------------------------------------------ */

CREATE DATABASE Retail_Sales_Analysis;
GO

USE Retail_Sales_Analysis;
GO

-- Preview the data
SELECT TOP 10 * FROM retail_sales;

-- Check column data types
SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'retail_sales';


/* ------------------------------------------------------------
   2. DATA CLEANING
   ------------------------------------------------------------ */

-- 2.1 Number of records before cleaning
SELECT COUNT(*) AS total_records_before FROM retail_sales;

-- 2.2 Records with NULL values
SELECT * FROM retail_sales
WHERE
    transactions_id IS NULL
    OR sale_date IS NULL
    OR sale_time IS NULL
    OR customer_id IS NULL
    OR gender IS NULL
    OR age IS NULL
    OR category IS NULL
    OR quantity IS NULL
    OR price_per_unit IS NULL
    OR cogs IS NULL
    OR total_sale IS NULL;

-- 2.3 Delete records with NULL values
DELETE FROM retail_sales
WHERE
    transactions_id IS NULL
    OR sale_date IS NULL
    OR sale_time IS NULL
    OR customer_id IS NULL
    OR gender IS NULL
    OR age IS NULL
    OR category IS NULL
    OR quantity IS NULL
    OR price_per_unit IS NULL
    OR cogs IS NULL
    OR total_sale IS NULL;

-- 2.4 Check for duplicate transactions (returns no rows = no duplicates)
SELECT transactions_id, COUNT(*) AS cnt
FROM retail_sales
GROUP BY transactions_id
HAVING COUNT(*) > 1;

-- 2.5 Number of records after cleaning
SELECT COUNT(*) AS total_records_after FROM retail_sales;


/* ------------------------------------------------------------
   3. DATA EXPLORATION
   ------------------------------------------------------------ */

-- How many sales (transactions) do we have?
SELECT COUNT(*) AS total_sales FROM retail_sales;

-- How many unique customers do we have?
SELECT COUNT(DISTINCT customer_id) AS unique_customers FROM retail_sales;

-- Which categories do we have?
SELECT DISTINCT category FROM retail_sales;


/* ------------------------------------------------------------
   4. BUSINESS QUESTIONS
   ------------------------------------------------------------ */

-- Q1: All sales made on 2022-11-05
SELECT *
FROM retail_sales
WHERE sale_date = '2022-11-05';


-- Q2: Transactions where category = 'Clothing' and quantity >= 4 in Nov-2022
SELECT *
FROM retail_sales
WHERE category = 'Clothing'
  AND FORMAT(sale_date, 'yyyy-MM') = '2022-11'
  AND quantity >= 4;


-- Q3: Total sales and number of orders for each category
SELECT
    category,
    SUM(total_sale) AS net_sale,
    COUNT(*)        AS total_orders
FROM retail_sales
GROUP BY category;


-- Q4: Average age of customers who purchased from the 'Beauty' category
SELECT
    ROUND(AVG(CAST(age AS FLOAT)), 2) AS avg_age
FROM retail_sales
WHERE category = 'Beauty';


-- Q5: Transactions where total_sale > 1000
SELECT *
FROM retail_sales
WHERE total_sale > 1000;


-- Q6: Number of transactions made by each gender in each category
SELECT
    category,
    gender,
    COUNT(*) AS total_trans
FROM retail_sales
GROUP BY category, gender
ORDER BY category;


-- Q7: Average sale for each month, and the best-selling month in each year
SELECT
    [year],
    [month],
    avg_sale
FROM
(
    SELECT
        YEAR(sale_date)  AS [year],
        MONTH(sale_date) AS [month],
        AVG(total_sale)  AS avg_sale,
        RANK() OVER (PARTITION BY YEAR(sale_date)
                     ORDER BY AVG(total_sale) DESC) AS rnk
    FROM retail_sales
    GROUP BY YEAR(sale_date), MONTH(sale_date)
) AS t1
WHERE rnk = 1;


-- Q8: Top 5 customers based on highest total sales
SELECT TOP 5
    customer_id,
    SUM(total_sale) AS total_sales
FROM retail_sales
GROUP BY customer_id
ORDER BY total_sales DESC;


-- Q9: Number of unique customers who purchased from each category
SELECT
    category,
    COUNT(DISTINCT customer_id) AS cnt_unique_cs
FROM retail_sales
GROUP BY category;


-- Q10: Number of orders in each shift (Morning < 12, Afternoon 12-16, Evening 17 and later)
-- Note: the original tutorial used 12-17 for Afternoon. I moved hour 17 to Evening because
-- the hourly breakdown (Q16) shows hour 17 is as busy as the evening hours.
WITH hourly_sale AS
(
    SELECT *,
        CASE
            WHEN DATEPART(HOUR, sale_time) < 12 THEN 'Morning'
            WHEN DATEPART(HOUR, sale_time) BETWEEN 12 AND 16 THEN 'Afternoon'
            ELSE 'Evening'
        END AS shift
    FROM retail_sales
)
SELECT
    shift,
    COUNT(*) AS total_orders
FROM hourly_sale
GROUP BY shift;


/* ------------------------------------------------------------
   5. ADDITIONAL ANALYSIS (my own questions)
   ------------------------------------------------------------ */

-- Q11: Total profit and profit margin by category
-- (CTE: revenue and profit are calculated once, then reused through their aliases)
WITH category_totals AS
(
    SELECT
        category,
        SUM(total_sale)                   AS revenue,
        SUM(total_sale - cogs * quantity) AS profit
    FROM retail_sales
    GROUP BY category
)
SELECT
    category,
    revenue,
    profit,
    ROUND(profit * 100.0 / revenue, 2) AS profit_margin_pct
FROM category_totals
ORDER BY profit DESC;


-- Q12: Sales by age group
-- (CTE: the CASE expression is written once, then used in GROUP BY via its alias)
WITH age_groups AS
(
    SELECT *,
        CASE
            WHEN age < 25 THEN 'Under 25'
            WHEN age BETWEEN 25 AND 34 THEN '25-34'
            WHEN age BETWEEN 35 AND 49 THEN '35-49'
            ELSE '50+'
        END AS age_group
    FROM retail_sales
)
SELECT
    age_group,
    COUNT(*)        AS total_orders,
    SUM(total_sale) AS total_revenue
FROM age_groups
GROUP BY age_group
ORDER BY total_revenue DESC;


-- Q13: Orders and revenue by shift (Morning < 12, Afternoon 12-16, Evening 17 and later)
WITH shifts AS
(
    SELECT *,
        CASE
            WHEN DATEPART(HOUR, sale_time) < 12 THEN 'Morning'
            WHEN DATEPART(HOUR, sale_time) BETWEEN 12 AND 16 THEN 'Afternoon'
            ELSE 'Evening'
        END AS shift
    FROM retail_sales
)
SELECT
    shift,
    COUNT(*)        AS total_orders,
    SUM(total_sale) AS total_revenue
FROM shifts
GROUP BY shift
ORDER BY total_revenue DESC;

-- Q14: What is the date range of the data (first and last sale date)?
SELECT MIN(sale_date) AS first_date, MAX(sale_date) AS last_date
FROM retail_sales;


-- Q15: How many transactions have a total_sale greater than 1000?
SELECT COUNT(*) AS high_value_sales
FROM retail_sales
WHERE total_sale > 1000;


-- Q16: Orders and revenue by hour of the day
-- (checks the sales hours and supports the shift boundaries)
WITH hourly AS
(
    SELECT *,
        DATEPART(HOUR, sale_time) AS sale_hour
    FROM retail_sales
)
SELECT
    sale_hour,
    COUNT(*)        AS total_orders,
    SUM(total_sale) AS total_revenue
FROM hourly
GROUP BY sale_hour
ORDER BY sale_hour;


-- Q17: Revenue per hour and average order value by shift
-- (shifts have different lengths, so total revenue alone is not a fair comparison)
WITH shifts AS
(
    SELECT *,
        CASE
            WHEN DATEPART(HOUR, sale_time) < 12 THEN 'Morning'
            WHEN DATEPART(HOUR, sale_time) BETWEEN 12 AND 16 THEN 'Afternoon'
            ELSE 'Evening'
        END AS shift
    FROM retail_sales
),
shift_totals AS
(
    SELECT
        shift,
        COUNT(*)                              AS total_orders,
        SUM(total_sale)                       AS total_revenue,
        COUNT(DISTINCT DATEPART(HOUR, sale_time)) AS active_hours
    FROM shifts
    GROUP BY shift
)
SELECT
    shift,
    total_orders,
    total_revenue,
    active_hours,
    ROUND(total_revenue * 1.0 / active_hours, 2) AS revenue_per_hour,
    ROUND(total_revenue * 1.0 / total_orders, 2) AS avg_order_value
FROM shift_totals
ORDER BY revenue_per_hour DESC;
