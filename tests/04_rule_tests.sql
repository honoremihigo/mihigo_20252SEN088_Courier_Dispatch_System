-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

-- Run with F5 in SQL Developer, or @ in SQL*Plus.
SET SERVEROUTPUT ON
SET DEFINE OFF
SET LINESIZE 200
SPOOL rule_results.txt

PROMPT === T1-T3 WEEKDAY: insert, update, delete must all give ORA-20080 ===
CONNECT mihigo_admin/Mihigo@//localhost:1521/i_20252sen088_mihigo_cdads_db
UPDATE sec_clock SET test_date = DATE '2026-12-15';
COMMIT;
SHOW CON_NAME
SELECT fn_day_type AS day_type FROM dual;

CONNECT cdads_employee/Employee_2026@//localhost:1521/i_20252sen088_mihigo_cdads_db
SHOW USER
INSERT INTO mihigo_admin.couriers (courier_id) VALUES ('SEC_C1');
UPDATE mihigo_admin.couriers SET current_status = 'Inactive' WHERE courier_id = 'SEC_C1';
DELETE FROM mihigo_admin.couriers WHERE courier_id = 'SEC_C1';
ROLLBACK;

PROMPT === T4 WEEKEND: insert, update, delete must succeed ===
CONNECT mihigo_admin/Mihigo@//localhost:1521/i_20252sen088_mihigo_cdads_db
UPDATE sec_clock SET test_date = DATE '2026-12-19';
COMMIT;
SHOW CON_NAME
SELECT fn_day_type AS day_type FROM dual;

CONNECT cdads_employee/Employee_2026@//localhost:1521/i_20252sen088_mihigo_cdads_db
SHOW USER
INSERT INTO mihigo_admin.couriers (courier_id) VALUES ('SEC_C1');
UPDATE mihigo_admin.couriers SET current_status = 'Inactive' WHERE courier_id = 'SEC_C1';
DELETE FROM mihigo_admin.couriers WHERE courier_id = 'SEC_C1';
ROLLBACK;

PROMPT === T5 HOLIDAY on a Friday: insert must give ORA-20080 ===
CONNECT mihigo_admin/Mihigo@//localhost:1521/i_20252sen088_mihigo_cdads_db
UPDATE sec_clock SET test_date = DATE '2026-12-25';
COMMIT;
SHOW CON_NAME
SELECT fn_day_type AS day_type FROM dual;

CONNECT cdads_employee/Employee_2026@//localhost:1521/i_20252sen088_mihigo_cdads_db
SHOW USER
INSERT INTO mihigo_admin.couriers (courier_id) VALUES ('SEC_C2');

PROMPT === T6 HOLIDAY on a Saturday: insert must give ORA-20080 ===
CONNECT mihigo_admin/Mihigo@//localhost:1521/i_20252sen088_mihigo_cdads_db
UPDATE sec_clock SET test_date = DATE '2026-12-26';
COMMIT;
SHOW CON_NAME
SELECT fn_day_type AS day_type FROM dual;

CONNECT cdads_employee/Employee_2026@//localhost:1521/i_20252sen088_mihigo_cdads_db
SHOW USER
INSERT INTO mihigo_admin.couriers (courier_id) VALUES ('SEC_C3');

PROMPT === T7 compound trigger: the second statement must give ORA-20081 ===
CONNECT mihigo_admin/Mihigo@//localhost:1521/i_20252sen088_mihigo_cdads_db
UPDATE sec_clock SET test_date = NULL;
COMMIT;
INSERT INTO couriers (courier_id) VALUES ('SEC_C4');
INSERT INTO orders (order_id, order_date) VALUES ('SEC_O1', TRUNC(SYSDATE));
INSERT INTO orders (order_id, order_date) VALUES ('SEC_O2', TRUNC(SYSDATE));
INSERT INTO deliveries (order_id, courier_id, vehicle_type) VALUES ('SEC_O1', 'SEC_C4', 'scooter');
INSERT INTO deliveries (order_id, courier_id, vehicle_type) VALUES ('SEC_O2', 'SEC_C4', 'scooter');
ROLLBACK;

PROMPT === T8 audit log: every attempt above, with the user name ===
SELECT username, table_name, operation, action_result, details
  FROM audit_log ORDER BY audit_id DESC FETCH FIRST 20 ROWS ONLY;
SPOOL OFF
