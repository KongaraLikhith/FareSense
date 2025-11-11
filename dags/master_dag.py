from airflow import DAG
from airflow.operators.trigger_dagrun import TriggerDagRunOperator
from airflow.utils.dates import days_ago

# Master DAG definition
with DAG(
    dag_id='nyc_taxi_master_dag',
    description='Master DAG to automate Azure → Bronze → Snowflake ETL workflow',
    start_date=days_ago(1),
    schedule_interval=None,  # change to '@daily' for auto runs
    catchup=False,
    tags=['nyc_taxi', 'master', 'etl']
) as dag:

    # Step 1: Test Azure connection
    trigger_azure_test = TriggerDagRunOperator(
        task_id='trigger_azure_blob_test',
        trigger_dag_id='azure_blob_list_dag',
        wait_for_completion=True
    )

    # Step 2: Copy data from Azure source to Bronze folder
    trigger_copy_to_bronze = TriggerDagRunOperator(
        task_id='trigger_copy_to_bronze',
        trigger_dag_id='copy_to_bronze_dag',
        wait_for_completion=True
    )

    # Step 3: Load Bronze data into Snowflake (raw_data schema)
    trigger_bronze_to_snowflake = TriggerDagRunOperator(
        task_id='trigger_bronze_to_snowflake',
        trigger_dag_id='bronze_to_snowflake_full_dag',
        wait_for_completion=True
    )

    # Define execution order
    trigger_azure_test >> trigger_copy_to_bronze >> trigger_bronze_to_snowflake
