CREATE SCHEMA IF NOT EXISTS nyc_taxi_db.silver_data;

SHOW COLUMNS IN TABLE nyc_taxi_db.raw_data.nyc_taxi_bronze;

CREATE OR REPLACE TABLE nyc_taxi_db.silver_data.nyc_taxi_silver AS
SELECT
    TRY_TO_NUMBER("VendorID") AS vendor_id,
    TRY_TO_TIMESTAMP("lpep_pickup_datetime") AS pickup_datetime,
    TRY_TO_TIMESTAMP("lpep_dropoff_datetime") AS dropoff_datetime,
    "store_and_fwd_flag"::VARCHAR(1) AS store_and_fwd_flag,
    TRY_TO_NUMBER("RatecodeID") AS rate_code_id,
    TRY_TO_NUMBER("PULocationID") AS pu_location_id,
    TRY_TO_NUMBER("DOLocationID") AS do_location_id,
    TRY_TO_NUMBER("passenger_count") AS passenger_count,
    TRY_TO_NUMBER("trip_distance") AS trip_distance,
    TRY_TO_NUMBER("fare_amount") AS fare_amount,
    TRY_TO_NUMBER("extra") AS extra,
    TRY_TO_NUMBER("mta_tax") AS mta_tax,
    TRY_TO_NUMBER("tip_amount") AS tip_amount,
    TRY_TO_NUMBER("tolls_amount") AS tolls_amount,
    TRY_TO_NUMBER("ehail_fee") AS ehail_fee,
    TRY_TO_NUMBER("improvement_surcharge") AS improvement_surcharge,
    TRY_TO_NUMBER("total_amount") AS total_amount,
    TRY_TO_NUMBER("payment_type") AS payment_type,
    TRY_TO_NUMBER("trip_type") AS trip_type,
    TRY_TO_NUMBER("congestion_surcharge") AS congestion_surcharge,
    TRY_TO_NUMBER("cbd_congestion_fee") AS cbd_congestion_fee
FROM nyc_taxi_db.raw_data.nyc_taxi_bronze
WHERE "VendorID" IS NOT NULL
  AND "lpep_pickup_datetime" IS NOT NULL
  AND "lpep_dropoff_datetime" IS NOT NULL;

desc table nyc_taxi_silver;
SELECT * FROM nyc_taxi_db.silver_data.nyc_taxi_silver LIMIT 5;

SELECT 
    COUNT(*) AS total_rows,
    COUNT(ehail_fee) AS non_nulls,
    ROUND((COUNT(ehail_fee) / COUNT(*)) * 100, 2) AS non_null_percent
FROM nyc_taxi_db.silver_data.nyc_taxi_silver;

ALTER TABLE nyc_taxi_db.silver_data.nyc_taxi_silver 
DROP COLUMN ehail_fee;


SELECT COUNT(*) AS rows_with_nulls
FROM nyc_taxi_db.silver_data.nyc_taxi_silver
WHERE 
    vendor_id IS NULL OR
    pickup_datetime IS NULL OR
    dropoff_datetime IS NULL OR
    store_and_fwd_flag IS NULL OR
    rate_code_id IS NULL OR
    pu_location_id IS NULL OR
    do_location_id IS NULL OR
    passenger_count IS NULL OR
    trip_distance IS NULL OR
    fare_amount IS NULL OR
    extra IS NULL OR
    mta_tax IS NULL OR
    tip_amount IS NULL OR
    tolls_amount IS NULL OR
    improvement_surcharge IS NULL OR
    total_amount IS NULL OR
    payment_type IS NULL OR
    trip_type IS NULL OR
    congestion_surcharge IS NULL OR
    cbd_congestion_fee IS NULL;

SELECT 
    'DELETE FROM nyc_taxi_db.silver_data.nyc_taxi_silver WHERE ' || 
    LISTAGG(column_name || ' IS NULL', ' OR ') WITHIN GROUP (ORDER BY ordinal_position) || ';' AS delete_stmt
FROM information_schema.columns
WHERE table_schema = 'SILVER_DATA'
  AND table_name = 'NYC_TAXI_SILVER';


DELETE FROM nyc_taxi_db.silver_data.nyc_taxi_silver 
WHERE VENDOR_ID IS NULL OR PICKUP_DATETIME IS NULL OR DROPOFF_DATETIME IS NULL OR STORE_AND_FWD_FLAG IS NULL OR RATE_CODE_ID IS NULL OR PU_LOCATION_ID IS NULL OR DO_LOCATION_ID IS NULL OR PASSENGER_COUNT IS NULL OR TRIP_DISTANCE IS NULL OR FARE_AMOUNT IS NULL OR EXTRA IS NULL OR MTA_TAX IS NULL OR TIP_AMOUNT IS NULL OR TOLLS_AMOUNT IS NULL OR IMPROVEMENT_SURCHARGE IS NULL OR TOTAL_AMOUNT IS NULL OR PAYMENT_TYPE IS NULL OR TRIP_TYPE IS NULL OR CONGESTION_SURCHARGE IS NULL OR CBD_CONGESTION_FEE IS NULL;


