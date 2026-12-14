-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE OFF

-- Calculation: percentage of a courier's finished deliveries that were late.
CREATE OR REPLACE FUNCTION fn_delay_pct (
  p_courier_id IN couriers.courier_id%TYPE
) RETURN NUMBER IS
  v_id    couriers.courier_id%TYPE;
  v_late  PLS_INTEGER;
  v_total PLS_INTEGER;
BEGIN
  SELECT courier_id INTO v_id FROM couriers WHERE courier_id = p_courier_id;

  SELECT COUNT(CASE WHEN time_taken_mins > cdads_pkg.c_target_mins THEN 1 END), COUNT(*)
    INTO v_late, v_total
    FROM deliveries
   WHERE courier_id = p_courier_id
     AND delivery_status = cdads_pkg.c_delivered
     AND time_taken_mins IS NOT NULL;

  RETURN ROUND(100 * v_late / v_total, 2);
EXCEPTION
  WHEN ZERO_DIVIDE THEN
    RETURN NULL;   -- nothing delivered yet, so there is no percentage
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20020, 'Courier ' || p_courier_id || ' does not exist.');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099, 'Could not calculate the delay percentage: ' || SQLERRM, TRUE);
END fn_delay_pct;
/
SHOW ERRORS
