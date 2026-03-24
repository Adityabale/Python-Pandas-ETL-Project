-- mysql_setup.sql
-- Run this script in your MySQL instance to create the source database and populate it with sample data.

CREATE DATABASE IF NOT EXISTS sales_etl;
USE sales_etl;

-- Drop tables in reverse order of dependencies
DROP TABLE IF EXISTS sales_raw;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS regions;
DROP TABLE IF EXISTS countries;
DROP TABLE IF EXISTS departments;

-- 1. Departments Table
CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(100),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

INSERT INTO departments (department_id, department_name) VALUES
(1, 'Sales'), (2, 'Marketing'), (3, 'Support'), (4, 'Engineering'), (5, 'HR');

-- 2. Countries Table
CREATE TABLE countries (
    country_id INT PRIMARY KEY,
    country_name VARCHAR(100),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

INSERT INTO countries (country_id, country_name) VALUES
(1, 'USA'), (2, 'UK'), (3, 'Canada'), (4, 'Australia'), (5, 'Germany');

-- 3. Regions Table
CREATE TABLE regions (
    region_id INT PRIMARY KEY,
    region_name VARCHAR(100),
    country_id INT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

INSERT INTO regions (region_id, region_name, country_id) VALUES
(1, 'North America - East', 1), (2, 'North America - West', 1),
(3, 'Europe - UK', 2), (4, 'North America - Canada', 3),
(5, 'APAC - Australia', 4), (6, 'Europe - Germany', 5);

-- 4. Employees Table
CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    department_id INT,
    region_id INT,
    email VARCHAR(100),
    hire_date DATE,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

INSERT INTO employees (employee_id, first_name, last_name, department_id, region_id, email, hire_date) VALUES
(101, 'Alice', 'Johnson', 1, 1, 'alice.j@gmail.com', '2020-01-15'),
(102, 'Bob', 'Smith', 1, 2, 'bob.s@yahoo.com', '2021-03-22'),
(103, 'Charlie', 'Brown', 1, 3, 'charlie.b@hotmail.com', '2019-11-05'),
(104, 'David', 'Miller', 2, 4, 'david.m@gmail.com', '2022-05-10'),
(105, 'Emma', 'Wilson', 2, 1, 'emma.w@outlook.com', '2018-09-01'),
(106, 'Frank', 'Moore', 3, 2, 'frank.m@yahoo.com', '2023-01-20'),
(107, 'Grace', 'Taylor', 3, 3, 'grace.t@hotmail.com', '2020-06-15'),
(108, 'Henry', 'Anderson', 2, 4, 'henry.a@gmail.com', '2021-11-30'),
(109, 'Ivy', 'Lewis', 4, 5, 'ivy.l@gmail.com', '2022-02-14'),
(110, 'Jack', 'Clark', 5, 6, 'jack.c@yahoo.com', '2020-08-25');

-- 5. Categories Table
CREATE TABLE categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(50),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

INSERT INTO categories (category_id, category_name) VALUES
(10, 'Electronics'), (20, 'Accessories'), (30, 'Office Supplies'), (40, 'Furniture');

-- 6. Products Table
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category_id INT,
    price DECIMAL(10, 2),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

INSERT INTO products (product_id, product_name, category_id, price) VALUES
(201, 'Laptop', 10, 1200.00),
(202, 'Wireless Mouse', 20, 25.00),
(203, 'Monitor', 10, 250.00),
(204, 'Mechanical Keyboard', 20, 85.00),
(205, 'USB-C Hub', 20, 45.00),
(206, 'Ergonomic Office Chair', 40, 199.99),
(207, 'Standing Desk', 40, 450.00),
(208, 'Notebooks (5-Pack)', 30, 15.00),
(209, 'Gel Pens', 30, 8.50);

-- 7. Sales Raw Table
CREATE TABLE sales_raw (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100),
    customer_email VARCHAR(100),
    product_id INT,
    employee_id INT,
    quantity INT,
    order_date VARCHAR(50),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Sample Data with intentional flaws (50 records)
INSERT INTO sales_raw (customer_name, customer_email, product_id, employee_id, quantity, order_date) VALUES
('John Doe', 'john.doe@Gmail.com', 201, 109, 1, '2023-10-01'),
('Jane Smith', 'jane.smith@yahoo.com', 202, 105, 2, '2023-10-02'),
('Alice Jones', 'alice.j@hotmail.com', 204, 110, 1, '2023/10/03'),
('Bob Brown', 'Bob.B@GMail.com', 203, 107, 2, '10-04-2023'),
('Charlie Davis', NULL, 205, 108, 1, '2023-10-05'),
('Diana Evans', 'diana.e@yahoo.com', 206, 101, NULL, '2023-10-06'),
('Evan Foster', 'evan.f@outlook.com', 203, 109, 1, '2023-10-07'),
('Fiona Green', 'fiona.g@gmail.com', 207, 103, 1, '2023-10-08'),
('George Harris', 'GEORGE.H@yahoo.com', 204, 110, 3, '2023-10-09'),
('Hannah White', 'hannah.white@gmail.com', 201, 105, 1, '2023/10/10'),
('Ian Black', NULL, 202, 106, 5, '10-11-2023'),
('Julia King', 'julia.k@hotmail.com', 205, 109, 2, '2023-10-12'),
('Kevin Lee', 'kevin.l@outLook.com', 203, 108, NULL, '2023-10-13'),
('Laura Martin', 'laura.m@yahoo.com', 208, 110, 10, '10-14-2023'),
('Mike Nelson', 'mike.n@Gmail.com', 209, 102, 2, '2023/10/15'),
('Nina Owens', 'nina.o@gmail.com', 206, 103, 1, '2023-10-16'),
('Oscar Perez', 'oscar.perez@yahoo.com', 201, 104, 1, '2023-10-17'),
('Paula Quinn', 'PAULA.Q@hotmail.com', 202, 109, 3, '10-18-2023'),
('Quincy Roberts', NULL, 207, 106, 1, '2023-10-19'),
('Rachel Scott', 'rachel.s@gmail.com', 204, 110, 2, '2023/10/20'),
('Sam Taylor', 'sam.t@yahoo.com', 208, 108, 5, '2023-10-21'),
('Tina Underwood', 'tina.u@outlook.com', 205, 101, 1, '2023-10-22'),
('Uma Vaughn', 'uma.v@Gmail.com', 203, 109, 1, '2023-10-23'),
('Victor White', 'victor.w@yahoo.com', 209, 103, NULL, '10-24-2023'),
('Wendy Xu', 'wendy.xu@hotmail.com', 201, 104, 1, '2023/10/25'),
('Xavier Young', NULL, 202, 105, 2, '2023-10-26'),
('Yvonne Zane', 'yvonne.z@gmail.com', 206, 110, 2, '2023-10-27'),
('Zack Adams', 'zack.a@outlook.com', 204, 107, 1, '10-28-2023'),
('Amy Baker', 'amy.baker@yahoo.com', 207, 108, 1, '2023-10-29'),
('Brian Clark', 'Brian.C@Gmail.com', 208, 109, 3, '2023/10/30'),
('Cindy Davis', 'cindy.d@hotmail.com', 203, 102, 1, '2023-10-31'),
('David Evans', 'david.e@outlook.com', 205, 110, 4, '2023-11-01'),
('Eve Ford', NULL, 201, 104, 1, '11-02-2023'),
('Frank Gomez', 'frank.gomez@yahoo.com', 209, 105, 5, '2023-11-03'),
('Grace Hall', 'grace.h@gmail.com', 202, 109, 3, '2023/11/04'),
('Henry Ivey', 'henry.i@outlook.com', 206, 107, 1, '2023-11-05'),
('Isabel Jones', 'Isabel.J@hotmail.com', 204, 108, 2, '2023-11-06'),
('Jack King', 'jack.k@yahoo.com', 207, 110, 1, '11-07-2023'),
('Kelly Lee', NULL, 208, 102, 6, '2023-11-08'),
('Liam Moore', 'liam.m@gmail.com', 203, 103, 1, '2023/11/09'),
('Mia Nelson', 'mia.n@outlook.com', 205, 109, 2, '2023-11-10'),
('Noah Ortiz', 'noah.o@yahoo.com', 201, 105, NULL, '2023-11-11'),
('Olivia Pena', 'olivia.pena@Gmail.com', 209, 110, 4, '11-12-2023'),
('Paul Quinn', 'paul.q@hotmail.com', 202, 107, 2, '2023-11-13'),
('Quinn Ross', 'quinn.r@yahoo.com', 206, 108, 1, '2023/11/14'),
('Riley Smith', 'riley.s@outlook.com', 204, 101, 1, '2023-11-15'),
('Sophia Tucker', NULL, 207, 102, 1, '2023-11-16'),
('Thomas Vargas', 'Thomas.V@gmail.com', 208, 109, 10, '11-17-2023'),
('Ursula Webb', 'ursula.webb@yahoo.com', 203, 110, 2, '2023-11-18'),
('Vance Xavier', 'vance.x@hotmail.com', 205, 105, 1, '2023/11/19');

SELECT 'Setup Complete' AS Status;


