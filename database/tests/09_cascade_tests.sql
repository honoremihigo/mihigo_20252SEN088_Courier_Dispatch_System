-- Name: Hirwa Mihigo Honore
--Student ID: 20252SEN088
--Group: I
--Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET ECHO ON
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

PROMPT ===== Set-up: one test courier, order, delivery, alert and performance log row =====
INSERT INTO couriers (courier_id) VALUES ('TEST_COURIER_01');
INSERT INTO orders (order_id, order_date) VALUES ('TEST_ORDER_01', DATE '2022-03-01');
INSERT INTO deliveries (order_id, courier_id, vehicle_type) VALUES ('TEST_ORDER_01', 'TEST_COURIER_01', 'scooter');
INSERT INTO alerts (delivery_id, risk_level, alert_message)
  SELECT delivery_id, 'High', 'Test alert' FROM deliveries WHERE order_id = 'TEST_ORDER_01';
INSERT INTO performance_log (courier_id, average_delay_percentage) VALUES ('TEST_COURIER_01', 12.5);

SELECT 'deliveries' AS child_table, COUNT(*) AS rows_found FROM deliveries WHERE order_id = 'TEST_ORDER_01'
UNION ALL SELECT 'alerts', COUNT(*) FROM alerts WHERE delivery_id IN (SELECT delivery_id FROM deliveries WHERE order_id = 'TEST_ORDER_01')
UNION ALL SELECT 'performance_log', COUNT(*) FROM performance_log WHERE courier_id = 'TEST_COURIER_01';

PROMPT ===== Test 1: NO ACTION (fk_deliveries_orders): deleting an order that has a delivery =====
-- REJECTED. Expected: ORA-02292: integrity constraint (...FK_DELIVERIES_ORDERS) violated - child record found
DELETE FROM orders WHERE order_id = 'TEST_ORDER_01';

PROMPT ===== Test 2: SET NULL (fk_deliveries_couriers) and CASCADE (fk_performance_log_couriers): delete the courier =====
DELETE FROM couriers WHERE courier_id = 'TEST_COURIER_01';
-- Expected: the delivery still exists, but its courier_id is now NULL
SELECT order_id, courier_id, delivery_status FROM deliveries WHERE order_id = 'TEST_ORDER_01';
-- Expected: 0 rows, the performance log of the deleted courier was deleted with it
SELECT COUNT(*) AS performance_rows_left FROM performance_log WHERE courier_id = 'TEST_COURIER_01';

PROMPT ===== Test 3: CASCADE (fk_alerts_deliveries): delete the delivery =====
-- Expected before: 1 alert
SELECT COUNT(*) AS alerts_before FROM alerts WHERE delivery_id IN (SELECT delivery_id FROM deliveries WHERE order_id = 'TEST_ORDER_01');
DELETE FROM deliveries WHERE order_id = 'TEST_ORDER_01';
-- Expected after: 0 alerts, they were deleted with the delivery
SELECT COUNT(*) AS alerts_after FROM alerts WHERE alert_message = 'Test alert';

PROMPT ===== Clean-up: undo every test row =====
ROLLBACK;
SELECT COUNT(*) AS test_rows_left FROM couriers WHERE courier_id LIKE 'TEST%';
