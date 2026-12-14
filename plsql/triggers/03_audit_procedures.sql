-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE OFF

-- Autonomous: the audit row is committed on its own, so it survives when the change is cancelled.
CREATE OR REPLACE PROCEDURE pr_write_audit (
  p_table     IN audit_log.table_name%TYPE,
  p_operation IN audit_log.operation%TYPE,
  p_result    IN audit_log.action_result%TYPE,
  p_details   IN audit_log.details%TYPE
) IS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO audit_log (username, table_name, operation, action_result, details)
  VALUES (SYS_CONTEXT('USERENV', 'SESSION_USER'), p_table, p_operation, p_result, p_details);
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE_APPLICATION_ERROR(-20084, 'The audit log could not be written: ' || SQLERRM, TRUE);
END pr_write_audit;
/
SHOW ERRORS

-- The single place where the weekday and holiday rule lives. All triggers call it.
CREATE OR REPLACE PROCEDURE pr_check_dml (
  p_table     IN audit_log.table_name%TYPE,
  p_operation IN audit_log.operation%TYPE
) IS
  v_day VARCHAR2(10);
BEGIN
  v_day := fn_day_type;

  -- The schema owner is the administrator, not an employee.
  IF SYS_CONTEXT('USERENV', 'SESSION_USER') = $$PLSQL_UNIT_OWNER THEN
    pr_write_audit(p_table, p_operation, 'ALLOWED', 'Administrator, day type ' || v_day);
    RETURN;
  END IF;

  IF v_day IN ('WEEKDAY', 'HOLIDAY') THEN
    pr_write_audit(p_table, p_operation, 'DENIED', 'Day type ' || v_day);
    RAISE_APPLICATION_ERROR(-20080, p_operation || ' on ' || p_table || ' is not allowed today (' ||
      LOWER(v_day) || '). Employees can change data only on weekends that are not public holidays.');
  END IF;

  pr_write_audit(p_table, p_operation, 'ALLOWED', 'Day type ' || v_day);
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE = -20080 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20082, 'Security check failed, so the change was blocked: ' || SQLERRM, TRUE);
END pr_check_dml;
/
SHOW ERRORS
