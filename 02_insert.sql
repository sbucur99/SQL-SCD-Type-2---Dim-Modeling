
-- Generating dates to insert with recursive CTE
-- Generates 90 rows, 3 months worth of dates (jan - end of march)
INSERT INTO dim_date (date_key, full_date, year, month, month_name)
WITH RECURSIVE dates AS (
  SELECT DATE('2026-01-01') AS d
  UNION ALL
  SELECT d + INTERVAL 1 DAY FROM dates WHERE d < '2026-03-31'
)
SELECT CAST(DATE_FORMAT(d, '%Y%m%d') AS UNSIGNED),   -- 20260101
       d, YEAR(d), MONTH(d), MONTHNAME(d)
FROM dates;


INSERT INTO dim_product (product_id, product_name, category) VALUES
  ('P100', 'Laptop',     'Electronics'),
  ('P200', 'Headphones', 'Electronics'),
  ('P300', 'Desk Chair', 'Furniture'),
  ('P400', 'Coffee Mug', 'Kitchen');

INSERT INTO dim_store (store_id, store_name, region) VALUES
  ('S1', 'Raleigh Store', 'East'),
  ('S2', 'Denver Store',  'West');


INSERT INTO dim_customer
  (customer_id, customer_name, city, region, valid_from, valid_to, is_current)
VALUES
  ('C1', 'Ana Lopez',  'Raleigh', 'East', '2025-01-01', '9999-12-31', TRUE),
  ('C2', 'Ben Carter', 'Denver',  'West', '2025-01-01', '9999-12-31', TRUE),
  ('C3', 'Cara Diaz',  'Durham',  'East', '2025-01-01', '9999-12-31', TRUE);

-- test
SELECT COUNT(*) FROM dim_date;      -- 90 (Jan 1 – Mar 31)
SELECT * FROM dim_product;          -- product_key 1–4
SELECT * FROM dim_store;            -- store_key 1–2
SELECT * FROM dim_customer;         -- customer_key 1–3, all is_current = 1





-- SCD 2 EXAMPLE: Ana (C1) moves from Raleigh (East) to Denver (West) on 2026-03-01.

-- 1. Close the old version

UPDATE dim_customer
SET valid_to = '2026-02-28', is_current = FALSE
WHERE customer_id = 'C1' AND is_current = TRUE;

-- 2. Insert the new version (gets a new customer_key automatically)
INSERT INTO dim_customer
  (customer_id, customer_name, city, region, valid_from, valid_to, is_current)
VALUES ('C1', 'Ana Lopez', 'Denver', 'West', '2026-03-01', '9999-12-31', TRUE);



-- STAGING - for proper loading using SKs made by Warehouse (sql db)
-- loading raw sales

CREATE TEMPORARY TABLE stg_sales (
  order_id    VARCHAR(20),
  line_number INT,
  order_date  DATE,
  product_id  VARCHAR(20),
  store_id    VARCHAR(20),
  customer_id VARCHAR(20),
  quantity    INT,
  unit_price  DECIMAL(10,2)
);

INSERT INTO stg_sales VALUES
  ('O1', 1, '2026-01-10', 'P100', 'S1', 'C1', 1, 1000.00),
  ('O1', 2, '2026-01-10', 'P400', 'S1', 'C1', 2,   10.00),
  ('O2', 1, '2026-01-15', 'P200', 'S2', 'C2', 1,  150.00),
  ('O3', 1, '2026-02-05', 'P300', 'S1', 'C3', 1,  300.00),
  ('O4', 1, '2026-02-20', 'P200', 'S1', 'C1', 2,  150.00),
  ('O5', 1, '2026-03-10', 'P100', 'S2', 'C1', 1, 1000.00),   -- Ana AFTER her move
  ('O5', 2, '2026-03-10', 'P400', 'S2', 'C1', 4,   10.00),
  ('O6', 1, '2026-03-12', 'P300', 'S2', 'C2', 1,  300.00);


-- Load the fact with key lookups
INSERT INTO fact_sales
  (order_id, line_number, date_key, product_key, store_key, customer_key,
   quantity, unit_price, sales_amount)
SELECT
  s.order_id,
  s.line_number,
  CAST(DATE_FORMAT(s.order_date, '%Y%m%d') AS UNSIGNED),   -- 2026-01-10 → 20260110
  p.product_key,
  st.store_key,
  c.customer_key,
  s.quantity,
  s.unit_price,
  s.quantity * s.unit_price                                -- sales_amount
FROM stg_sales s
JOIN dim_product  p  ON p.product_id  = s.product_id
JOIN dim_store    st ON st.store_id   = s.store_id
JOIN dim_customer c  ON c.customer_id = s.customer_id
                    AND s.order_date BETWEEN c.valid_from AND c.valid_to;   -- ← the key line

-- Check the fact table
SELECT COUNT(*) FROM fact_sales;        -- 8 (same as stg_sales)

SELECT order_id, line_number, customer_key, sales_amount
FROM fact_sales
WHERE customer_key IN (1, 4)            -- Ana's two versions
ORDER BY order_id, line_number;



