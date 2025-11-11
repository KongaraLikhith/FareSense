from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.utils.dates import days_ago
from azure.storage.blob import BlobServiceClient

# Azure details
AZURE_CONNECTION = "azure_blob_conn"  # Airflow connection name
CONTAINER_NAME = "nyc-taxi-data"  # replace with your container name

def list_blobs():
    from airflow.hooks.base import BaseHook
    
    # Get connection from Airflow
    conn = BaseHook.get_connection(AZURE_CONNECTION)
    account_name = conn.extra_dejson.get("account_name")
    account_key = conn.extra_dejson.get("account_key")
    
    # Build connection string
    conn_str = f"DefaultEndpointsProtocol=https;AccountName={account_name};AccountKey={account_key};EndpointSuffix=core.windows.net"
    
    blob_service_client = BlobServiceClient.from_connection_string(conn_str)
    container_client = blob_service_client.get_container_client(CONTAINER_NAME)
    
    print(f"Listing blobs in container '{CONTAINER_NAME}':")
    for blob in container_client.list_blobs():
        print(blob.name)

with DAG(
    dag_id="azure_blob_list_dag",
    start_date=days_ago(1),
    schedule_interval=None,  # run manually for testing
    catchup=False,
) as dag:
    
    list_blob_task = PythonOperator(
        task_id="list_blobs",
        python_callable=list_blobs
    )
