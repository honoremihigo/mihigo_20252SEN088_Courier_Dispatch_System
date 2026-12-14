-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE OFF

-- Compound trigger: the day rule, plus "a courier has at most one unfinished delivery".
-- A row trigger cannot query DELIVERIES while it is changing (ORA-04091), so the courier
-- ids are collected row by row and checked once, after the statement.
CREATE OR REPLACE TRIGGER trg_deliveries_secure
FOR INSERT OR UPDATE OR DELETE ON deliveries
COMPOUND TRIGGER
  TYPE t_ids IS TABLE OF PLS_INTEGER INDEX BY deliveries.courier_id%TYPE;
  v_couriers  t_ids;
  v_operation audit_log.operation%TYPE;

  BEFORE STATEMENT IS
  BEGIN
    v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
    pr_check_dml('DELIVERIES', v_operation);
  END BEFORE STATEMENT;

  AFTER EACH ROW IS
  BEGIN
    IF :NEW.courier_id IS NOT NULL AND :NEW.delivery_status <> cdads_pkg.c_delivered THEN
      v_couriers(:NEW.courier_id) := 1;
    END IF;
  END AFTER EACH ROW;

  AFTER STATEMENT IS
    v_key  deliveries.courier_id%TYPE := v_couriers.FIRST;
    v_open PLS_INTEGER;
  BEGIN
    WHILE v_key IS NOT NULL LOOP
      SELECT COUNT(*) INTO v_open
        FROM deliveries
       WHERE courier_id = v_key AND delivery_status <> cdads_pkg.c_delivered;
      IF v_open > 1 THEN
        pr_write_audit('DELIVERIES', v_operation, 'DENIED', 'Second unfinished delivery for ' || v_key);
        RAISE_APPLICATION_ERROR(-20081, 'Courier ' || v_key || ' already has an unfinished delivery.');
      END IF;
      v_key := v_couriers.NEXT(v_key);
    END LOOP;
  END AFTER STATEMENT;
END trg_deliveries_secure;
/
SHOW ERRORS
