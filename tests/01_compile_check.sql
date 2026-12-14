-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SHOW CON_NAME
SELECT object_name, object_type, status
  FROM user_objects
 WHERE object_name IN ('CDADS_PKG', 'FN_COURIER_RATING', 'FN_IS_COURIER_ELIGIBLE',
                       'FN_DELAY_PCT', 'FN_RISK_LEVEL',
                       'PR_REFRESH_PERFORMANCE', 'PR_SET_COURIER_STATUS')
 ORDER BY object_type, object_name;

-- Expected: no rows.
SELECT name, type, line, text FROM user_errors ORDER BY name, type, sequence;
