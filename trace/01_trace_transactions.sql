-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

-- Run as mihigo_admin in a fresh session. Each transaction gets its own trace file.
SET SERVEROUTPUT ON
SET DEFINE OFF

-- Transaction A: the daily workflow (a few single-row statements)
ALTER SESSION SET tracefile_identifier = 'cdads_txn_a';
SELECT value AS trace_file_a FROM v$diag_info WHERE name = 'Default Trace File';
EXEC DBMS_MONITOR.SESSION_TRACE_ENABLE(waits => TRUE)
DECLARE
  v_courier deliveries.courier_id%TYPE := 'TRACE_C1';
  v_id      deliveries.delivery_id%TYPE;
BEGIN
  INSERT INTO couriers (courier_id) VALUES ('TRACE_C1');
  INSERT INTO orders (order_id, order_date) VALUES ('TRACE_O1', TRUNC(SYSDATE));
  cdads_pkg.assign_courier('TRACE_O1', 'scooter', v_courier, v_id);
  cdads_pkg.update_status(v_id, 'Picked Up');
  cdads_pkg.update_status(v_id, 'Delivered', 50);
  ROLLBACK;
END;
/
EXEC DBMS_MONITOR.SESSION_TRACE_DISABLE

-- Transaction B: bulk processing of every courier
ALTER SESSION SET tracefile_identifier = 'cdads_txn_b';
SELECT value AS trace_file_b FROM v$diag_info WHERE name = 'Default Trace File';
EXEC DBMS_MONITOR.SESSION_TRACE_ENABLE(waits => TRUE)
DECLARE
  v_logged PLS_INTEGER;
BEGIN
  pr_refresh_performance(NULL, v_logged);
  DBMS_OUTPUT.PUT_LINE('Couriers logged: ' || v_logged);
  ROLLBACK;
END;
/
EXEC DBMS_MONITOR.SESSION_TRACE_DISABLE

/*
  Then, in Windows Command Prompt, from the project folder, using the two paths printed above:

  tkprof "<trace_file_a>" trace\txn_a_tkprof.txt sys=no waits=yes sort=prsela,exeela,fchela
  tkprof "<trace_file_b>" trace\txn_b_tkprof.txt sys=no waits=yes sort=prsela,exeela,fchela
*/
