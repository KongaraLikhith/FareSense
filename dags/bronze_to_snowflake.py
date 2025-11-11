from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.utils.dates import days_ago
from datetime import timedelta
import pandas as pd
import os
from airflow.providers.snowflake.hooks.snowflake import SnowflakeHook

# Default args
default_args = {
    'owner': 'airflow',
    'depends_on_past': False,
    'email_on_failure': False,
    'email_on_retry': False,
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
}

# File paths
DAGS_DATA_FOLDER = "/opt/airflow/dags/data"
PARQUET_FILE = os.path.join(DAGS_DATA_FOLDER, "green_tripdata_sample.parquet")
CSV_FILE = os.path.join(DAGS_DATA_FOLDER, "green_tripdata_sample.csv")

# Convert Parquet to CSV
def parquet_to_csv():
    df = pd.read_parquet(PARQUET_FILE)
    df.to_csv(CSV_FILE, index=False)

# Dynamically create table based on CSV headers
def create_table_from_csv():
    df = pd.read_csv(CSV_FILE)
    columns_sql = ",\n".join([f'"{c}" STRING' for c in df.columns])
    sql = f"CREATE OR REPLACE TABLE nyc_taxi_db.raw_data.nyc_taxi_bronze (\n{columns_sql}\n);"
    
    hook = SnowflakeHook(snowflake_conn_id="snowflake_conn")
    hook.run(sql)

# Copy CSV into Snowflake table using internal stage
def copy_csv_into_table():
    hook = SnowflakeHook(snowflake_conn_id="snowflake_conn")
    # Use the table stage @%table_name
    sql_statements = [
        f"PUT file://{CSV_FILE} @%nyc_taxi_bronze AUTO_COMPRESS=TRUE;",
        f"""
        COPY INTO nyc_taxi_db.raw_data.nyc_taxi_bronze
        FROM @%nyc_taxi_bronze/{os.path.basename(CSV_FILE)}.gz
        FILE_FORMAT = (TYPE = CSV FIELD_OPTIONALLY_ENCLOSED_BY='"' SKIP_HEADER=1)
        ON_ERROR = 'CONTINUE';
        """
    ]
    for stmt in sql_statements:
        hook.run(stmt)

# DAG definition
with DAG(
    'bronze_to_snowflake_full_dag',
    default_args=default_args,
    description='Convert Parquet → CSV → Snowflake table dynamically',
    schedule_interval=None,
    start_date=days_ago(1),
    catchup=False,
) as dag:

    convert_task = PythonOperator(
        task_id='convert_parquet_to_csv',
        python_callable=parquet_to_csv
    )

    create_table_task = PythonOperator(
        task_id='create_table_from_csv',
        python_callable=create_table_from_csv
    )

    copy_csv_task = PythonOperator(
        task_id='copy_csv_into_table',
        python_callable=copy_csv_into_table
    )

    # Task order
    convert_task >> create_table_task >> copy_csv_task
