-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET SERVEROUTPUT ON
SET DEFINE OFF
SPOOL security_results.txt

CONNECT mihigo_admin/Mihigo@//localhost:1521/i_20252sen088_mihigo_cdads_db
SHOW CON_NAME

PROMPT === S1 injection: concatenated SQL is fooled, bound SQL is not ===
DECLARE
  v_input VARCHAR2(50) := q'[x' OR '1'='1]';
  v_count NUMBER;
BEGIN
  EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM couriers WHERE courier_id = ''' || v_input || '''' INTO v_count;
  DBMS_OUTPUT.PUT_LINE('UNSAFE (demonstration only) matched ' || v_count || ' rows');
  EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM couriers WHERE courier_id = :c' INTO v_count USING v_input;
  DBMS_OUTPUT.PUT_LINE('SAFE matched ' || v_count || ' rows (expected 0)');
END;
/

CONNECT cdads_employee/Employee_2026@//localhost:1521/i_20252sen088_mihigo_cdads_db
VARIABLE result REFCURSOR
PROMPT === S2 injection through the value: expected no rows ===
EXEC mihigo_admin.pr_find_deliveries(q'[x' OR '1'='1]', 'DELIVERY_ID', :result)
PRINT result
PROMPT === S3 injection through the sort column: expected ORA-20090 ===
EXEC mihigo_admin.pr_find_deliveries('x', 'delivery_id; DROP TABLE orders', :result)
PROMPT === P1 employee reads the audit log: expected ORA-00942 or ORA-41900 ===
SELECT * FROM mihigo_admin.audit_log;

CONNECT cdads_viewer/Viewer_2026@//localhost:1521/i_20252sen088_mihigo_cdads_db
SHOW USER
PROMPT === P2 viewer inserts: expected insufficient privileges ===
INSERT INTO mihigo_admin.couriers (courier_id) VALUES ('SEC_V1');
PROMPT === P3 viewer calls the package: expected PLS-00201 ===
EXEC mihigo_admin.cdads_pkg.update_status(1, 'Picked Up')
SPOOL OFF
