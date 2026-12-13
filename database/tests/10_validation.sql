-- Name: Hirwa Mihigo Honore
--Student ID: 20252SEN088
--Group: I
--Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET ECHO ON
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

PROMPT ===== 1. Row counts: staging against the real tables =====
SELECT 'stg_zomato (raw text)'  AS source, COUNT(*) AS row_count FROM stg_zomato
UNION ALL SELECT 'stg_clean (after cleaning)', COUNT(*) FROM stg_clean
UNION ALL SELECT 'zomato_clean (typed)',       COUNT(*) FROM zomato_clean
UNION ALL SELECT 'ORDERS',                     COUNT(*) FROM orders
UNION ALL SELECT 'DELIVERIES',                 COUNT(*) FROM deliveries
UNION ALL SELECT 'COURIERS (distinct courier codes)', COUNT(*) FROM couriers
UNION ALL SELECT 'ALERTS',                     COUNT(*) FROM alerts
UNION ALL SELECT 'PERFORMANCE_LOG',            COUNT(*) FROM performance_log;
-- Expected: 45,584 in every staging and order/delivery line, 1,320 couriers, 0 alerts, 0 log rows.
-- No difference between staging and the tables: the file has no duplicate IDs, so Step 6 removed 0 rows,
-- and one staging row becomes exactly one order and one delivery. Couriers are the 1,320 distinct codes.
-- ALERTS and PERFORMANCE_LOG start empty because PL/SQL fills them later.

SELECT (SELECT COUNT(*) FROM stg_zomato) - (SELECT COUNT(*) FROM orders) AS staging_minus_orders,
       (SELECT COUNT(DISTINCT delivery_person_id) FROM stg_zomato) - (SELECT COUNT(*) FROM couriers) AS courier_codes_minus_couriers
  FROM dual;

PROMPT ===== 2. Orphan check: every child row must have its parent (all four must return 0) =====
SELECT COUNT(*) AS deliveries_without_order
  FROM deliveries d WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.order_id = d.order_id);
SELECT COUNT(*) AS deliveries_with_unknown_courier
  FROM deliveries d WHERE d.courier_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM couriers c WHERE c.courier_id = d.courier_id);
SELECT COUNT(*) AS alerts_without_delivery
  FROM alerts a WHERE NOT EXISTS (SELECT 1 FROM deliveries d WHERE d.delivery_id = a.delivery_id);
SELECT COUNT(*) AS log_rows_without_courier
  FROM performance_log p WHERE NOT EXISTS (SELECT 1 FROM couriers c WHERE c.courier_id = p.courier_id);
-- Also expected 0: orders that have no delivery.
SELECT COUNT(*) AS orders_without_delivery
  FROM orders o WHERE NOT EXISTS (SELECT 1 FROM deliveries d WHERE d.order_id = o.order_id);

PROMPT ===== 3. Constraints: nothing may be disabled or unvalidated, and no SYS_C names =====
SELECT status, validated, COUNT(*) AS constraint_count
  FROM user_constraints
 WHERE table_name IN ('COURIERS','ORDERS','DELIVERIES','ALERTS','PERFORMANCE_LOG')
 GROUP BY status, validated;
-- Expected: one line, ENABLED / VALIDATED.
SELECT constraint_name, table_name, status, validated
  FROM user_constraints
 WHERE table_name IN ('COURIERS','ORDERS','DELIVERIES','ALERTS','PERFORMANCE_LOG')
   AND (status <> 'ENABLED' OR validated <> 'VALIDATED' OR constraint_name LIKE 'SYS\_C%' ESCAPE '\');
-- Expected: no rows selected.

PROMPT ===== 4. Data checks after cleaning =====
SELECT COUNT(*) AS orders_without_time        FROM orders WHERE order_time IS NULL;            -- expected 1,731
SELECT COUNT(*) AS orders_without_coordinates FROM orders WHERE pickup_latitude IS NULL;       -- expected 3,640
SELECT COUNT(*) AS deliveries_without_rating  FROM deliveries WHERE courier_rating IS NULL;    -- expected 1,961 (1,908 missing + 53 above 5)
SELECT COUNT(*) AS deliveries_without_end_time FROM deliveries WHERE delivery_time IS NULL;    -- expected 0
SELECT COUNT(*) AS pickups_before_order
  FROM deliveries d JOIN orders o ON o.order_id = d.order_id
 WHERE o.order_time IS NOT NULL
   AND d.pickup_time < TO_DATE(TO_CHAR(o.order_date, 'YYYY-MM-DD') || ' ' || o.order_time, 'YYYY-MM-DD HH24:MI'); -- expected 0

PROMPT ===== 5. Join test: delivery details from three tables =====
SELECT o.order_id, o.order_date, c.courier_id, c.current_status, d.vehicle_type, d.time_taken_mins
  FROM deliveries d
  JOIN orders o   ON o.order_id   = d.order_id
  JOIN couriers c ON c.courier_id = d.courier_id
 ORDER BY o.order_date, o.order_id
 FETCH FIRST 10 ROWS ONLY;

PROMPT ===== 6. GROUP BY test: deliveries and average time per vehicle type =====
SELECT vehicle_type, COUNT(*) AS deliveries, ROUND(AVG(time_taken_mins), 2) AS avg_time_mins
  FROM deliveries
 GROUP BY vehicle_type
 ORDER BY deliveries DESC;
-- Expected: motorcycle 26,429 / 27.61 | scooter 15,273 / 24.48 | electric_scooter 3,814 / 24.47 | bicycle 68 / 26.43

PROMPT ===== 7. Subquery test: couriers slower than the overall average =====
SELECT COUNT(*) AS couriers_above_average
  FROM (SELECT courier_id, AVG(time_taken_mins) AS avg_time
          FROM deliveries GROUP BY courier_id)
 WHERE avg_time > (SELECT AVG(time_taken_mins) FROM deliveries);
-- Expected: 668 (overall average 26.29 minutes)
