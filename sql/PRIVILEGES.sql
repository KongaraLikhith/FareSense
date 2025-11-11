SELECT * FROM nyc_taxi_db.raw_data.nyc_taxi_bronze LIMIT 5;


use role etl_role;

GRANT ROLE ETL_ROLE TO USER etl_user;
-- 1️ Assign the role to the user
GRANT ROLE ETL_ROLE TO USER etl_user;

-- 2️ Verify assignment
SHOW GRANTS TO USER etl_user;


show roles;
SELECT CURRENT_ROLE();
show users;

show tables;
GRANT SELECT ON TABLE nyc_taxi_db.raw_data.nyc_taxi_bronze TO ROLE ACCOUNTADMIN;
GRANT SELECT ON TABLE nyc_taxi_db.raw_data.nyc_taxi_bronze_new TO ROLE ACCOUNTADMIN;


SHOW GRANTS ON TABLE nyc_taxi_db.raw_data.nyc_taxi_bronze;

drop table nyc_taxi_bronze_new;