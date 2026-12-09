-- BUSINESS QUERIES

-- Revenue by region at the time of sale
SELECT
  c.region,
  SUM(f.sales_amount) AS revenue
FROM fact_sales f
JOIN dim_customer c ON c.customer_key = f.customer_key
GROUP BY c.region
ORDER BY c.region;

-- Top products by month
WITH monthly AS (
  SELECT
    d.year,
    d.month,
    d.month_name,
    p.product_name,
    SUM(f.sales_amount) AS revenue,
    RANK() OVER (PARTITION BY d.year, d.month
                 ORDER BY SUM(f.sales_amount) DESC) AS rnk
  FROM fact_sales f
  JOIN dim_date d    ON d.date_key    = f.date_key
  JOIN dim_product p ON p.product_key = f.product_key
  GROUP BY d.year, d.month, d.month_name, p.product_name
)
SELECT year, month_name, product_name, revenue, rnk
FROM monthly
WHERE rnk <= 2
ORDER BY year, month, rnk;


-- Repeat-customer rate
WITH orders_per_customer AS (
  SELECT
    c.customer_id,                              -- business key, NOT customer_key
    COUNT(DISTINCT f.order_id) AS orders
  FROM fact_sales f
  JOIN dim_customer c ON c.customer_key = f.customer_key
  GROUP BY c.customer_id
)
SELECT
  SUM(CASE WHEN orders >= 2 THEN 1 ELSE 0 END)                          AS repeat_customers,
  COUNT(*)                                                              AS total_customers,
  ROUND(100.0 * SUM(CASE WHEN orders >= 2 THEN 1 ELSE 0 END) / COUNT(*), 1) AS repeat_rate_pct
FROM orders_per_customer;



-- JOINS

SELECT
  (SELECT COUNT(*) FROM fact_sales) AS fact_rows,
  (SELECT COUNT(*)
   FROM fact_sales f
   JOIN dim_date d     ON d.date_key     = f.date_key
   JOIN dim_product p  ON p.product_key  = f.product_key
   JOIN dim_store s    ON s.store_key    = f.store_key
   JOIN dim_customer c ON c.customer_key = f.customer_key) AS joined_rows;