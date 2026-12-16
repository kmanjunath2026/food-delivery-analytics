/* =====================================================================
   FOOD DELIVERY & RESTAURANT PERFORMANCE ANALYTICS
   Script 00 : Create database, tables and load the CLEANED CSV files
   Tool      : MySQL 8.0 (MySQL Workbench)
   ---------------------------------------------------------------------
   BEFORE RUNNING:
   1. In Workbench: Database > Manage Connections > your connection >
      Advanced tab > "Others" box > add the line:  OPT_LOCAL_INFILE=1
      (reconnect after saving)
   2. Run:  SET GLOBAL local_infile = 1;   (needs admin/root once)
   3. Change the 3 file paths below to where YOUR cleaned CSVs are.
      Windows example: 'C:/Users/Manju/food-delivery-analytics/01_Dataset/cleaned/orders.csv'
      (use forward slashes / even on Windows)
   ===================================================================== */

CREATE DATABASE IF NOT EXISTS food_delivery_db;
USE food_delivery_db;

DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS restaurants;

-- ---------------------------------------------------------------------
-- Dimension table 1: restaurants (one row per branch)
-- ---------------------------------------------------------------------
CREATE TABLE restaurants (
    branch_id          VARCHAR(10)  PRIMARY KEY,
    restaurant_name    VARCHAR(60)  NOT NULL,
    branch_area        VARCHAR(40),
    branch_name        VARCHAR(100),
    city               VARCHAR(30),
    cuisine            VARCHAR(30),
    food_type          VARCHAR(10),
    price_category     VARCHAR(15),
    avg_cost_for_two   INT,
    avg_prep_time_min  INT,
    opened_date        DATE
);

-- ---------------------------------------------------------------------
-- Dimension table 2: customers (one row per customer)
-- ---------------------------------------------------------------------
CREATE TABLE customers (
    customer_id          VARCHAR(10) PRIMARY KEY,
    gender               VARCHAR(10),
    age                  INT,
    age_group            VARCHAR(10),
    city                 VARCHAR(30),
    signup_date          DATE,
    membership_type      VARCHAR(10),
    acquisition_channel  VARCHAR(30)
);

-- ---------------------------------------------------------------------
-- Fact table: orders (one row per order)
-- ---------------------------------------------------------------------
CREATE TABLE orders (
    order_id              VARCHAR(10) PRIMARY KEY,
    customer_id           VARCHAR(10) NOT NULL,
    branch_id             VARCHAR(10) NOT NULL,
    order_datetime        DATETIME    NOT NULL,
    order_date            DATE,
    order_year            INT,
    order_month           CHAR(7),          -- e.g. 2025-03
    month_name            CHAR(3),          -- e.g. Mar
    day_name              VARCHAR(10),
    order_hour            INT,
    meal_slot             VARCHAR(20),
    is_weekend            VARCHAR(3),
    items_count           INT,
    item_total            DECIMAL(10,2),
    coupon_used           VARCHAR(3),
    discount_amount       DECIMAL(10,2),
    net_food_value        DECIMAL(10,2),
    delivery_fee          DECIMAL(10,2),
    platform_fee          DECIMAL(10,2),
    gst_amount            DECIMAL(10,2),
    total_amount          DECIMAL(10,2),
    payment_method        VARCHAR(20),
    order_status          VARCHAR(15),
    cancellation_reason   VARCHAR(40),
    delivery_distance_km  DECIMAL(5,1),
    delivery_time_min     INT,
    delivery_time_band    VARCHAR(15),
    customer_rating       INT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id)   REFERENCES restaurants(branch_id)
);

-- ---------------------------------------------------------------------
-- LOAD DATA  (empty cells in the CSV are converted to NULL with NULLIF)
-- ---------------------------------------------------------------------
LOAD DATA LOCAL INFILE 'C:/food-delivery-analytics/01_Dataset/cleaned/restaurants.csv'
INTO TABLE restaurants
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'C:/food-delivery-analytics/01_Dataset/cleaned/customers.csv'
INTO TABLE customers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'C:/food-delivery-analytics/01_Dataset/cleaned/orders.csv'
INTO TABLE orders
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, customer_id, branch_id, order_datetime, order_date, order_year, order_month, month_name,
 day_name, order_hour, meal_slot, is_weekend, items_count, item_total, coupon_used, discount_amount,
 net_food_value, delivery_fee, platform_fee, gst_amount, total_amount, payment_method, order_status,
 @cancellation_reason, delivery_distance_km, @delivery_time_min, @delivery_time_band, @customer_rating)
SET cancellation_reason = NULLIF(@cancellation_reason, ''),
    delivery_time_min   = NULLIF(@delivery_time_min, ''),
    delivery_time_band  = NULLIF(TRIM(REPLACE(@delivery_time_band, '\r', '')), ''),
    customer_rating     = NULLIF(TRIM(REPLACE(@customer_rating, '\r', '')), '');

-- ---------------------------------------------------------------------
-- Indexes make GROUP BY / JOIN queries faster on 1 lakh rows
-- ---------------------------------------------------------------------
CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_branch   ON orders(branch_id);
CREATE INDEX idx_orders_month    ON orders(order_month);
CREATE INDEX idx_orders_status   ON orders(order_status);

-- ---------------------------------------------------------------------
-- Quick checks  (expected: 101 | 25000 | 99410)
-- ---------------------------------------------------------------------
SELECT 'restaurants' AS table_name, COUNT(*) AS row_count FROM restaurants
UNION ALL
SELECT 'customers', COUNT(*) FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders;
