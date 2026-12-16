# Data dictionary: CDADS Oracle tables (Phase IV)

This file extends the Phase II dictionary with Oracle data types, constraints, table justifications and the foreign-key decisions. It matches the scripts in `database/ddl/` and the ERD in `erd.png` (source: `erd.dot`).

**Design summary.** Five tables in 3NF: COURIERS, ORDERS, DELIVERIES (loaded from the Zomato data) and ALERTS, PERFORMANCE_LOG (filled later by PL/SQL, so they start empty). The tables, columns and relationships come from the Phase 0 proposal and the swimlane diagram. Eight raw columns are not stored (see the Phase II mapping).

## 1. Why each table exists

| Table | Purpose (real-world thing it stores) | Normalization (3NF) | Primary key choice |
|---|---|---|---|
| COURIERS | A delivery partner. | The only non-key column, `current_status`, depends on the courier alone, so there is no transitive dependency. The table was created to remove the courier that repeats on all 45,584 source rows (order determines courier, courier determines status). | Natural: the courier code is permanent, unique and already used by the data. |
| ORDERS | One customer delivery request: when it was placed, the pickup and the drop-off. | Every column depends on `order_id` alone. The data has no restaurant attributes (no name or ID), so the pickup coordinates describe the order and no dependency between non-key columns exists. | Natural: the raw order code, unique in every row. |
| DELIVERIES | The fulfilment of one order by one courier: vehicle, rating, status and times. | Every column depends on `delivery_id`; `order_id` is a second candidate key (unique). Tested on the data: a courier does not determine rating or vehicle (every courier has several of each), so those correctly stay here. `delivery_time` is virtual, so it is calculated and not a stored dependency. Created apart from ORDERS because an order exists before it has a delivery (1-to-0..1), which the assignment steps in the swimlane need. | Surrogate (identity): no natural code exists, and ALERTS point to it. |
| ALERTS | A delay warning raised for a delivery. | Every column depends on `alert_id`. Created as its own table because a delivery can raise many alerts: putting them in DELIVERIES would be a repeating group. | Surrogate (identity): an alert has no natural identifier. |
| PERFORMANCE_LOG | A measurement of one courier's performance at one time. | Every column depends on `log_id`. Created as its own table because metrics repeat over time for one courier (repeating group), and a stored rating in COURIERS would duplicate values that can be calculated. | Surrogate (identity): a log line has no natural identifier. |

**Many-to-many.** None is left unresolved. COURIERS and ORDERS are linked through DELIVERIES, which carries its own data (vehicle, rating, status, times), so it is the junction table.

**Unique columns:** `couriers.courier_id`, `orders.order_id`, `deliveries.order_id` (one delivery per order), and the three surrogate keys.

## 2.1 COURIERS

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| courier_id | VARCHAR2(20) | No | PK pk_couriers | Natural key: the anonymised courier code from the data (longest code is 17 characters). It is permanent and used everywhere in the source, so no surrogate key is needed. |
| current_status | VARCHAR2(10) | No | NOT NULL; DEFAULT 'Active'; CK ck_couriers_current_status IN ('Active','Inactive') | Availability flag used by the available-driver query and the assignment trigger that blocks inactive couriers. New couriers can take work, so the default is Active. The CHECK stops invented statuses. |

## 2.2 ORDERS

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| order_id | VARCHAR2(20) | No | PK pk_orders | Natural key: the order code from the raw ID column (for example 0xcdcd). It is unique in all 45,584 rows and is a code, not a number, so it stays text. |
| order_date | DATE | No | NOT NULL; CK ck_orders_order_date >= 2020-01-01 | Day the order was placed. Every source row has one. The CHECK blocks typing errors such as year 0022. |
| order_time | VARCHAR2(5) | Yes | CK ck_orders_order_time (pattern HH24:MI) | Time of day of the order. Optional because 1,731 source rows have none. Stored as HH24:MI text because the source gives a clock time only; the pattern rejects values such as 25:70. |
| pickup_latitude | NUMBER(9,6) | Yes | CK ck_orders_pickup_latitude BETWEEN 6 AND 38; CK ck_orders_pickup_pair | Latitude of the pickup point. Six decimals keep the source precision. Optional because 3,640 source values were the placeholder 0,0. The range covers India, where every delivery takes place. |
| pickup_longitude | NUMBER(9,6) | Yes | CK ck_orders_pickup_longitude BETWEEN 68 AND 98; CK ck_orders_pickup_pair | Longitude of the pickup point. Same reasons as the latitude. The pair rule means a location is complete or empty, never half-filled. |
| drop_latitude | NUMBER(9,6) | Yes | CK ck_orders_drop_latitude BETWEEN 6 AND 38; CK ck_orders_drop_pair | Latitude of the drop-off point. Optional for the same 3,640 placeholder rows. |
| drop_longitude | NUMBER(9,6) | Yes | CK ck_orders_drop_longitude BETWEEN 68 AND 98; CK ck_orders_drop_pair | Longitude of the drop-off point. |

