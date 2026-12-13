-- Name: Hirwa Mihigo Honore
--Student ID: 20252SEN088
--Group: I
--Project Name: Courier Delivery Analytics and Dispatch System (CDADS)


-- Run each statement on its own (or the whole script with F5). Every statement marked REJECTED
-- must fail with the error shown. Take one screenshot per test showing the error and your PDB name:
--   SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;
SET ECHO ON
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, USER AS schema_user FROM dual;

PROMPT ===== 1. PRIMARY KEY: duplicate order_id =====
-- REJECTED. Expected: ORA-00001: unique constraint (...PK_ORDERS) violated
INSERT INTO orders (order_id, order_date) VALUES ('0xcdcd', DATE '2022-03-01');

PROMPT ===== 2. FOREIGN KEY: delivery for an order that does not exist =====
-- REJECTED. Expected: ORA-02291: integrity constraint (...FK_DELIVERIES_ORDERS) violated - parent key not found
INSERT INTO deliveries (order_id, courier_id, vehicle_type) VALUES ('NO_SUCH_ORDER', 'DEHRES17DEL01', 'scooter');

PROMPT ===== 3. NOT NULL: order without a date =====
-- REJECTED. Expected: ORA-01400: cannot insert NULL into ("...","ORDERS","ORDER_DATE")
INSERT INTO orders (order_id) VALUES ('TEST_NN');

PROMPT ===== 4. UNIQUE: a second delivery for an order that already has one =====
-- REJECTED. Expected: ORA-00001: unique constraint (...UQ_DELIVERIES_ORDER_ID) violated
INSERT INTO deliveries (order_id, courier_id, vehicle_type) VALUES ('0xcdcd', 'DEHRES17DEL01', 'motorcycle');

PROMPT ===== 5a. CHECK: rating above 5 =====
-- REJECTED. Expected: ORA-02290: check constraint (...CK_DELIVERIES_COURIER_RATING) violated
UPDATE deliveries SET courier_rating = 6 WHERE order_id = '0xcdcd';

PROMPT ===== 5b. CHECK: a Delivered delivery without time taken =====
-- REJECTED. Expected: ORA-02290: check constraint (...CK_DELIVERIES_STATUS_FLOW) violated
UPDATE deliveries SET time_taken_mins = NULL WHERE order_id = '0xcdcd';

PROMPT ===== 5c. CHECK: invalid status value =====
-- REJECTED. Expected: ORA-02290: check constraint (...CK_COURIERS_CURRENT_STATUS) violated
UPDATE couriers SET current_status = 'Retired' WHERE courier_id = 'DEHRES17DEL01';

PROMPT ===== 5d. CHECK: placeholder coordinates 0,0 (outside India) =====
-- REJECTED. Expected: ORA-02290: check constraint (...CK_ORDERS_PICKUP_LATITUDE) violated
INSERT INTO orders (order_id, order_date, pickup_latitude, pickup_longitude) VALUES ('TEST_CK1', DATE '2022-03-01', 0, 0);

PROMPT ===== 5e. CHECK: half-filled location =====
-- REJECTED. Expected: ORA-02290: check constraint (...CK_ORDERS_PICKUP_PAIR) violated
INSERT INTO orders (order_id, order_date, pickup_latitude) VALUES ('TEST_CK2', DATE '2022-03-01', 20.5);

PROMPT ===== 5f. CHECK: wrong time format =====
-- REJECTED. Expected: ORA-02290: check constraint (...CK_ORDERS_ORDER_TIME) violated
INSERT INTO orders (order_id, order_date, order_time) VALUES ('TEST_CK3', DATE '2022-03-01', '25:70');

PROMPT ===== 6. DEFAULT: a courier inserted without a status becomes Active (accepted, then undone) =====
INSERT INTO couriers (courier_id) VALUES ('TEST_COURIER_DEF');
SELECT courier_id, current_status FROM couriers WHERE courier_id = 'TEST_COURIER_DEF';
ROLLBACK;

PROMPT ===== 7. WITH CHECK OPTION view: cannot move a row out of the view =====
-- REJECTED. Expected: ORA-01402: view WITH CHECK OPTION where-clause violation
UPDATE vw_active_couriers SET current_status = 'Inactive' WHERE courier_id = 'DEHRES17DEL01';

ROLLBACK;

PROMPT ===== Constraint status (all must be ENABLED and VALIDATED, names must not start with SYS_C) =====
SELECT constraint_name,
       DECODE(constraint_type, 'P','PRIMARY KEY', 'R','FOREIGN KEY', 'U','UNIQUE', 'C','CHECK / NOT NULL') AS constraint_type,
       table_name, status, validated, generated
  FROM user_constraints
 WHERE table_name IN ('COURIERS','ORDERS','DELIVERIES','ALERTS','PERFORMANCE_LOG')
 ORDER BY table_name, constraint_type, constraint_name;
