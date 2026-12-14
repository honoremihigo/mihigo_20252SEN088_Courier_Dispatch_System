-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE OFF

-- Activates or deactivates a courier and returns the previous status.
-- A courier with an unfinished delivery cannot be deactivated. The caller commits.
CREATE OR REPLACE PROCEDURE pr_set_courier_status (
  p_courier_id IN  couriers.courier_id%TYPE,
  p_new_status IN  couriers.current_status%TYPE,
  p_old_status OUT couriers.current_status%TYPE
) IS
  v_open       PLS_INTEGER;
  e_bad_status EXCEPTION;
  e_busy       EXCEPTION;
BEGIN
  SAVEPOINT sp_courier;

  IF p_new_status IS NULL
     OR p_new_status NOT IN (cdads_pkg.c_active, cdads_pkg.c_inactive) THEN
    RAISE e_bad_status;
  END IF;

  SELECT current_status INTO p_old_status
    FROM couriers
   WHERE courier_id = p_courier_id
     FOR UPDATE;

  IF p_new_status = cdads_pkg.c_inactive THEN
    SELECT COUNT(*) INTO v_open
      FROM deliveries
     WHERE courier_id = p_courier_id
       AND delivery_status <> cdads_pkg.c_delivered;
    IF v_open > 0 THEN
      RAISE e_busy;
    END IF;
  END IF;

  UPDATE couriers SET current_status = p_new_status WHERE courier_id = p_courier_id;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    ROLLBACK TO sp_courier;
    RAISE_APPLICATION_ERROR(-20050, 'Courier ' || p_courier_id || ' does not exist.');
  WHEN e_bad_status THEN
    ROLLBACK TO sp_courier;
    RAISE_APPLICATION_ERROR(-20051, 'Status must be Active or Inactive.');
  WHEN e_busy THEN
    ROLLBACK TO sp_courier;
    RAISE_APPLICATION_ERROR(-20052, 'Courier ' || p_courier_id || ' still has an unfinished delivery.');
  WHEN OTHERS THEN
    ROLLBACK TO sp_courier;
    RAISE_APPLICATION_ERROR(-20099, 'The courier status was not changed: ' || SQLERRM, TRUE);
END pr_set_courier_status;
/
SHOW ERRORS
