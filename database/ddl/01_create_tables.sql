-- Name: Hirwa Mihigo Honore
--Student ID: 20252SEN088
--Group: I
--Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE ON
DEFINE data_ts = CDADS_DATA

-- 1. COURIERS (parent): delivery partners. Natural key = the anonymised courier code.
CREATE TABLE couriers (
  courier_id      VARCHAR2(20)  CONSTRAINT nn_couriers_courier_id NOT NULL,
  current_status  VARCHAR2(10)  DEFAULT 'Active' CONSTRAINT nn_couriers_current_status NOT NULL
) TABLESPACE &data_ts;

-- 2. ORDERS (parent): one customer delivery request. Natural key = the raw ID code.
--    Coordinates are optional because 3,640 source rows carry placeholder values (0,0).
CREATE TABLE orders (
  order_id          VARCHAR2(20)  CONSTRAINT nn_orders_order_id NOT NULL,
  order_date        DATE          CONSTRAINT nn_orders_order_date NOT NULL,
  order_time        VARCHAR2(5),
  pickup_latitude   NUMBER(9,6),
  pickup_longitude  NUMBER(9,6),
  drop_latitude     NUMBER(9,6),
  drop_longitude    NUMBER(9,6)
) TABLESPACE &data_ts;

-- 3. DELIVERIES (child of ORDERS and COURIERS): the fulfilment of one order.
--    pickup_time and time_taken_mins stay empty until the courier reports them (swimlane steps),
--    so they are optional here; ck_deliveries_status_flow forces them once the status needs them.
CREATE TABLE deliveries (
  delivery_id      NUMBER(10)    GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_deliveries_delivery_id NOT NULL,
  order_id         VARCHAR2(20)  CONSTRAINT nn_deliveries_order_id NOT NULL,
  courier_id       VARCHAR2(20),
  vehicle_type     VARCHAR2(20)  CONSTRAINT nn_deliveries_vehicle_type NOT NULL,
  courier_rating   NUMBER(2,1),
  delivery_status  VARCHAR2(10)  DEFAULT 'Assigned' CONSTRAINT nn_deliveries_delivery_status NOT NULL,
  pickup_time      DATE,
  time_taken_mins  NUMBER(3),
  delivery_time    DATE GENERATED ALWAYS AS (pickup_time + NUMTODSINTERVAL(time_taken_mins, 'MINUTE')) VIRTUAL
) TABLESPACE &data_ts;

-- 4. ALERTS (child of DELIVERIES): delay warnings written by PL/SQL.
CREATE TABLE alerts (
  alert_id       NUMBER(10)     GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_alerts_alert_id NOT NULL,
  delivery_id    NUMBER(10)     CONSTRAINT nn_alerts_delivery_id NOT NULL,
  risk_level     VARCHAR2(10)   CONSTRAINT nn_alerts_risk_level NOT NULL,
  alert_message  VARCHAR2(200)  CONSTRAINT nn_alerts_alert_message NOT NULL,
  created_at     DATE           DEFAULT SYSDATE CONSTRAINT nn_alerts_created_at NOT NULL
) TABLESPACE &data_ts;

-- 5. PERFORMANCE_LOG (child of COURIERS): courier metrics written by PL/SQL.
CREATE TABLE performance_log (
  log_id                    NUMBER(10)  GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_perf_log_log_id NOT NULL,
  courier_id                VARCHAR2(20) CONSTRAINT nn_perf_log_courier_id NOT NULL,
  average_delay_percentage  NUMBER(5,2)  CONSTRAINT nn_perf_log_avg_delay NOT NULL
) TABLESPACE &data_ts;

-- Check: all five tables exist in the data tablespace.
SELECT table_name, tablespace_name FROM user_tables
 WHERE table_name IN ('COURIERS','ORDERS','DELIVERIES','ALERTS','PERFORMANCE_LOG')
 ORDER BY table_name;
