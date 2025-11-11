from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.utils.dates import days_ago
from azure.storage.blob import BlobServiceClient
from airflow.hooks.base import BaseHook
import io

# Airflow connection and Azure container details
AZURE_CONNECTION = "azure_blob_conn"  # Airflow connection name
CONTAINER_NAME = "nyc-taxi-data"      # Your container name
SOURCE_FOLDER = "source"               # Source folder in container
TARGET_FOLDER = "bronze"               # Bronze folder in container

def copy_from_source_to_bronze():
    # Get Azure account info from Airflow connection
    conn = BaseHook.get_connection(AZURE_CONNECTION)
    account_name = conn.extra_dejson.get("account_name")
    account_key = conn.extra_dejson.get("account_key")

    # Build connection string
    conn_str = f"DefaultEndpointsProtocol=https;AccountName={account_name};AccountKey={account_key};EndpointSuffix=core.windows.net"
    blob_service_client = BlobServiceClient.from_connection_string(conn_str)
    container_client = blob_service_client.get_container_client(CONTAINER_NAME)

    # List blobs in source folder
    blobs = container_client.list_blobs(name_starts_with=SOURCE_FOLDER)
    print(f"Found {len(list(blobs))} blobs in source folder.")  # optional debug

    # Need to recreate the generator since list(blobs) exhausts it
    blobs = container_client.list_blobs(name_starts_with=SOURCE_FOLDER)

    for blob in blobs:
        # Skip folders
        if blob.name.endswith("/"):
            continue

        print(f"Copying {blob.name} to bronze folder...")
        # Download blob content
        blob_data = container_client.download_blob(blob.name).readall()

        # Create new blob name in bronze folder
        new_blob_name = blob.name.replace(SOURCE_FOLDER, TARGET_FOLDER, 1)

        # Upload to bronze folder
        container_client.upload_blob(new_blob_name, blob_data, overwrite=True)
        print(f"Copied {blob.name} → {new_blob_name}")

    print("All files copied to bronze successfully!")

# Define the DAG
with DAG(
    dag_id="copy_to_bronze_dag",
    start_date=days_ago(1),
    schedule_interval=None,  # Run manually
    catchup=False,
    tags=["nyc_taxi_etl"],
) as dag:

    copy_task = PythonOperator(
        task_id="copy_source_to_bronze",
        python_callable=copy_from_source_to_bronze
    )
