-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE OFF

-- Validation: 'Y' if the courier is active, has no unfinished delivery and is rated well enough.
-- A courier with no ratings yet is allowed, otherwise new couriers could never start.
CREATE OR REPLACE FUNCTION fn_is_courier_eligible (
  p_courier_id IN couriers.courier_id%TYPE
) RETURN VARCHAR2 IS
  v_status couriers.current_status%TYPE;
  v_open   PLS_INTEGER;
BEGIN
  SELECT current_status INTO v_status FROM couriers WHERE courier_id = p_courier_id;

  SELECT COUNT(*) INTO v_open
    FROM deliveries
   WHERE courier_id = p_courier_id
     AND delivery_status <> cdads_pkg.c_delivered;

  IF v_status = cdads_pkg.c_active
     AND v_open = 0
     AND NVL(fn_courier_rating(p_courier_id), cdads_pkg.c_min_rating) >= cdads_pkg.c_min_rating
  THEN
    RETURN 'Y';
  END IF;
  RETURN 'N';
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN 'N';   -- an unknown courier is simply not eligible
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099, 'Could not check courier eligibility: ' || SQLERRM, TRUE);
END fn_is_courier_eligible;
/
SHOW ERRORS
