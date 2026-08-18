-- E-Commerce Sales Analysis using SQL
-- Database: SQLite

-- ==========================================
-- 1. CREATE SALES TABLE
-- ==========================================

CREATE TABLE sales (
    order_id INTEGER PRIMARY KEY,
    order_date DATE,
    customer_name TEXT,
    product TEXT,
    category TEXT,
    quantity INTEGER,
    price REAL,
    region TEXT
);

-- ==========================================
-- 2. CREATE CUSTOMERS TABLE
-- ==========================================

CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    customer_name TEXT,
    city TEXT,
    customer_type TEXT
);
-- ==========================================
-- 3. INSERT SALES DATA
-- ==========================================

INSERT INTO sales
(order_id, order_date, customer_name, product, category, quantity, price, region)
VALUES
(1, '2026-01-05', 'Rahul', 'Laptop', 'Electronics', 1, 55000, 'East'),
(2, '2026-01-08', 'Priya', 'Mobile', 'Electronics', 2, 25000, 'West'),
(3, '2026-01-12', 'Amit', 'Headphones', 'Electronics', 3, 2000, 'North'),
(4, '2026-01-15', 'Sneha', 'Keyboard', 'Accessories', 2, 1500, 'South'),
(5, '2026-01-20', 'Rohan', 'Mouse', 'Accessories', 5, 800, 'East'),
(6, '2026-02-02', 'Anjali', 'Laptop', 'Electronics', 1, 60000, 'West'),
(7, '2026-02-10', 'Vikash', 'Monitor', 'Electronics', 2, 12000, 'North'),
(8, '2026-02-18', 'Neha', 'Keyboard', 'Accessories', 3, 1800, 'South'),
(9, '2026-02-25', 'Arjun', 'Mobile', 'Electronics', 1, 30000, 'East'),
(10, '2026-03-05', 'Pooja', 'Headphones', 'Electronics', 2, 2500, 'West'),
(11, '2026-03-12', 'Karan', 'Mouse', 'Accessories', 4, 900, 'North'),
(12, '2026-03-20', 'Riya', 'Laptop', 'Electronics', 1, 58000, 'South');
-- ==========================================
-- 4. INSERT CUSTOMER DATA
-- ==========================================

INSERT INTO customers
(customer_id, customer_name, city, customer_type)
VALUES
(1, 'Rahul', 'Kolkata', 'Regular'),
(2, 'Priya', 'Mumbai', 'Premium'),
(3, 'Amit', 'Delhi', 'Regular'),
(4, 'Sneha', 'Chennai', 'Premium'),
(5, 'Rohan', 'Kolkata', 'Regular'),
(6, 'Anjali', 'Mumbai', 'Premium'),
(7, 'Vikash', 'Delhi', 'Regular'),
(8, 'Neha', 'Chennai', 'Regular'),
(9, 'Arjun', 'Kolkata', 'Premium'),
(10, 'Pooja', 'Mumbai', 'Regular'),
(11, 'Karan', 'Delhi', 'Premium'),
(12, 'Riya', 'Chennai', 'Regular');
-- ==========================================
-- 5. SALES ANALYSIS
-- ==========================================

-- Total Sales
SELECT SUM(quantity * price) AS total_sales
FROM sales;

-- Total Quantity Sold
SELECT SUM(quantity) AS total_quantity
FROM sales;

-- Sales by Region
SELECT region, SUM(quantity * price) AS total_sales
FROM sales
GROUP BY region;

-- Sales by Category
SELECT category, SUM(quantity * price) AS total_sales
FROM sales
GROUP BY category;

-- Sales by Customer
SELECT customer_name, SUM(quantity * price) AS total_sales
FROM sales
GROUP BY customer_name;

-- Sales by Month
SELECT SUBSTR(order_date, 1, 7) AS month,
       SUM(quantity * price) AS total_sales
FROM sales
GROUP BY SUBSTR(order_date, 1, 7);

-- Top 3 Products by Revenue
SELECT product,
       SUM(quantity * price) AS total_revenue
FROM sales
GROUP BY product
ORDER BY SUM(quantity * price) DESC
LIMIT 3;

-- Top 3 Products by Quantity
SELECT product,
       SUM(quantity) AS total_quantity
FROM sales
GROUP BY product
ORDER BY SUM(quantity) DESC
LIMIT 3;
-- ==========================================
-- 6. CUSTOMER ANALYSIS USING JOIN
-- ==========================================

-- Sales by Customer Type
SELECT customers.customer_type,
       SUM(sales.quantity * sales.price) AS total_sales
FROM sales
INNER JOIN customers
ON sales.customer_name = customers.customer_name
GROUP BY customers.customer_type;

-- Sales by City
SELECT customers.city,
       SUM(sales.quantity * sales.price) AS total_sales
FROM sales
INNER JOIN customers
ON sales.customer_name = customers.customer_name
GROUP BY customers.city;

-- Top Customer
SELECT customers.customer_name,
       SUM(sales.quantity * sales.price) AS total_revenue
FROM customers
INNER JOIN sales
ON customers.customer_name = sales.customer_name
GROUP BY customers.customer_name
ORDER BY SUM(sales.quantity * sales.price) DESC
LIMIT 1;
-- ==========================================
-- 7. ADVANCED SQL ANALYSIS
-- ==========================================

-- Customer Sales using CTE
WITH customer_sales AS (
    SELECT
        customers.customer_name,
        SUM(sales.quantity * sales.price) AS total_sales
    FROM customers
    INNER JOIN sales
    ON customers.customer_name = sales.customer_name
    GROUP BY customers.customer_name
)
SELECT *
FROM customer_sales;


-- Customer Ranking using RANK()
WITH customer_sales AS (
    SELECT
        customers.customer_name,
        SUM(sales.quantity * sales.price) AS total_sales
    FROM customers
    INNER JOIN sales
    ON customers.customer_name = sales.customer_name
    GROUP BY customers.customer_name
)
SELECT
    customer_name,
    total_sales,
    RANK() OVER (ORDER BY total_sales DESC) AS ranking
FROM customer_sales;


-- Running Total of Sales
SELECT
    order_date,
    quantity * price AS order_sales,
    SUM(quantity * price) OVER (
        ORDER BY order_date
    ) AS running_total
FROM sales;


-- Highest Order in Each Region
WITH regional_orders AS (
    SELECT
        region,
        order_id,
        product,
        quantity * price AS order_sales
    FROM sales
),
ranked_orders AS (
    SELECT
        region,
        order_id,
        product,
        order_sales,
        RANK() OVER (
            PARTITION BY region
            ORDER BY order_sales DESC
        ) AS ranking
    FROM regional_orders
)
SELECT
    region,
    order_id,
    product,
    order_sales
FROM ranked_orders
WHERE ranking = 1;
