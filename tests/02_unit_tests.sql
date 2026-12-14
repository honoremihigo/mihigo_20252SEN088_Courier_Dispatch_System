-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET SERVEROUTPUT ON
SET DEFINE OFF
SET LINESIZE 200
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';
SPOOL test_results.txt
SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI') AS run_at FROM dual;

-- All test rows start with TEST_ and are rolled back at the end.
DECLARE
  v_courier  deliveries.courier_id%TYPE;
  v_id       deliveries.delivery_id%TYPE;
  v_d1       deliveries.delivery_id%TYPE;
  v_d2       deliveries.delivery_id%TYPE;
  v_b        deliveries.delivery_id%TYPE;
  v_n        PLS_INTEGER;
  v_text     VARCHAR2(100);
  v_pass     PLS_INTEGER := 0;
  v_fail     PLS_INTEGER := 0;

  PROCEDURE p_check (p_test VARCHAR2, p_expected VARCHAR2, p_actual VARCHAR2) IS
    v_result VARCHAR2(4) := 'FAIL';
  BEGIN
    IF NVL(p_expected, 'NULL') = NVL(p_actual, 'NULL') THEN
      v_result := 'PASS';
      v_pass := v_pass + 1;
    ELSE
      v_fail := v_fail + 1;
    END IF;
    DBMS_OUTPUT.PUT_LINE(v_result || ' | ' || p_test || ' | expected ' ||
                         NVL(p_expected, 'NULL') || ' | actual ' || NVL(p_actual, 'NULL'));
  END p_check;

  PROCEDURE p_history (p_order VARCHAR2, p_courier VARCHAR2, p_status VARCHAR2,
                       p_rating NUMBER, p_mins NUMBER, p_delivery OUT NUMBER) IS
  BEGIN
    INSERT INTO orders (order_id, order_date) VALUES (p_order, TRUNC(SYSDATE));
    INSERT INTO deliveries (order_id, courier_id, vehicle_type, courier_rating,
                            delivery_status, pickup_time, time_taken_mins)
    VALUES (p_order, p_courier, 'scooter', p_rating, p_status, SYSDATE, p_mins)
    RETURNING delivery_id INTO p_delivery;
  END p_history;

  -- Calls assign_courier and reports the error code, or OK.
  PROCEDURE p_try_assign (p_test VARCHAR2, p_expected VARCHAR2, p_order VARCHAR2,
                          p_courier VARCHAR2, p_vehicle VARCHAR2 DEFAULT 'scooter') IS
    v_c deliveries.courier_id%TYPE := p_courier;
    v_d deliveries.delivery_id%TYPE;
  BEGIN
    cdads_pkg.assign_courier(p_order, p_vehicle, v_c, v_d);
    p_check(p_test, p_expected, 'OK');
  EXCEPTION
    WHEN OTHERS THEN p_check(p_test, p_expected, 'ORA' || SQLCODE);
  END p_try_assign;

  PROCEDURE p_try_status (p_test VARCHAR2, p_expected VARCHAR2, p_delivery NUMBER,
                          p_status VARCHAR2, p_mins NUMBER DEFAULT NULL) IS
  BEGIN
    cdads_pkg.update_status(p_delivery, p_status, p_mins);
    p_check(p_test, p_expected, 'OK');
  EXCEPTION
    WHEN OTHERS THEN p_check(p_test, p_expected, 'ORA' || SQLCODE);
  END p_try_status;

  PROCEDURE p_try_courier (p_test VARCHAR2, p_expected VARCHAR2,
                           p_courier VARCHAR2, p_status VARCHAR2) IS
    v_old couriers.current_status%TYPE;
  BEGIN
    pr_set_courier_status(p_courier, p_status, v_old);
    p_check(p_test, p_expected, 'OK');
  EXCEPTION
    WHEN OTHERS THEN p_check(p_test, p_expected, 'ORA' || SQLCODE);
  END p_try_courier;

  -- Boundary rule: which alert does a delivery of p_mins minutes create?
  PROCEDURE p_boundary (p_test VARCHAR2, p_order VARCHAR2, p_mins NUMBER, p_expected VARCHAR2) IS
    v_del  deliveries.delivery_id%TYPE;
    v_risk alerts.risk_level%TYPE;
  BEGIN
    p_history(p_order, 'TEST_C8', 'Picked Up', NULL, NULL, v_del);
    cdads_pkg.update_status(v_del, 'Delivered', p_mins);
    SELECT MAX(risk_level) INTO v_risk FROM alerts WHERE delivery_id = v_del;
    p_check(p_test, p_expected, NVL(v_risk, 'none'));
  END p_boundary;
