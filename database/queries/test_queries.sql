/*
  Script     : test_queries.sql
  Student    : Hirwa Mihigo Honore
  Student ID : 20252SEN088
  Group      : [A/B/C/D]   <-- write your group here
  Project    : Courier Delivery Analytics and Dispatch System (CDADS)
  Course     : INSY 8311 Database Development with PL/SQL, Phase IV
  Purpose    : Test queries: joins, GROUP BY, subqueries and the four views.
*/

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

-- ================= JOINS =================
-- J1. Inner join across three tables: the 10 slowest deliveries with their courier and date.
SELECT o.order_id, o.order_date, c.courier_id, d.vehicle_type, d.time_taken_mins
  FROM deliveries d
  JOIN orders o   ON o.order_id   = d.order_id
  JOIN couriers c ON c.courier_id = d.courier_id
 ORDER BY d.time_taken_mins DESC, o.order_id
 FETCH FIRST 10 ROWS ONLY;

-- J2. Outer join: couriers with no deliveries (expected: no rows after the load).
SELECT c.courier_id
  FROM couriers c
  LEFT JOIN deliveries d ON d.courier_id = c.courier_id
 WHERE d.delivery_id IS NULL;

-- J3. Join with a calculation: orders that have a complete pickup location, with the pickup time of day.
SELECT o.order_id, o.pickup_latitude, o.pickup_longitude, TO_CHAR(d.pickup_time, 'HH24:MI') AS pickup_clock
  FROM orders o
  JOIN deliveries d ON d.order_id = o.order_id
 WHERE o.pickup_latitude IS NOT NULL
 FETCH FIRST 10 ROWS ONLY;

-- ================= GROUP BY =================
-- G1. Top 5 couriers by number of deliveries.
SELECT courier_id, COUNT(*) AS deliveries, ROUND(AVG(time_taken_mins), 1) AS avg_time_mins
  FROM deliveries
 GROUP BY courier_id
 ORDER BY deliveries DESC
 FETCH FIRST 5 ROWS ONLY;
-- Expected top: JAPRES11DEL02 (67, 28.6), PUNERES01DEL01 (67, 27.9), VADRES08DEL02 (66, 25.1)

-- G2. Couriers with at least 40 deliveries, fastest first (HAVING).
SELECT courier_id, COUNT(*) AS deliveries, ROUND(AVG(time_taken_mins), 1) AS avg_time_mins
  FROM deliveries
 GROUP BY courier_id
HAVING COUNT(*) >= 40
 ORDER BY avg_time_mins
 FETCH FIRST 5 ROWS ONLY;

-- G3. Orders per calendar day.
SELECT order_date, COUNT(*) AS orders FROM orders GROUP BY order_date ORDER BY order_date;

-- ================= SUBQUERIES =================
-- S1. Scalar subquery: deliveries slower than the overall average.
SELECT COUNT(*) AS slower_than_average
  FROM deliveries
 WHERE time_taken_mins > (SELECT AVG(time_taken_mins) FROM deliveries);

-- S2. IN subquery: deliveries of couriers whose average rating is at least 4.8.
SELECT COUNT(*) AS deliveries_of_top_rated_couriers
  FROM deliveries
 WHERE courier_id IN (SELECT courier_id FROM deliveries GROUP BY courier_id HAVING AVG(courier_rating) >= 4.8);

-- S3. Correlated subquery: each courier's slowest delivery.
SELECT d.courier_id, d.order_id, d.time_taken_mins
  FROM deliveries d
 WHERE d.time_taken_mins = (SELECT MAX(x.time_taken_mins) FROM deliveries x WHERE x.courier_id = d.courier_id)
   AND d.courier_id IN ('DEHRES17DEL01', 'KOCRES09DEL01');

-- ================= VIEWS =================
SELECT * FROM vw_delivery_report ORDER BY delivery_id FETCH FIRST 10 ROWS ONLY;
SELECT * FROM vw_courier_summary ORDER BY total_deliveries DESC FETCH FIRST 10 ROWS ONLY;
SELECT * FROM vw_daily_delivery_summary ORDER BY delivery_day;
SELECT COUNT(*) AS active_couriers FROM vw_active_couriers;   -- expected 1,320
