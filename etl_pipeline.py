import os
import json
import pandas as pd
import mysql.connector
from sqlalchemy import create_engine, text
import numpy as np
import logging

# Set up logging
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')

# ==========================================
# CONFIGURATION
# ==========================================
MYSQL_CONFIG = {
    'host': 'localhost',
    'user': os.environ['MYSQL_USER'],
    'password': os.environ['MYSQL_PASSWORD'],
    'database': 'sales_etl'
}

POSTGRES_USER = os.environ['POSTGRES_USER']
POSTGRES_PASSWORD = os.environ['POSTGRES_PASSWORD']
POSTGRES_HOST = 'localhost'
POSTGRES_PORT = '5432'
POSTGRES_DB = 'sales_etl'

POSTGRES_URI = f"postgresql+psycopg2://{POSTGRES_USER}:{POSTGRES_PASSWORD}@{POSTGRES_HOST}:{POSTGRES_PORT}/{POSTGRES_DB}"

# ==========================================
# 1. EXTRACT FROM MYSQL (INCREMENTAL)
# ==========================================
def get_last_sync_time():
    """Reads the last sync execution time for the pipeline."""
    try:
        with open('sync_state.json', 'r') as f:
            state = json.load(f)
            return state.get('last_run', '1900-01-01 00:00:00')
    except (FileNotFoundError, json.JSONDecodeError):
        return '1900-01-01 00:00:00'

def update_sync_time(sync_time):
    """Updates the sync state file after successful extraction."""
    state = {'last_run': str(sync_time)}
    with open('sync_state.json', 'w') as f:
        json.dump(state, f, indent=4)

def extract_tables():
    logging.info("Starting Incremental Data Extraction from MySQL...")
    dataframes = {}
    last_sync = get_last_sync_time()
    
    try:
        conn = mysql.connector.connect(**MYSQL_CONFIG)
        cursor = conn.cursor()
        cursor.execute("SHOW TABLES")
        tables = [row[0] for row in cursor.fetchall()]
        cursor.close()
        
        logging.info(f"Last successful sync time: {last_sync}")
        max_updated_at = last_sync
        
        for table in tables:
            # Extract incrementally for fact tables, full for dimension lookups
            if table == 'sales_raw':
                query = f"SELECT * FROM {table} WHERE updated_at > '{last_sync}'"
            else:
                query = f"SELECT * FROM {table}"
            
            df = pd.read_sql(query, conn)
            
            if not df.empty and 'updated_at' in df.columns:
                table_max = df['updated_at'].max()
                if str(table_max) > max_updated_at:
                    max_updated_at = str(table_max)
                    
            dataframes[table] = df
            logging.info(f"Extracted {len(df)} rows from '{table}'.")
            
        # Update watermarks
        update_sync_time(max_updated_at)
        return dataframes
    except Exception as e:
        logging.error(f"Error extracting data: {e}")
        raise
    finally:
        if 'conn' in locals() and conn.is_connected():
            conn.close()

# ==========================================
# 2. TRANSFORM USING PANDAS (Building Star Schema)
# ==========================================
def transform_data(dfs):
    logging.info("Starting Data Transformation...")
    
    # --- DIMENSION: PRODUCTS (Denormalized with Categories) ---
    dim_products_raw = pd.merge(dfs['products'], dfs['categories'], on='category_id', how='left')
    
    dim_products = pd.DataFrame()
    dim_products['product_id'] = dim_products_raw['product_id']
    dim_products['product_name'] = dim_products_raw['product_name']
    dim_products['category'] = dim_products_raw['category_name']
    dim_products['price'] = dim_products_raw['price']
    
    # --- DIMENSION: EMPLOYEES (Denormalized) ---
    emp_dept = pd.merge(dfs['employees'], dfs['departments'], on='department_id', how='left')
    reg_country = pd.merge(dfs['regions'], dfs['countries'], on='country_id', how='left')
    dim_employees_raw = pd.merge(emp_dept, reg_country, on='region_id', how='left')
    
    # Clean and shape dim_employees
    dim_employees = pd.DataFrame()
    dim_employees['employee_id'] = dim_employees_raw['employee_id']
    dim_employees['full_name'] = dim_employees_raw['first_name'] + ' ' + dim_employees_raw['last_name']
    dim_employees['email'] = dim_employees_raw['email'].str.lower()
    dim_employees['department_name'] = dim_employees_raw['department_name']
    dim_employees['region_name'] = dim_employees_raw['region_name']
    dim_employees['country_name'] = dim_employees_raw['country_name']
    dim_employees['hire_date'] = pd.to_datetime(dim_employees_raw['hire_date'])

    # --- FACT: SALES ---
    fact_sales = dfs['sales_raw'].copy()
    
    if not fact_sales.empty:
        # Merge with products to get the price for calculations
        fact_sales = pd.merge(fact_sales, dfs['products'][['product_id', 'price']], on='product_id', how='left')
        
        # Clean data
        fact_sales['quantity'] = fact_sales['quantity'].fillna(1).astype(int)
        fact_sales['customer_email'] = fact_sales['customer_email'].fillna('unknown@gmail.com').str.lower()
        fact_sales['order_date'] = pd.to_datetime(fact_sales['order_date'], errors='coerce')
        
        # Derived calculations
        fact_sales['unit_price'] = fact_sales['price']
        fact_sales['total_amount'] = fact_sales['quantity'] * fact_sales['unit_price']
        
        # Drop columns we don't need in the final fact table
        fact_sales = fact_sales.drop(columns=['price', 'updated_at'], errors='ignore')

    # Drop updated_at from dimensions if exists
    dim_products = dim_products.drop(columns=['updated_at'], errors='ignore')
    dim_employees = dim_employees.drop(columns=['updated_at'], errors='ignore')

    logging.info("Transformations applied.")
    return dim_products, dim_employees, fact_sales

