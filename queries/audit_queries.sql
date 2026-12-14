-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

-- Latest attempts.
SELECT audit_id, username, TO_CHAR(action_time, 'YYYY-MM-DD HH24:MI:SS') AS at_time,
       table_name, operation, action_result, details
  FROM audit_log
 ORDER BY audit_id DESC
 FETCH FIRST 30 ROWS ONLY;

-- Who is being denied, and on what?
SELECT username, table_name, operation, COUNT(*) AS denied, MAX(action_time) AS last_time
  FROM audit_log
 WHERE action_result = 'DENIED'
 GROUP BY username, table_name, operation
 ORDER BY denied DESC;

-- Allowed against denied, per user.
SELECT username, action_result, COUNT(*) AS attempts
  FROM audit_log
 GROUP BY username, action_result
 ORDER BY username, action_result;
