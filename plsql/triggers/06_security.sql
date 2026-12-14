-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE OFF

-- Safe search. The value is a bind variable; a column name cannot be bound,
-- so the sort column is checked against a fixed list.
CREATE OR REPLACE PROCEDURE pr_find_deliveries (
  p_courier_id IN  deliveries.courier_id%TYPE,
  p_sort_by    IN  VARCHAR2,
  p_result     OUT SYS_REFCURSOR
) IS
  v_sort     VARCHAR2(128);
  e_bad_sort EXCEPTION;
BEGIN
  IF p_sort_by IS NULL
     OR UPPER(p_sort_by) NOT IN ('DELIVERY_ID', 'DELIVERY_STATUS', 'TIME_TAKEN_MINS') THEN
    RAISE e_bad_sort;
  END IF;
  v_sort := UPPER(p_sort_by);

  OPEN p_result FOR
    'SELECT delivery_id, delivery_status, time_taken_mins FROM deliveries ' ||
    'WHERE courier_id = :courier ORDER BY ' || v_sort
    USING p_courier_id;
EXCEPTION
  WHEN e_bad_sort THEN
    RAISE_APPLICATION_ERROR(-20090, 'You cannot sort by that column.');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099, 'The search failed: ' || SQLERRM, TRUE);
END pr_find_deliveries;
/
SHOW ERRORS

-- Least privilege: two roles and one test user for each (lab passwords only).
CREATE ROLE cdads_employee_role;
CREATE ROLE cdads_viewer_role;

GRANT SELECT, INSERT, UPDATE, DELETE ON couriers   TO cdads_employee_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON orders     TO cdads_employee_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON deliveries TO cdads_employee_role;
GRANT SELECT ON alerts              TO cdads_employee_role;
GRANT SELECT ON performance_log     TO cdads_employee_role;
GRANT EXECUTE ON cdads_pkg          TO cdads_employee_role;
GRANT EXECUTE ON pr_find_deliveries TO cdads_employee_role;

GRANT SELECT ON couriers   TO cdads_viewer_role;
GRANT SELECT ON orders     TO cdads_viewer_role;
GRANT SELECT ON deliveries TO cdads_viewer_role;

CREATE USER cdads_employee IDENTIFIED BY "Employee_2026";
CREATE USER cdads_viewer   IDENTIFIED BY "Viewer_2026";
GRANT CREATE SESSION, cdads_employee_role TO cdads_employee;
GRANT CREATE SESSION, cdads_viewer_role   TO cdads_viewer;
