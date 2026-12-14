-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE OFF
-- "Late" means more than 30 minutes, the same value as cdads_pkg.c_target_mins.
-- Plain SQL cannot read package constants, so each query takes it from the WITH clause.

-- Q1 RANKING: which couriers are most reliable? (at least 10 finished deliveries)
WITH rule AS (SELECT 30 AS target_mins FROM dual),
stats AS (
  SELECT d.courier_id, COUNT(*) AS finished,
         ROUND(100 * AVG(CASE WHEN d.time_taken_mins <= r.target_mins THEN 1 ELSE 0 END), 2) AS on_time_pct
    FROM deliveries d CROSS JOIN rule r
   WHERE d.delivery_status = 'Delivered' AND d.time_taken_mins IS NOT NULL
   GROUP BY d.courier_id
  HAVING COUNT(*) >= 10)
SELECT DENSE_RANK() OVER (ORDER BY on_time_pct DESC) AS reliability_rank,
       courier_id, finished, on_time_pct
  FROM stats
 ORDER BY reliability_rank, courier_id
 FETCH FIRST 20 ROWS ONLY;

-- Q2 PREVIOUS ROW: is lateness getting better or worse from one day to the next?
WITH rule AS (SELECT 30 AS target_mins FROM dual),
daily AS (
  SELECT o.order_date,
         ROUND(100 * AVG(CASE WHEN d.time_taken_mins > r.target_mins THEN 1 ELSE 0 END), 2) AS late_pct
    FROM deliveries d
    JOIN orders o ON o.order_id = d.order_id
   CROSS JOIN rule r
   WHERE d.delivery_status = 'Delivered' AND d.time_taken_mins IS NOT NULL
   GROUP BY o.order_date)
SELECT order_date, late_pct,
       LAG(late_pct) OVER (ORDER BY order_date) AS previous_day_pct,
       late_pct - LAG(late_pct) OVER (ORDER BY order_date) AS change_points
  FROM daily
 ORDER BY order_date;

-- Q3 RUNNING TOTAL: how does the volume of deliveries build up through each month?
WITH daily AS (
  SELECT o.order_date, COUNT(*) AS deliveries_that_day
    FROM deliveries d
    JOIN orders o ON o.order_id = d.order_id
   GROUP BY o.order_date)
SELECT order_date, deliveries_that_day,
       SUM(deliveries_that_day) OVER (PARTITION BY TRUNC(order_date, 'MM')
                                      ORDER BY order_date) AS month_to_date
  FROM daily
 ORDER BY order_date;

-- Q4 COMPARISON: which vehicle types are slower than the fleet as a whole?
SELECT DISTINCT vehicle_type,
       ROUND(AVG(time_taken_mins) OVER (PARTITION BY vehicle_type), 2) AS vehicle_avg_mins,
       ROUND(AVG(time_taken_mins) OVER (), 2) AS fleet_avg_mins,
       COUNT(*) OVER (PARTITION BY vehicle_type) AS finished
  FROM deliveries
 WHERE delivery_status = 'Delivered' AND time_taken_mins IS NOT NULL
 ORDER BY vehicle_avg_mins DESC;
