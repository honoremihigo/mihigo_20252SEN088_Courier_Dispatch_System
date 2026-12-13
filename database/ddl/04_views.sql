-- Name: Hirwa Mihigo Honore
--Student ID: 20252SEN088
--Group: I
--Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

-- 1. Reporting view: one readable row per delivery (joins three tables).
CREATE OR REPLACE VIEW vw_delivery_report AS
SELECT d.delivery_id,
       o.order_id,
       o.order_date,
       o.order_time,
       c.courier_id,
       c.current_status AS courier_status,
       d.vehicle_type,
       d.courier_rating,
       d.delivery_status,
       d.pickup_time,
       d.time_taken_mins,
       d.delivery_time
  FROM deliveries d
  JOIN orders o        ON o.order_id   = d.order_id
  LEFT JOIN couriers c ON c.courier_id = d.courier_id;

-- 2. Summary view: workload and speed per courier (GROUP BY); feeds the courier leaderboard.
CREATE OR REPLACE VIEW vw_courier_summary AS
SELECT c.courier_id,
       c.current_status,
       COUNT(d.delivery_id)            AS total_deliveries,
       ROUND(AVG(d.time_taken_mins),1) AS avg_time_mins,
       ROUND(AVG(d.courier_rating),2)  AS avg_rating
  FROM couriers c
  LEFT JOIN deliveries d ON d.courier_id = c.courier_id
 GROUP BY c.courier_id, c.current_status;

-- 3. Summary view: deliveries per day (GROUP BY); uses idx_deliveries_pickup_day.
CREATE OR REPLACE VIEW vw_daily_delivery_summary AS
SELECT TRUNC(d.pickup_time)            AS delivery_day,
       COUNT(*)                        AS total_deliveries,
       ROUND(AVG(d.time_taken_mins),1) AS avg_time_mins,
       MAX(d.time_taken_mins)          AS slowest_mins
  FROM deliveries d
 WHERE d.delivery_status = 'Delivered'
 GROUP BY TRUNC(d.pickup_time);

-- 4. Protected view: WITH CHECK OPTION. Dispatchers can work only with Active couriers through
--    this view: they cannot insert or update a row so that it leaves the view (for example by
--    setting the status to Inactive). WITH CHECK OPTION was chosen over WITH READ ONLY because
--    the dispatcher must still be able to update the active couriers it shows.
CREATE OR REPLACE VIEW vw_active_couriers AS
SELECT courier_id, current_status
  FROM couriers
 WHERE current_status = 'Active'
  WITH CHECK OPTION CONSTRAINT ck_vw_active_couriers;

SELECT view_name FROM user_views WHERE view_name LIKE 'VW\_%' ESCAPE '\' ORDER BY view_name;