# ==========================================
# 3. LOAD TO POSTGRESQL (UPSERT)
# ==========================================
def postgres_upsert(df, table_name, engine, pk_column):
    """Performs an Insert/Update On Conflict for Incremental Loads."""
    if df.empty:
        logging.info(f"No new data for '{table_name}'. Skipping load.")
        return
    
    staging_table = f"stg_{table_name}"
    df.to_sql(staging_table, engine, if_exists='replace', index=False)
    
    with engine.begin() as conn:
        # 1. Create target table if it does not exist
        conn.execute(text(f"CREATE TABLE IF NOT EXISTS {table_name} AS SELECT * FROM {staging_table} WHERE 1=0"))
        
        # 2. Safely add Primary Key if missing
        conn.execute(text(f"""
            DO $$
            BEGIN
                IF NOT EXISTS (
                    SELECT 1 FROM pg_constraint WHERE conrelid = '{table_name}'::regclass AND contype = 'p'
                ) THEN
                    ALTER TABLE {table_name} ADD PRIMARY KEY ({pk_column});
                END IF;
            END $$;
        """))
        
        # 3. Build SET clause for UPDATES
        columns = df.columns.tolist()
        columns.remove(pk_column)
        
        if columns:
            set_clause = ", ".join([f"{col} = EXCLUDED.{col}" for col in columns])
            upsert_query = f"""
                INSERT INTO {table_name}
                SELECT * FROM {staging_table}
                ON CONFLICT ({pk_column})
                DO UPDATE SET {set_clause};
            """
        else:
            upsert_query = f"""
                INSERT INTO {table_name}
                SELECT * FROM {staging_table}
                ON CONFLICT ({pk_column}) DO NOTHING;
            """
            
        # 4. Execute UPSERT and clean up
        conn.execute(text(upsert_query))
        conn.execute(text(f"DROP TABLE {staging_table}"))
        logging.info(f"Upserted {len(df)} rows into '{table_name}'.")

def load_data(dim_products, dim_employees, fact_sales):
    logging.info("Starting Incremental Data Load to PostgreSQL...")
    try:
        engine = create_engine(POSTGRES_URI)
        
        # UPSERT Dimensions
        postgres_upsert(dim_products, 'dim_products', engine, 'product_id')
        postgres_upsert(dim_employees, 'dim_employees', engine, 'employee_id')
        
        # UPSERT Facts
        if not fact_sales.empty:
            postgres_upsert(fact_sales, 'fact_sales', engine, 'order_id')
            
    except Exception as e:
        logging.error(f"Error loading data: {e}")
        raise

# ==========================================
# MAIN EXECUTION
# ==========================================
if __name__ == "__main__":
    logging.info("--- Incremental ETL Pipeline Started ---")
    
    raw_dfs = extract_tables()
    
    dim_prod, dim_emp, fact_sal = transform_data(raw_dfs)
    
    if not fact_sal.empty:
        print("\n--- Transformed Fact Sales Preview ---")
        print(fact_sal.head(3))
        print("-" * 38 + "\n")
    else:
        print("\n--- No New Sales Data to Process ---")

    load_data(dim_prod, dim_emp, fact_sal)
    
    logging.info("--- ETL Pipeline Finished ---")
