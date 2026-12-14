-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY cdads_pkg AS

  -- PRIVATE: only update_status may create delay alerts.
  PROCEDURE raise_delay_alert (
    p_delivery_id IN deliveries.delivery_id%TYPE,
    p_time_taken  IN deliveries.time_taken_mins%TYPE
  ) IS
    v_risk alerts.risk_level%TYPE;
  BEGIN
    v_risk := fn_risk_level(p_time_taken);
    IF v_risk IS NULL THEN
      RETURN;   -- on time, so no alert
    END IF;

    INSERT INTO alerts (delivery_id, risk_level, alert_message)
    VALUES (p_delivery_id, v_risk,
            'Delivery took ' || p_time_taken || ' minutes (target ' || c_target_mins || ').');
  EXCEPTION
    WHEN OTHERS THEN
      RAISE_APPLICATION_ERROR(-20030, 'The delay alert could not be saved: ' || SQLERRM, TRUE);
  END raise_delay_alert;

  PROCEDURE assign_courier (
    p_order_id     IN     deliveries.order_id%TYPE,
    p_vehicle_type IN     deliveries.vehicle_type%TYPE,
    p_courier_id   IN OUT deliveries.courier_id%TYPE,
    p_delivery_id  OUT    deliveries.delivery_id%TYPE
  ) IS
    v_order_id orders.order_id%TYPE;
    v_count    PLS_INTEGER;
    e_no_order       EXCEPTION;
    e_has_delivery   EXCEPTION;
    e_no_courier     EXCEPTION;
    e_not_eligible   EXCEPTION;
    e_none_available EXCEPTION;
    e_null_value     EXCEPTION;
    e_too_long       EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_null_value, -1400);
    PRAGMA EXCEPTION_INIT(e_too_long, -12899);
  BEGIN
    SAVEPOINT sp_assign;

    -- Locking the order stops two dispatchers assigning it at the same time.
    BEGIN
      SELECT order_id INTO v_order_id FROM orders WHERE order_id = p_order_id FOR UPDATE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN RAISE e_no_order;
    END;

    SELECT COUNT(*) INTO v_count FROM deliveries WHERE order_id = p_order_id;
    IF v_count > 0 THEN
      RAISE e_has_delivery;
    END IF;

    IF p_courier_id IS NULL THEN
      -- Best rated courier who is active and free.
      BEGIN
        SELECT courier_id INTO p_courier_id
          FROM (SELECT c.courier_id
                  FROM couriers c
                  LEFT JOIN deliveries d ON d.courier_id = c.courier_id
                 WHERE c.current_status = c_active
                 GROUP BY c.courier_id
                HAVING COUNT(CASE WHEN d.delivery_status <> c_delivered THEN 1 END) = 0
                   AND NVL(AVG(d.courier_rating), c_min_rating) >= c_min_rating
                 ORDER BY AVG(d.courier_rating) DESC NULLS LAST, c.courier_id)
         WHERE ROWNUM = 1;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN RAISE e_none_available;
      END;
    END IF;

    -- Lock the courier, then check again while nobody else can give them work.
    BEGIN
      SELECT COUNT(*) INTO v_count FROM couriers WHERE courier_id = p_courier_id;
      IF v_count = 0 THEN
        RAISE e_no_courier;
      END IF;
      FOR r IN (SELECT courier_id FROM couriers WHERE courier_id = p_courier_id FOR UPDATE) LOOP
        IF fn_is_courier_eligible(r.courier_id) = 'N' THEN
          RAISE e_not_eligible;
        END IF;
      END LOOP;
    END;

    INSERT INTO deliveries (order_id, courier_id, vehicle_type, delivery_status)
    VALUES (p_order_id, p_courier_id, p_vehicle_type, c_assigned)
    RETURNING delivery_id INTO p_delivery_id;
  EXCEPTION
    WHEN e_no_order THEN
      ROLLBACK TO sp_assign;
      RAISE_APPLICATION_ERROR(-20001, 'Order ' || p_order_id || ' does not exist.');
    WHEN e_has_delivery THEN
      ROLLBACK TO sp_assign;
      RAISE_APPLICATION_ERROR(-20002, 'Order ' || p_order_id || ' already has a delivery.');
    WHEN e_not_eligible THEN
      ROLLBACK TO sp_assign;
      RAISE_APPLICATION_ERROR(-20003, 'Courier ' || p_courier_id || ' is inactive, busy or rated too low.');
    WHEN e_no_courier THEN
      ROLLBACK TO sp_assign;
      RAISE_APPLICATION_ERROR(-20004, 'Courier ' || p_courier_id || ' does not exist.');
    WHEN e_none_available THEN
      ROLLBACK TO sp_assign;
      RAISE_APPLICATION_ERROR(-20005, 'No courier is available right now.');
    WHEN e_null_value OR e_too_long THEN
      ROLLBACK TO sp_assign;
      RAISE_APPLICATION_ERROR(-20006, 'The vehicle type is missing or too long.');
    WHEN OTHERS THEN
      ROLLBACK TO sp_assign;
      IF SQLCODE BETWEEN -20999 AND -20000 THEN
        RAISE;
      END IF;
      RAISE_APPLICATION_ERROR(-20099, 'The courier was not assigned: ' || SQLERRM, TRUE);
  END assign_courier;

  PROCEDURE update_status (
    p_delivery_id IN deliveries.delivery_id%TYPE,
    p_new_status  IN deliveries.delivery_status%TYPE,
    p_time_taken  IN deliveries.time_taken_mins%TYPE DEFAULT NULL
  ) IS
    v_old deliveries.delivery_status%TYPE;
    e_bad_change EXCEPTION;
    e_bad_time   EXCEPTION;
  BEGIN
    SAVEPOINT sp_status;

    SELECT delivery_status INTO v_old
      FROM deliveries
     WHERE delivery_id = p_delivery_id
       FOR UPDATE;

    IF v_old = c_assigned AND p_new_status = c_picked THEN
      UPDATE deliveries
         SET delivery_status = c_picked, pickup_time = SYSDATE
       WHERE delivery_id = p_delivery_id;
    ELSIF v_old = c_picked AND p_new_status = c_delivered THEN
      IF p_time_taken IS NULL OR p_time_taken NOT BETWEEN 1 AND 999 THEN
        RAISE e_bad_time;
      END IF;
      -- The status change and the alert succeed or fail together.
      UPDATE deliveries
         SET delivery_status = c_delivered, time_taken_mins = p_time_taken
       WHERE delivery_id = p_delivery_id;
      raise_delay_alert(p_delivery_id, p_time_taken);
    ELSE
      RAISE e_bad_change;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      ROLLBACK TO sp_status;
      RAISE_APPLICATION_ERROR(-20010, 'Delivery ' || p_delivery_id || ' does not exist.');
    WHEN e_bad_change THEN
      ROLLBACK TO sp_status;
      RAISE_APPLICATION_ERROR(-20011, 'A delivery cannot go from ' || v_old || ' to ' || p_new_status || '.');
    WHEN e_bad_time THEN
      ROLLBACK TO sp_status;
      RAISE_APPLICATION_ERROR(-20012, 'Time taken must be between 1 and 999 minutes.');
    WHEN OTHERS THEN
      ROLLBACK TO sp_status;
      IF SQLCODE BETWEEN -20999 AND -20000 THEN
        RAISE;
      END IF;
      RAISE_APPLICATION_ERROR(-20099, 'The status was not updated: ' || SQLERRM, TRUE);
  END update_status;

END cdads_pkg;
/
SHOW ERRORS