## 2.3 DELIVERIES

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| delivery_id | NUMBER(10) | No | PK pk_deliveries (identity) | Surrogate key. A delivery has no natural code of its own, and ALERTS refer to it, so a short generated number is the simplest key. ALWAYS identity means nobody can type a clashing value. |
| order_id | VARCHAR2(20) | No | NOT NULL; FK fk_deliveries_orders; UQ uq_deliveries_order_id | The order being delivered. Unique because one order has at most one delivery (the 1-to-0..1 link in the ERD). |
| courier_id | VARCHAR2(20) | Yes | FK fk_deliveries_couriers | Courier assigned to the delivery. Optional so that the delivery stays on record if the courier is removed (ON DELETE SET NULL). |
| vehicle_type | VARCHAR2(20) | No | NOT NULL; CK ck_deliveries_vehicle_type IN (4 values) | Vehicle used on this delivery. It belongs here, not on the courier, because the data shows every courier using several vehicle types. The CHECK keeps the four valid values without a lookup table. |
| courier_rating | NUMBER(2,1) | Yes | CK ck_deliveries_courier_rating BETWEEN 1 AND 5 | Rating recorded with this delivery, one decimal (for example 4.6). Optional: 1,908 were missing and 53 impossible values (6.0) were set to NULL. |
| delivery_status | VARCHAR2(10) | No | NOT NULL; DEFAULT 'Assigned'; CK ck_deliveries_delivery_status; CK ck_deliveries_status_flow | The swimlane's status: Assigned, Picked Up or Delivered. A delivery is created at assignment, so the default is Assigned. The flow CHECK demands pickup_time for Picked Up, and pickup_time plus time_taken_mins for Delivered. |
| pickup_time | DATE | Yes | Used by CK ck_deliveries_status_flow | Date and time of pickup. Empty until the courier reports the pickup, then required. |
| time_taken_mins | NUMBER(3) | Yes | CK ck_deliveries_time_taken_mins > 0; used by ck_deliveries_status_flow | Minutes the delivery took (10 to 54 in the data). Empty until delivered. Must be positive. |
| delivery_time | DATE | Yes | VIRTUAL (pickup_time + time_taken_mins) | Completion time, calculated by Oracle, never typed. The proposal and the swimlane need it; a virtual column cannot disagree with the two values it comes from. |

## 2.4 ALERTS

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| alert_id | NUMBER(10) | No | PK pk_alerts (identity) | Surrogate key: an alert has no natural identifier. |
| delivery_id | NUMBER(10) | No | NOT NULL; FK fk_alerts_deliveries | The delivery the warning is about. An alert cannot exist without one; deleting the delivery deletes its alerts (ON DELETE CASCADE). |
| risk_level | VARCHAR2(10) | No | NOT NULL; CK ck_alerts_risk_level IN ('Low','Medium','High') | How serious the delay risk is. The CHECK keeps the three levels the dashboard sorts on. |
| alert_message | VARCHAR2(200) | No | NOT NULL | Text shown to the dispatcher. An alert without a message would be useless. |
| created_at | DATE | No | NOT NULL; DEFAULT SYSDATE | When the alert was generated. The default stamps it automatically, so PL/SQL does not need to supply it. |

## 2.5 PERFORMANCE_LOG

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| log_id | NUMBER(10) | No | PK pk_performance_log (identity) | Surrogate key: a log entry has no natural identifier. |
| courier_id | VARCHAR2(20) | No | NOT NULL; FK fk_performance_log_couriers | The courier the metric describes. Deleting the courier deletes its log (ON DELETE CASCADE). |
| average_delay_percentage | NUMBER(5,2) | No | NOT NULL; CK ck_performance_log_avg_delay >= 0 | Average delay of the courier as a percentage, two decimals, up to 999.99. A delay percentage cannot be negative. |

## 3. Referential rules supported by Oracle

| Rule | Oracle support | What happens to the child rows when the parent changes | When and why to apply it |
|---|---|---|---|
| ON DELETE CASCADE | Supported | The child rows are deleted automatically together with the parent row. | When a child row has no meaning without its parent, such as an alert of a deleted delivery. It keeps the database tidy without extra code. |
| ON DELETE SET NULL | Supported (the foreign key column must allow NULL) | The child rows stay, and their foreign key column becomes NULL. | When the history must be kept even if the parent goes away, such as a delivery whose courier left. |
| NO ACTION / RESTRICT | NO ACTION is the Oracle default (no clause written). RESTRICT is not supported in Oracle. | The delete of the parent row is refused with ORA-02292 while child rows exist. Nothing changes. | When the child data must never be lost, such as an order that already has a delivery. It forces a deliberate decision. |
| ON UPDATE CASCADE | Not supported in Oracle | Not available: changing a parent key that has children is refused with ORA-02292. | Not applicable; see section 5 for how key changes are handled. |

