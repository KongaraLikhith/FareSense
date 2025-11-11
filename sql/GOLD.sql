-- Create the gold_data schema if it doesn't exist
CREATE SCHEMA IF NOT EXISTS nyc_taxi_db.gold_data;

SELECT *
FROM nyc_taxi_db.silver_data.nyc_taxi_silver
WHERE DATE_TRUNC('day', pickup_datetime) = '2025-05-29';

CREATE OR REPLACE TABLE nyc_taxi_db.gold_data.daily_metrics AS
SELECT
    DATE_TRUNC('day', pickup_datetime) AS trip_date,
    COUNT(*) AS total_trips,
    SUM(fare_amount) AS total_fare,
    SUM(total_amount) AS total_amount_collected,
    SUM(total_amount - fare_amount) AS total_additional_charges,
    SUM(tip_amount) AS total_tips,
    AVG(trip_distance) AS avg_trip_distance,
    AVG(DATEDIFF('minute', pickup_datetime, dropoff_datetime)) AS avg_trip_duration_minutes,
    COUNT(DISTINCT pu_location_id) AS unique_pickup_locations,
    COUNT(DISTINCT do_location_id) AS unique_dropoff_locations
FROM nyc_taxi_db.silver_data.nyc_taxi_silver
GROUP BY trip_date
ORDER BY trip_date;


SELECT * FROM nyc_taxi_db.gold_data.daily_metrics LIMIT 10;


CREATE OR REPLACE TABLE nyc_taxi_db.gold_data.zone_metrics AS
SELECT
    pu_location_id,
    do_location_id,
    COUNT(*) AS total_trips,
    SUM(fare_amount) AS total_fare,
    SUM(total_amount) AS total_amount_collected,
    SUM(total_amount - fare_amount) AS total_additional_charges,
    SUM(tip_amount) AS total_tips,
    AVG(trip_distance) AS avg_trip_distance,
    AVG(DATEDIFF('minute', pickup_datetime, dropoff_datetime)) AS avg_trip_duration_minutes
FROM nyc_taxi_db.silver_data.nyc_taxi_silver
GROUP BY pu_location_id, do_location_id
ORDER BY pu_location_id, do_location_id;

select * from zone_metrics limit 5;

select distinct(payment_type) from nyc_taxi_db.silver_data.nyc_taxi_silver;

CREATE OR REPLACE TABLE nyc_taxi_db.gold_data.payment_metrics AS
SELECT
    payment_type,
    COUNT(*) AS total_trips,
    SUM(fare_amount) AS total_fare,
    SUM(total_amount) AS total_amount_collected,
    SUM(total_amount - fare_amount) AS total_additional_charges,
    SUM(tip_amount) AS total_tips,
    AVG(total_amount) AS avg_total_fare
FROM nyc_taxi_db.silver_data.nyc_taxi_silver
GROUP BY payment_type
ORDER BY total_amount_collected DESC;

select * from payment_metrics limit 5;

CREATE OR REPLACE TABLE nyc_taxi_db.gold_data.hourly_metrics AS
SELECT
    DATE_TRUNC('hour', pickup_datetime) AS trip_hour,
    COUNT(*) AS total_trips,
    SUM(fare_amount) AS total_fare,
    SUM(total_amount) AS total_amount_collected,
    SUM(total_amount - fare_amount) AS total_additional_charges,
    SUM(tip_amount) AS total_tips,
    AVG(trip_distance) AS avg_trip_distance,
    AVG(DATEDIFF('minute', pickup_datetime, dropoff_datetime)) AS avg_trip_duration_minutes
FROM nyc_taxi_db.silver_data.nyc_taxi_silver
GROUP BY trip_hour
ORDER BY trip_hour;

select * from hourly_metrics limit 5;

