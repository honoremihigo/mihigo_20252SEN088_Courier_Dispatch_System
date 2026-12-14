-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE OFF

-- Lookup: average rating of a courier. NULL means no ratings yet.
CREATE OR REPLACE FUNCTION fn_courier_rating (
  p_courier_id IN couriers.courier_id%TYPE
) RETURN NUMBER IS
  v_id     couriers.courier_id%TYPE;
  v_rating NUMBER;
BEGIN
  SELECT courier_id INTO v_id FROM couriers WHERE courier_id = p_courier_id;

  SELECT ROUND(AVG(courier_rating), 2) INTO v_rating
    FROM deliveries
   WHERE courier_id = p_courier_id;

  RETURN v_rating;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20020, 'Courier ' || p_courier_id || ' does not exist.');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099, 'Could not read the courier rating: ' || SQLERRM, TRUE);
END fn_courier_rating;
/
SHOW ERRORS
