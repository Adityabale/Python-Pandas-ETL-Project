# Python ETL Pipeline Portfolio Project

This is a beginner-friendly ETL (Extract, Transform, Load) project designed to demonstrate data processing using Python and Pandas, moving data between two relational databases.

## 🌟 Project Overview
1. **Extract**: Fetch multiple raw relational tables (`sales_raw`, `products`, `employees`, `departments`, `regions`, `countries`) from a **MySQL** database.
2. **Transform**: Use **Pandas** to merge and denormalize data into a Star Schema, clean missing values, and calculate derived metrics.
3. **Load**: Insert the cleaned Fact (`fact_sales`) and Dimension (`dim_products`, `dim_employees`) tables into a **PostgreSQL** Data Warehouse.

---

## 🛠️ Prerequisites
Before you begin, ensure you have the following installed on your machine:
- [Python 3.8+](https://www.python.org/downloads/)
- [MySQL Server](https://dev.mysql.com/downloads/mysql/) (and a client like MySQL Workbench or DBeaver)
- [PostgreSQL Server](https://www.postgresql.org/download/) (and a client like pgAdmin or DBeaver)

---

## 🚀 Setup Instructions

### 1. Source Database Setup (MySQL)
1. Open your MySQL client and connect as root (or a user with privileges).
2. Open the file `mysql_setup.sql`.
3. Execute the entire script. It will create the `etl_portfolio` database, a `sales_raw` table, and insert sample raw data with deliberate inconsistencies.

### 2. Destination Database Setup (PostgreSQL)
1. Open your PostgreSQL client (like pgAdmin).
2. Create a new database named `etl_portfolio` manually using the UI, or run:
   ```sql
   CREATE DATABASE etl_portfolio;
   ```
3. Connect to the `etl_portfolio` database.
4. Open the file `postgres_setup.sql`.
5. Execute the script to create the clean destination table `sales_transformed`.

### 3. Python Environment Setup
1. Open a terminal or command prompt in this project folder (`Python_ETL`).
2. (Optional but recommended) Create a virtual environment:
   ```bash
   python -m venv venv
   # On Windows:
   venv\Scripts\activate
   # On Mac/Linux:
   source venv/bin/activate
   ```
3. Install the required Python packages:
   ```bash
   pip install -r requirements.txt
   ```

### 4. Configure Database Credentials
Open `etl_pipeline.py` in your code editor. Locate the `CONFIGURATION` section at the top of the file:
- Update `MYSQL_CONFIG` with your local MySQL `user` and `password`.
- Update `POSTGRES_USER` and `POSTGRES_PASSWORD` with your local PostgreSQL credentials.

---

## ⚙️ Running the ETL Pipeline

1. Ensure both your MySQL and PostgreSQL servers are running.
2. In your terminal, run the script:
   ```bash
   python etl_pipeline.py
   ```
3. You should see logs indicating successful extraction, transformation, and load processes.

### Verifying the Output
Go to your PostgreSQL client, connect to the `etl_portfolio` database, and run:
```sql
SELECT * FROM dim_products;
SELECT * FROM dim_employees;
SELECT * FROM fact_sales;
```
Check the results:
- `dim_employees` successfully denormalizes departments, regions, and countries.
- Missing quantities in `fact_sales` are now `1`.
- Standardized emails and dates.
- The `total_amount` in `fact_sales` is calculated using the joined product price.

---
*Created by [Your Name]*
