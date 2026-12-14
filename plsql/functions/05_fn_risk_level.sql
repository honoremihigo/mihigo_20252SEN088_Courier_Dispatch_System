-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE OFF

-- Calculation: risk level for a delivery time. NULL means it was on time.
CREATE OR REPLACE FUNCTION fn_risk_level (
  p_mins IN deliveries.time_taken_mins%TYPE
) RETURN VARCHAR2 IS
  e_bad_time EXCEPTION;
BEGIN
  IF p_mins IS NULL OR p_mins < 1 THEN
    RAISE e_bad_time;
  END IF;

  IF p_mins <= cdads_pkg.c_target_mins THEN
    RETURN NULL;
  ELSIF p_mins <= cdads_pkg.c_target_mins + cdads_pkg.c_high_extra THEN
    RETURN cdads_pkg.c_risk_medium;
  END IF;
  RETURN cdads_pkg.c_risk_high;
EXCEPTION
  WHEN e_bad_time THEN
    RAISE_APPLICATION_ERROR(-20060, 'Delivery time must be at least 1 minute.');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099, 'Could not work out the risk level: ' || SQLERRM, TRUE);
END fn_risk_level;
/
SHOW ERRORS