## 4. Foreign-key decision table

| Foreign key name | Child table | Parent table | Rule chosen | Why this rule |
|---|---|---|---|---|
| fk_deliveries_orders | DELIVERIES | ORDERS | NO ACTION | An order that has a delivery is business history. It must not be deleted by accident, so Oracle refuses and someone must decide. |
| fk_deliveries_couriers | DELIVERIES | COURIERS | ON DELETE SET NULL | If a courier is removed, the delivery and its times must stay for reports. The courier link becomes empty. This is why `courier_id` allows NULL. |
| fk_alerts_deliveries | ALERTS | DELIVERIES | ON DELETE CASCADE | An alert about a delivery that no longer exists is meaningless, so it goes with the delivery. |
| fk_performance_log_couriers | PERFORMANCE_LOG | COURIERS | ON DELETE CASCADE | A performance history belongs to one courier only. When the courier is removed the log has no use. |

Demonstrated in `database/tests/09_cascade_tests.sql`: the delete of an order with a delivery is rejected, deleting a courier empties `deliveries.courier_id` and deletes its log rows, and deleting a delivery deletes its alerts.

## 5. How key updates are handled (no ON UPDATE CASCADE in Oracle)

Primary keys here are never updated: the natural keys (`order_id`, `courier_id`) are permanent codes, and the surrogate keys are ALWAYS identity columns that Oracle does not allow to change. If a code must be corrected, the safe way is one transaction: insert the parent row with the corrected key, update the child rows to point to it, then delete the old parent row and commit. A foreign key declared DEFERRABLE INITIALLY DEFERRED would also allow the parent and child to be updated in one transaction before Oracle checks at commit. The foreign keys here are not deferrable, to keep the rules simple and visible.

## 6. Other constraints and why

| Constraint | Table | Rule | Why |
|---|---|---|---|
| ck_orders_pickup_pair, ck_orders_drop_pair | ORDERS | Latitude and longitude are both filled or both empty. | A location with only one coordinate is unusable and would break distance calculations. |
| ck_orders_*_latitude / *_longitude | ORDERS | Inside India (latitude 6 to 38, longitude 68 to 98). | All deliveries are in India. The placeholder 0,0 and typing errors are rejected. |
| ck_deliveries_status_flow | DELIVERIES | Picked Up needs a pickup time; Delivered needs a pickup time and a time taken. | Ties the status to the data the swimlane records at each step. |
| uq_deliveries_order_id | DELIVERIES | One delivery per order. | Matches the 1-to-0..1 relationship and prevents double assignment. |
| ck_vw_active_couriers | view | Rows must stay inside the view. | Protects the dispatcher's view of active couriers. |

All constraint names follow the convention (`pk_`, `fk_`, `uq_`, `ck_`); NOT NULL constraints are named `nn_<table>_<column>`. Two names are shortened to stay under Oracle's 30-character limit on older versions (`nn_perf_log_*`).

## 7. Indexes

| Index | Columns | Tablespace | Why |
|---|---|---|---|
| pk_* and uq_deliveries_order_id | keys | index tablespace | Created by the constraints. `uq_deliveries_order_id` also covers the foreign key `deliveries.order_id`. |
| idx_deliveries_courier_status | courier_id, delivery_status | index tablespace | Composite. Covers the foreign key `courier_id` (it comes first) and the assignment and active-delivery checks. |
| idx_alerts_delivery_id | delivery_id | index tablespace | Foreign key: fast joins and fast ON DELETE CASCADE. |
| idx_performance_log_courier_id | courier_id | index tablespace | Foreign key: fast joins and fast ON DELETE CASCADE. |
| idx_orders_order_date | order_date | index tablespace | Reports filter and sort by date. |
| idx_deliveries_pickup_day | TRUNC(pickup_time) | index tablespace | Function-based: the daily summary view groups by day. |

The execution plan before and after `idx_deliveries_courier_status` is in `queries/explain_plan_demo.sql`.

## 8. Views

| View | Type | Purpose |
|---|---|---|
| vw_delivery_report | Reporting join (3 tables) | One readable row per delivery. |
| vw_courier_summary | Summary (GROUP BY courier) | Workload, average time and rating per courier; feeds the leaderboard. |
| vw_daily_delivery_summary | Summary (GROUP BY day) | Deliveries and average time per day. |
| vw_active_couriers | Protected, WITH CHECK OPTION | Active couriers only. CHECK OPTION was chosen over READ ONLY because dispatchers must still be able to update the couriers they see, but not move one out of the view. |
