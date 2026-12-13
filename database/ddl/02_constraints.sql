-- Name: Hirwa Mihigo Honore
--Student ID: 20252SEN088
--Group: I
--Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE ON
DEFINE idx_ts = CDADS_IDX

-- ---------- PRIMARY KEYS (their indexes go to the index tablespace) ----------
ALTER TABLE couriers        ADD CONSTRAINT pk_couriers        PRIMARY KEY (courier_id)  USING INDEX TABLESPACE &idx_ts ENABLE VALIDATE;
ALTER TABLE orders          ADD CONSTRAINT pk_orders          PRIMARY KEY (order_id)    USING INDEX TABLESPACE &idx_ts ENABLE VALIDATE;
ALTER TABLE deliveries      ADD CONSTRAINT pk_deliveries      PRIMARY KEY (delivery_id) USING INDEX TABLESPACE &idx_ts ENABLE VALIDATE;
ALTER TABLE alerts          ADD CONSTRAINT pk_alerts          PRIMARY KEY (alert_id)    USING INDEX TABLESPACE &idx_ts ENABLE VALIDATE;
ALTER TABLE performance_log ADD CONSTRAINT pk_performance_log PRIMARY KEY (log_id)      USING INDEX TABLESPACE &idx_ts ENABLE VALIDATE;

-- ---------- UNIQUE ----------
-- One delivery per order. This also indexes deliveries.order_id (a foreign key column).
ALTER TABLE deliveries ADD CONSTRAINT uq_deliveries_order_id UNIQUE (order_id) USING INDEX TABLESPACE &idx_ts ENABLE VALIDATE;

-- ---------- FOREIGN KEYS (delete rule in the last clause) ----------
-- NO ACTION (Oracle default, no clause): an order that has a delivery cannot be deleted.
ALTER TABLE deliveries ADD CONSTRAINT fk_deliveries_orders
  FOREIGN KEY (order_id) REFERENCES orders (order_id) ENABLE VALIDATE;
-- SET NULL: if a courier is removed, the delivery stays on record with no courier.
ALTER TABLE deliveries ADD CONSTRAINT fk_deliveries_couriers
  FOREIGN KEY (courier_id) REFERENCES couriers (courier_id) ON DELETE SET NULL ENABLE VALIDATE;
-- CASCADE: an alert has no meaning without its delivery.
ALTER TABLE alerts ADD CONSTRAINT fk_alerts_deliveries
  FOREIGN KEY (delivery_id) REFERENCES deliveries (delivery_id) ON DELETE CASCADE ENABLE VALIDATE;
-- CASCADE: a courier's performance history has no meaning without the courier.
ALTER TABLE performance_log ADD CONSTRAINT fk_performance_log_couriers
  FOREIGN KEY (courier_id) REFERENCES couriers (courier_id) ON DELETE CASCADE ENABLE VALIDATE;

-- ---------- CHECK: status and category values ----------
ALTER TABLE couriers    ADD CONSTRAINT ck_couriers_current_status    CHECK (current_status IN ('Active','Inactive')) ENABLE VALIDATE;
ALTER TABLE deliveries  ADD CONSTRAINT ck_deliveries_vehicle_type    CHECK (vehicle_type IN ('motorcycle','scooter','electric_scooter','bicycle')) ENABLE VALIDATE;
ALTER TABLE deliveries  ADD CONSTRAINT ck_deliveries_delivery_status CHECK (delivery_status IN ('Assigned','Picked Up','Delivered')) ENABLE VALIDATE;
ALTER TABLE alerts      ADD CONSTRAINT ck_alerts_risk_level          CHECK (risk_level IN ('Low','Medium','High')) ENABLE VALIDATE;

-- ---------- CHECK: numeric ranges ----------
ALTER TABLE deliveries  ADD CONSTRAINT ck_deliveries_courier_rating  CHECK (courier_rating BETWEEN 1 AND 5) ENABLE VALIDATE;
ALTER TABLE deliveries  ADD CONSTRAINT ck_deliveries_time_taken_mins CHECK (time_taken_mins > 0) ENABLE VALIDATE;
ALTER TABLE performance_log ADD CONSTRAINT ck_performance_log_avg_delay CHECK (average_delay_percentage >= 0) ENABLE VALIDATE;

-- ---------- CHECK: dates, times and coordinates (all deliveries are in India) ----------
ALTER TABLE orders ADD CONSTRAINT ck_orders_order_date CHECK (order_date >= DATE '2020-01-01') ENABLE VALIDATE;
ALTER TABLE orders ADD CONSTRAINT ck_orders_order_time
  CHECK (order_time IS NULL OR REGEXP_LIKE(order_time, '^([01][0-9]|2[0-3]):[0-5][0-9]$')) ENABLE VALIDATE;
ALTER TABLE orders ADD CONSTRAINT ck_orders_pickup_latitude  CHECK (pickup_latitude  BETWEEN 6  AND 38) ENABLE VALIDATE;
ALTER TABLE orders ADD CONSTRAINT ck_orders_pickup_longitude CHECK (pickup_longitude BETWEEN 68 AND 98) ENABLE VALIDATE;
ALTER TABLE orders ADD CONSTRAINT ck_orders_drop_latitude    CHECK (drop_latitude    BETWEEN 6  AND 38) ENABLE VALIDATE;
ALTER TABLE orders ADD CONSTRAINT ck_orders_drop_longitude   CHECK (drop_longitude   BETWEEN 68 AND 98) ENABLE VALIDATE;
-- A location is either complete or empty, never half-filled.
ALTER TABLE orders ADD CONSTRAINT ck_orders_pickup_pair
  CHECK ((pickup_latitude IS NULL AND pickup_longitude IS NULL) OR (pickup_latitude IS NOT NULL AND pickup_longitude IS NOT NULL)) ENABLE VALIDATE;
ALTER TABLE orders ADD CONSTRAINT ck_orders_drop_pair
  CHECK ((drop_latitude IS NULL AND drop_longitude IS NULL) OR (drop_latitude IS NOT NULL AND drop_longitude IS NOT NULL)) ENABLE VALIDATE;

-- ---------- CHECK: the delivery status must match the data the swimlane has recorded ----------
ALTER TABLE deliveries ADD CONSTRAINT ck_deliveries_status_flow
  CHECK (   delivery_status = 'Assigned'
         OR (delivery_status = 'Picked Up' AND pickup_time IS NOT NULL)
         OR (delivery_status = 'Delivered' AND pickup_time IS NOT NULL AND time_taken_mins IS NOT NULL)) ENABLE VALIDATE;

-- Check: every constraint is ENABLED and VALIDATED, and none has a SYS_C name.
SELECT constraint_name, constraint_type, table_name, status, validated, generated
  FROM user_constraints
 WHERE table_name IN ('COURIERS','ORDERS','DELIVERIES','ALERTS','PERFORMANCE_LOG')
 ORDER BY table_name, constraint_type, constraint_name;