BEGIN
  SAVEPOINT sp_tests;

  FOR i IN 1 .. 8 LOOP
    INSERT INTO couriers (courier_id, current_status)
    VALUES ('TEST_C' || i, CASE WHEN i = 2 THEN 'Inactive' ELSE 'Active' END);
  END LOOP;
  FOR i IN 1 .. 8 LOOP
    INSERT INTO orders (order_id, order_date) VALUES ('TEST_O' || i, TRUNC(SYSDATE));
  END LOOP;
  p_history('TEST_H1', 'TEST_C1', 'Delivered', 4.8, 20, v_id);
  p_history('TEST_H2', 'TEST_C1', 'Delivered', 4.8, 40, v_id);
  p_history('TEST_H3', 'TEST_C3', 'Delivered', 3.4, 20, v_id);
  p_history('TEST_H4', 'TEST_C4', 'Delivered', 3.5, 20, v_id);
  p_history('TEST_H5', 'TEST_C5', 'Assigned', NULL, NULL, v_id);

  -- Functions
  p_check('F01 rating, normal', '4.8', TO_CHAR(fn_courier_rating('TEST_C1')));
  p_check('F02 rating, no history', NULL, TO_CHAR(fn_courier_rating('TEST_C7')));
  BEGIN
    v_text := TO_CHAR(fn_courier_rating('NOBODY'));
    p_check('F03 rating, unknown courier', 'ORA-20020', 'OK');
  EXCEPTION
    WHEN OTHERS THEN p_check('F03 rating, unknown courier', 'ORA-20020', 'ORA' || SQLCODE);
  END;
  p_check('F04 eligible, normal', 'Y', fn_is_courier_eligible('TEST_C1'));
  p_check('F05 eligible, rating exactly 3.5', 'Y', fn_is_courier_eligible('TEST_C4'));
  p_check('F06 eligible, rating 3.4', 'N', fn_is_courier_eligible('TEST_C3'));
  p_check('F07 eligible, inactive', 'N', fn_is_courier_eligible('TEST_C2'));
  p_check('F08 eligible, busy', 'N', fn_is_courier_eligible('TEST_C5'));
  p_check('F09 eligible, unknown', 'N', fn_is_courier_eligible('NOBODY'));
  p_check('F10 delay pct, 1 of 2 late', '50', TO_CHAR(fn_delay_pct('TEST_C1')));
  p_check('F11 delay pct, no history', NULL, TO_CHAR(fn_delay_pct('TEST_C7')));
  BEGIN
    v_text := TO_CHAR(fn_delay_pct('NOBODY'));
    p_check('F12 delay pct, unknown courier', 'ORA-20020', 'OK');
  EXCEPTION
    WHEN OTHERS THEN p_check('F12 delay pct, unknown courier', 'ORA-20020', 'ORA' || SQLCODE);
  END;

  p_check('F13 risk, on time (30)', NULL, fn_risk_level(30));
  p_check('F14 risk, just late (31)', 'Medium', fn_risk_level(31));
  p_check('F15 risk, very late (46)', 'High', fn_risk_level(46));
  BEGIN
    v_text := fn_risk_level(0);
    p_check('F16 risk, invalid time', 'ORA-20060', 'OK');
  EXCEPTION
    WHEN OTHERS THEN p_check('F16 risk, invalid time', 'ORA-20060', 'ORA' || SQLCODE);
  END;

  -- assign_courier
  v_courier := 'TEST_C1';
  cdads_pkg.assign_courier('TEST_O1', 'scooter', v_courier, v_d1);
  p_check('A01 assign named courier', 'Y', CASE WHEN v_d1 IS NOT NULL THEN 'Y' ELSE 'N' END);
  p_try_assign('A02 rating exactly 3.5', 'OK', 'TEST_O3', 'TEST_C4');
  v_courier := NULL;
  cdads_pkg.assign_courier('TEST_O2', 'scooter', v_courier, v_d2);
  p_check('A03 system picks a courier (IN OUT)', 'Y', CASE WHEN v_courier IS NOT NULL THEN 'Y' ELSE 'N' END);
  p_try_assign('A04 unknown order', 'ORA-20001', 'NO_ORDER', 'TEST_C7');
  p_try_assign('A05 order already assigned', 'ORA-20002', 'TEST_O1', 'TEST_C7');
  p_try_assign('A06 rating too low', 'ORA-20003', 'TEST_O8', 'TEST_C3');
  p_try_assign('A07 inactive courier', 'ORA-20003', 'TEST_O8', 'TEST_C2');
  p_try_assign('A08 busy courier', 'ORA-20003', 'TEST_O8', 'TEST_C5');
  p_try_assign('A09 unknown courier', 'ORA-20004', 'TEST_O8', 'NOBODY');
  p_try_assign('A10 missing vehicle type', 'ORA-20006', 'TEST_O8', NULL, NULL);

  -- update_status
  p_try_status('U01 skip Picked Up', 'ORA-20011', v_d2, 'Delivered', 10);
  p_try_status('U02 Assigned to Picked Up', 'OK', v_d1, 'Picked Up');
  p_try_status('U03 no time given', 'ORA-20012', v_d1, 'Delivered');
  p_try_status('U04 time 0', 'ORA-20012', v_d1, 'Delivered', 0);
  p_try_status('U05 Picked Up to Delivered', 'OK', v_d1, 'Delivered', 25);
  p_try_status('U06 change a finished delivery', 'ORA-20011', v_d1, 'Picked Up');
  p_try_status('U07 unknown delivery', 'ORA-20010', -1, 'Picked Up');
  p_boundary('B01 30 minutes', 'TEST_B1', 30, 'none');
  p_boundary('B02 31 minutes', 'TEST_B2', 31, 'Medium');
  p_boundary('B03 45 minutes', 'TEST_B3', 45, 'Medium');
  p_boundary('B04 46 minutes', 'TEST_B4', 46, 'High');

  -- pr_refresh_performance (explicit cursor, BULK COLLECT, FORALL)
  pr_refresh_performance('TEST_C1', v_n);
  p_check('P01 courier with history', '1', TO_CHAR(v_n));
  SELECT TO_CHAR(MAX(average_delay_percentage)) INTO v_text
    FROM performance_log WHERE courier_id = 'TEST_C1';
  p_check('P02 logged value, 1 of 3 late', '33.33', v_text);
  pr_refresh_performance('TEST_C7', v_n);
  p_check('P03 courier with no history', '0', TO_CHAR(v_n));
  BEGIN
    pr_refresh_performance('NOBODY', v_n);
    p_check('P04 unknown courier', 'ORA-20041', 'OK');
  EXCEPTION
    WHEN OTHERS THEN p_check('P04 unknown courier', 'ORA-20041', 'ORA' || SQLCODE);
  END;

  -- pr_set_courier_status
  pr_set_courier_status('TEST_C3', 'Inactive', v_text);
  p_check('S01 deactivate, old status returned', 'Active', v_text);
  pr_set_courier_status('TEST_C3', 'Active', v_text);
  p_check('S02 reactivate, old status returned', 'Inactive', v_text);
  p_try_courier('S03 busy courier', 'ORA-20052', 'TEST_C5', 'Inactive');
  p_try_courier('S04 invalid status', 'ORA-20051', 'TEST_C3', 'Sleeping');
  p_try_courier('S05 unknown courier', 'ORA-20050', 'NOBODY', 'Inactive');

  -- Nobody active: undone by the final rollback.
  UPDATE couriers SET current_status = 'Inactive';
  p_try_assign('A11 no courier available', 'ORA-20005', 'TEST_O8', NULL);

  DBMS_OUTPUT.PUT_LINE('TOTAL: ' || v_pass || ' passed, ' || v_fail || ' failed');
  ROLLBACK TO sp_tests;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO sp_tests;
    DBMS_OUTPUT.PUT_LINE('TEST RUN STOPPED: ' || SQLERRM);
    DBMS_OUTPUT.PUT_LINE(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE);
END;
/
SPOOL OFF
