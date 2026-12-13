-- Name: Hirwa Mihigo Honore
--Student ID: 20252SEN088
--Group: I
--Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE ON
-- Change CDADS_INDEX to your index tablespace name:
DEFINE idx_ts = CDADS_IDX

-- Run after 07_load_tables.sql. Take a screenshot of each plan (and your PDB name).
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'DELIVERIES');

PROMPT ===== BEFORE: no index on courier_id (expect TABLE ACCESS FULL on DELIVERIES) =====
DROP INDEX idx_deliveries_courier_status;
EXPLAIN PLAN SET STATEMENT_ID = 'before_idx' FOR
SELECT delivery_id, order_id, time_taken_mins
  FROM deliveries
 WHERE courier_id = 'DEHRES17DEL01' AND delivery_status = 'Delivered';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'before_idx', 'BASIC +COST +ROWS'));

PROMPT ===== AFTER: create the composite index (expect INDEX RANGE SCAN idx_deliveries_courier_status) =====
CREATE INDEX idx_deliveries_courier_status ON deliveries (courier_id, delivery_status) TABLESPACE &idx_ts;
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'DELIVERIES');
EXPLAIN PLAN SET STATEMENT_ID = 'after_idx' FOR
SELECT delivery_id, order_id, time_taken_mins
  FROM deliveries
 WHERE courier_id = 'DEHRES17DEL01' AND delivery_status = 'Delivered';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'after_idx', 'BASIC +COST +ROWS'));
