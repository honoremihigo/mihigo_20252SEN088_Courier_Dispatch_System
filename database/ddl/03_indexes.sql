-- Name: Hirwa Mihigo Honore
--Student ID: 20252SEN088
--Group: I
--Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE ON
DEFINE idx_ts = CDADS_IDX

-- Foreign keys: deliveries.order_id is already indexed by uq_deliveries_order_id (unique index).

-- Composite: also serves the foreign key deliveries.courier_id because courier_id comes first.
-- Used by the courier assignment and the active-delivery checks (courier plus status).
CREATE INDEX idx_deliveries_courier_status ON deliveries (courier_id, delivery_status) TABLESPACE &idx_ts;

-- Foreign key alerts.delivery_id: joins to deliveries and fast ON DELETE CASCADE.
CREATE INDEX idx_alerts_delivery_id ON alerts (delivery_id) TABLESPACE &idx_ts;

-- Foreign key performance_log.courier_id: joins to couriers and fast ON DELETE CASCADE.
CREATE INDEX idx_performance_log_courier_id ON performance_log (courier_id) TABLESPACE &idx_ts;

-- Frequently searched: date filters and ORDER BY order_date in reports.
CREATE INDEX idx_orders_order_date ON orders (order_date) TABLESPACE &idx_ts;

-- Function-based: daily summaries group and filter on the day of pickup_time (vw_daily_delivery_summary).
CREATE INDEX idx_deliveries_pickup_day ON deliveries (TRUNC(pickup_time)) TABLESPACE &idx_ts;

-- Gather statistics after the load so the optimizer sees the indexes (run after 07_load_tables.sql).
-- EXEC DBMS_STATS.GATHER_SCHEMA_STATS(USER);

SELECT index_name, table_name, uniqueness, tablespace_name
  FROM user_indexes
 WHERE table_name IN ('COURIERS','ORDERS','DELIVERIES','ALERTS','PERFORMANCE_LOG')
 ORDER BY table_name, index_name;
