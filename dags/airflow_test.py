from airflow import DAG
from airflow.operators.python import PythonOperator
import pendulum  # replace days_ago

def test_task():
    print("Hello Airflow!")

with DAG(
    dag_id='airflow_test',
    start_date=pendulum.today('UTC').add(days=-1),  # replaces days_ago(1)
    schedule=None,  # replaces schedule_interval=None
    catchup=False
) as dag:
    t1 = PythonOperator(
        task_id='test_task',
        python_callable=test_task
    )

dag  # ensures Airflow registers the DAG
