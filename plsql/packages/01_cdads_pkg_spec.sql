-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE OFF

-- Public face of the delivery workflow. Business values are written here, once.
CREATE OR REPLACE PACKAGE cdads_pkg AS
  c_assigned     CONSTANT deliveries.delivery_status%TYPE := 'Assigned';
  c_picked       CONSTANT deliveries.delivery_status%TYPE := 'Picked Up';
  c_delivered    CONSTANT deliveries.delivery_status%TYPE := 'Delivered';
  c_active       CONSTANT couriers.current_status%TYPE    := 'Active';
  c_inactive     CONSTANT couriers.current_status%TYPE    := 'Inactive';
  c_risk_medium  CONSTANT alerts.risk_level%TYPE          := 'Medium';
  c_risk_high    CONSTANT alerts.risk_level%TYPE          := 'High';
  c_target_mins  CONSTANT PLS_INTEGER := 30;   -- longer than this is late
  c_high_extra   CONSTANT PLS_INTEGER := 15;   -- over target + this is High risk
  c_min_rating   CONSTANT NUMBER      := 3.5;  -- lowest average rating that gets work

  -- p_courier_id: pass NULL to let the system choose; the chosen courier comes back.
  PROCEDURE assign_courier (
    p_order_id     IN     deliveries.order_id%TYPE,
    p_vehicle_type IN     deliveries.vehicle_type%TYPE,
    p_courier_id   IN OUT deliveries.courier_id%TYPE,
    p_delivery_id  OUT    deliveries.delivery_id%TYPE);

  PROCEDURE update_status (
    p_delivery_id IN deliveries.delivery_id%TYPE,
    p_new_status  IN deliveries.delivery_status%TYPE,
    p_time_taken  IN deliveries.time_taken_mins%TYPE DEFAULT NULL);
END cdads_pkg;
/
SHOW ERRORS
