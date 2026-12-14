-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET SERVEROUTPUT ON
SET DEFINE OFF
SPOOL transaction_results.txt
SHOW CON_NAME

-- PART A: a failure half-way must leave the data unchanged.
-- This temporary trigger makes the alert insert fail AFTER the delivery was updated.
CREATE OR REPLACE TRIGGER trg_test_fail BEFORE INSERT ON alerts
BEGIN
  RAISE_APPLICATION_ERROR(-20999, 'Forced failure for the rollback test');
END;
/

DECLARE
  v_id     deliveries.delivery_id%TYPE;
  v_status deliveries.delivery_status%TYPE;
BEGIN
  INSERT INTO couriers (courier_id) VALUES ('TEST_TX');
  INSERT INTO orders (order_id, order_date) VALUES ('TEST_TX', TRUNC(SYSDATE));
  INSERT INTO deliveries (order_id, courier_id, vehicle_type, delivery_status, pickup_time)
  VALUES ('TEST_TX', 'TEST_TX', 'scooter', 'Picked Up', SYSDATE)
  RETURNING delivery_id INTO v_id;

  BEGIN
    cdads_pkg.update_status(v_id, 'Delivered', 50);   -- late, so it tries to alert
  EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Error raised: ' || SQLERRM);
  END;

  SELECT delivery_status INTO v_status FROM deliveries WHERE delivery_id = v_id;
  DBMS_OUTPUT.PUT_LINE('Status after failure: ' || v_status || ' (expected Picked Up)');
  ROLLBACK;
END;
/
DROP TRIGGER trg_test_fail;

-- PART B: the caller owns the COMMIT.
INSERT INTO couriers (courier_id) VALUES ('TEST_TX');
INSERT INTO orders (order_id, order_date) VALUES ('TEST_TX', TRUNC(SYSDATE));
DECLARE
  v_courier deliveries.courier_id%TYPE := 'TEST_TX';
  v_id      deliveries.delivery_id%TYPE;
BEGIN
  cdads_pkg.assign_courier('TEST_TX', 'scooter', v_courier, v_id);
  COMMIT;
END;
/
ROLLBACK;
SELECT COUNT(*) AS rows_after_commit FROM deliveries WHERE order_id = 'TEST_TX';  -- expected 1

-- Remove the committed test rows.
DELETE FROM deliveries WHERE order_id = 'TEST_TX';
DELETE FROM orders WHERE order_id = 'TEST_TX';
DELETE FROM couriers WHERE courier_id = 'TEST_TX';
COMMIT;
SPOOL OFF
