-- postgres_setup.sql
-- Run this script in your PostgreSQL instance to create the destination database and tables.

-- Note: You might need to run the CREATE DATABASE command separately depending on your SQL client.
-- CREATE DATABASE sales_etl;
-- \c sales_etl

DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS dim_employees;
DROP TABLE IF EXISTS dim_products;

-- Dimension: Products
CREATE TABLE dim_products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10, 2)
);

-- Dimension: Employees (Denormalized with Department, Region, and Country)
CREATE TABLE dim_employees (
    employee_id INT PRIMARY KEY,
    full_name VARCHAR(100),
    email VARCHAR(100),
    department_name VARCHAR(100),
    region_name VARCHAR(100),
    country_name VARCHAR(100),
    hire_date DATE
);

-- Fact: Sales
CREATE TABLE fact_sales (
    order_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    customer_email VARCHAR(100),
    product_id INT REFERENCES dim_products(product_id),
    employee_id INT REFERENCES dim_employees(employee_id),
    quantity INT,
    unit_price DECIMAL(10, 2),
    total_amount DECIMAL(10, 2),
    order_date DATE,
    processed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

