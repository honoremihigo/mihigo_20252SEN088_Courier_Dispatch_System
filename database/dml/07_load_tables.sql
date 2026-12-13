-- Name: Hirwa Mihigo Honore
--Student ID: 20252SEN088
--Group: I
--Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE OFF

-- 1. Parent: couriers (current_status takes its DEFAULT, Active)
INSERT INTO couriers (courier_id)
SELECT DISTINCT courier_id FROM zomato_clean;

-- 2. Parent: orders
INSERT INTO orders (order_id, order_date, order_time, pickup_latitude, pickup_longitude, drop_latitude, drop_longitude)
SELECT order_id, final_order_date, order_time, pickup_latitude, pickup_longitude, drop_latitude, drop_longitude
  FROM zomato_clean;

-- 3. Child: deliveries (every loaded delivery is finished, so the status is Delivered)
INSERT INTO deliveries (order_id, courier_id, vehicle_type, courier_rating, delivery_status, pickup_time, time_taken_mins)
SELECT order_id, courier_id, vehicle_type, courier_rating, 'Delivered', pickup_time, time_taken_mins
  FROM zomato_clean;

COMMIT;

-- Quick check. Expected: couriers 1,320 | orders 45,584 | deliveries 45,584 | alerts 0 | performance_log 0
SELECT 'COURIERS' AS table_name, COUNT(*) AS row_count FROM couriers
UNION ALL SELECT 'ORDERS', COUNT(*) FROM orders
UNION ALL SELECT 'DELIVERIES', COUNT(*) FROM deliveries
UNION ALL SELECT 'ALERTS', COUNT(*) FROM alerts
UNION ALL SELECT 'PERFORMANCE_LOG', COUNT(*) FROM performance_log;

-- Gather statistics so the optimizer uses the new indexes.
EXEC DBMS_STATS.GATHER_SCHEMA_STATS(USER);
