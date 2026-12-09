DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS dim_customer;
DROP TABLE IF EXISTS dim_store;
DROP TABLE IF EXISTS dim_product;
DROP TABLE IF EXISTS dim_date;


CREATE TABLE dim_date (
  date_key   INT PRIMARY KEY,      -- e.g. 20260315 (YYYYMMDD)
  full_date  DATE NOT NULL,
  year       INT,
  month      INT,
  month_name VARCHAR(20)
);


CREATE TABLE dim_product (
  product_key  INT AUTO_INCREMENT PRIMARY KEY,   -- surrogate key
  product_id   VARCHAR(20) NOT NULL,             -- business key from the source
  product_name VARCHAR(100),
  category     VARCHAR(50)
);

CREATE TABLE dim_customer (
  customer_key  INT AUTO_INCREMENT PRIMARY KEY,  -- surrogate key: one per VERSION
  customer_id   VARCHAR(20) NOT NULL,            -- business key: same for all versions
  customer_name VARCHAR(100),
  city          VARCHAR(50),
  region        VARCHAR(50),
  valid_from    DATE NOT NULL,                   -- when this version started
  valid_to      DATE NOT NULL,                   -- when it ended (9999-12-31 = still current)
  is_current    BOOLEAN NOT NULL                 -- TRUE only for the latest version
);

-- SCD Type 2
CREATE TABLE dim_store (
  store_key  INT AUTO_INCREMENT PRIMARY KEY,
  store_id   VARCHAR(20) NOT NULL,
  store_name VARCHAR(100),
  region     VARCHAR(50)
);

-- order-line grain
CREATE TABLE fact_sales (
  order_id     VARCHAR(20) NOT NULL,
  line_number  INT NOT NULL,
  date_key     INT NOT NULL,
  product_key  INT NOT NULL,
  store_key    INT NOT NULL,
  customer_key INT NOT NULL,
  quantity     INT NOT NULL,
  unit_price   DECIMAL(10,2) NOT NULL,
  sales_amount DECIMAL(12,2) NOT NULL,                   -- the grain: one row per order line
  PRIMARY KEY (order_id, line_number),  
  FOREIGN KEY (date_key)     REFERENCES dim_date(date_key),
  FOREIGN KEY (product_key)  REFERENCES dim_product(product_key),
  FOREIGN KEY (store_key)    REFERENCES dim_store(store_key),
  FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key)
);


