
CREATE DATABASE nyc_taxi_db;
CREATE SCHEMA nyc_taxi_db.raw_data;

SHOW SCHEMAS IN DATABASE nyc_taxi_db;

-- Create a new role
CREATE ROLE ETL_ROLE;

-- Create a new user for Airflow
CREATE USER etl_user
  PASSWORD='StrongPasswordHere!'
  DEFAULT_ROLE = ETL_ROLE
  DEFAULT_WAREHOUSE = compute_wh
  MUST_CHANGE_PASSWORD = FALSE;


-- Grant privileges on warehouse
GRANT USAGE ON WAREHOUSE compute_wh TO ROLE ETL_ROLE;
GRANT OPERATE ON WAREHOUSE compute_wh TO ROLE ETL_ROLE;

-- Grant privileges on database & schema
GRANT USAGE ON DATABASE nyc_taxi_db TO ROLE ETL_ROLE;
GRANT USAGE ON SCHEMA nyc_taxi_db.raw_data TO ROLE ETL_ROLE;

-- Allow creating and modifying tables/stages
GRANT CREATE TABLE, CREATE STAGE, CREATE FILE FORMAT ON SCHEMA nyc_taxi_db.raw_data TO ROLE ETL_ROLE;
GRANT ALL PRIVILEGES ON FUTURE TABLES IN SCHEMA nyc_taxi_db.raw_data TO ROLE ETL_ROLE;

-- Assign the role to the user
GRANT ROLE ETL_ROLE TO USER etl_user;


-- Connect as ACCOUNTADMIN or ORGANIZATIONADMIN
DROP STAGE IF EXISTS nyc_taxi_stage_internal;

-- Recreate stage with privileges for your ETL user
CREATE STAGE nyc_taxi_stage_internal;

-- Grant privileges to your ETL_ROLE
GRANT WRITE, READ ON STAGE nyc_taxi_stage_internal TO ROLE ETL_ROLE;

GRANT ALL PRIVILEGES ON TABLE nyc_taxi_db.raw_data.nyc_taxi_bronze TO ROLE ETL_ROLE;


