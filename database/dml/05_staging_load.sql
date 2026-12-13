-- Name: Hirwa Mihigo Honore
--Student ID: 20252SEN088
--Group: I
--Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE ON
DEFINE data_ts = CDADS_DATA

-- Every column is VARCHAR2 so no row can be rejected for a bad number or date.
-- Column order is the same as the CSV header. Column 20 is "Time_taken (min)" in the file.
CREATE TABLE stg_zomato (
  id                          VARCHAR2(50),
  delivery_person_id          VARCHAR2(50),
  delivery_person_age         VARCHAR2(50),
  delivery_person_ratings     VARCHAR2(50),
  restaurant_latitude         VARCHAR2(50),
  restaurant_longitude        VARCHAR2(50),
  delivery_location_latitude  VARCHAR2(50),
  delivery_location_longitude VARCHAR2(50),
  order_date                  VARCHAR2(50),
  time_orderd                 VARCHAR2(50),
  time_order_picked           VARCHAR2(50),
  weather_conditions          VARCHAR2(50),
  road_traffic_density        VARCHAR2(50),
  vehicle_condition           VARCHAR2(50),
  type_of_order               VARCHAR2(50),
  type_of_vehicle             VARCHAR2(50),
  multiple_deliveries         VARCHAR2(50),
  festival                    VARCHAR2(50),
  city                        VARCHAR2(50),
  time_taken_min              VARCHAR2(50)
) TABLESPACE &data_ts;

/*
  LOAD THE FILE: Use the file data/raw/Zomato_Dataset.csv.

    SQL Developer Import Data wizard
    1. In the Connections panel, right-click the table STG_ZOMATO, choose Import Data.
    2. Select Zomato_Dataset.csv. Format: CSV, delimiter comma, tick "Header".
    3. Choose "Insert" as the import method.
    4. Map the columns by position (the header "Time_taken (min)" goes to TIME_TAKEN_MIN).
       Keep every column as VARCHAR2.
    5. Finish and wait for the import to complete.
*/

-- Check after the load. Expected: 45,584 rows.
SELECT COUNT(*) AS staging_rows FROM stg_zomato;
SELECT COUNT(DISTINCT id) AS distinct_ids FROM stg_zomato;
SELECT * FROM stg_zomato FETCH FIRST 5 ROWS ONLY;
