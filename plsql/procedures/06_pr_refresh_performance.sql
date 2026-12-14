-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE OFF

-- Rebuilds PERFORMANCE_LOG for one courier, or for all couriers when p_courier_id is NULL.
-- Explicit cursor + BULK COLLECT + FORALL. The caller decides when to COMMIT.
CREATE OR REPLACE PROCEDURE pr_refresh_performance (
  p_courier_id IN  couriers.courier_id%TYPE DEFAULT NULL,
  p_logged     OUT PLS_INTEGER
) IS
  c_batch CONSTANT PLS_INTEGER := 500;

  CURSOR cur_couriers IS
    SELECT c.courier_id, fn_delay_pct(c.courier_id)
      FROM couriers c
     WHERE (p_courier_id IS NULL OR c.courier_id = p_courier_id)
       AND EXISTS (SELECT 1 FROM deliveries d
                    WHERE d.courier_id = c.courier_id
                      AND d.delivery_status = cdads_pkg.c_delivered
                      AND d.time_taken_mins IS NOT NULL);

  TYPE t_ids  IS TABLE OF couriers.courier_id%TYPE;
  TYPE t_pcts IS TABLE OF performance_log.average_delay_percentage%TYPE;
  v_ids    t_ids;
  v_pcts   t_pcts;
  v_exists PLS_INTEGER;
  e_unknown_courier EXCEPTION;
BEGIN
  SAVEPOINT sp_refresh;
  p_logged := 0;

  IF p_courier_id IS NOT NULL THEN
    SELECT COUNT(*) INTO v_exists FROM couriers WHERE courier_id = p_courier_id;
    IF v_exists = 0 THEN
      RAISE e_unknown_courier;
    END IF;
  END IF;

  OPEN cur_couriers;
  LOOP
    FETCH cur_couriers BULK COLLECT INTO v_ids, v_pcts LIMIT c_batch;
    EXIT WHEN v_ids.COUNT = 0;

    FORALL i IN 1 .. v_ids.COUNT
      DELETE FROM performance_log WHERE courier_id = v_ids(i);

    FORALL i IN 1 .. v_ids.COUNT
      INSERT INTO performance_log (courier_id, average_delay_percentage)
      VALUES (v_ids(i), v_pcts(i));

    p_logged := p_logged + v_ids.COUNT;
  END LOOP;
  CLOSE cur_couriers;
EXCEPTION
  WHEN e_unknown_courier THEN
    ROLLBACK TO sp_refresh;
    RAISE_APPLICATION_ERROR(-20041, 'Courier ' || p_courier_id || ' does not exist.');
  WHEN OTHERS THEN
    IF cur_couriers%ISOPEN THEN
      CLOSE cur_couriers;
    END IF;
    ROLLBACK TO sp_refresh;
    RAISE_APPLICATION_ERROR(-20040, 'Performance log was not refreshed: ' || SQLERRM, TRUE);
END pr_refresh_performance;
/
SHOW ERRORS
