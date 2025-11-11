from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.providers.snowflake.hooks.snowflake import SnowflakeHook
from airflow.utils.dates import days_ago

def test_snowflake_connection():
    try:
        hook = SnowflakeHook(snowflake_conn_id='snowflake_conn')
        # Make sure a warehouse is set
        hook.run("USE WAREHOUSE compute_wh")
        result = hook.get_first("SELECT CURRENT_VERSION(),current_user(),current_role()")
        if result:
            print("Snowflake Version:", result[0],result[1],result[2])
        else:
            print("No result returned from Snowflake.")
    except Exception as e:
        print("Error connecting to Snowflake:", e)
        raise

with DAG(
    dag_id='snowflake_test_dag',
    start_date=days_ago(1),
    schedule_interval=None,
    catchup=False
) as dag:
    t1 = PythonOperator(
        task_id='test_snowflake',
        python_callable=test_snowflake_connection
    )
