-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE OFF

CREATE TABLE holidays (
  holiday_date DATE          CONSTRAINT pk_holidays PRIMARY KEY USING INDEX TABLESPACE cdads_idx,
  holiday_name VARCHAR2(60)  CONSTRAINT nn_holidays_name NOT NULL,
  CONSTRAINT ck_holidays_no_time CHECK (holiday_date = TRUNC(holiday_date))
) TABLESPACE cdads_data;

CREATE TABLE audit_log (
  audit_id      NUMBER GENERATED ALWAYS AS IDENTITY,
  username      VARCHAR2(128) NOT NULL,
  action_time   TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL,
  table_name    VARCHAR2(128) NOT NULL,
  operation     VARCHAR2(10)  NOT NULL,
  action_result VARCHAR2(10)  NOT NULL CONSTRAINT ck_audit_result CHECK (action_result IN ('ALLOWED','DENIED')),
  details       VARCHAR2(200)
) TABLESPACE cdads_data;

-- Testing aid: when test_date is filled, the rule treats it as today.
-- Only the schema owner can change it. It must be NULL in normal use.
CREATE TABLE sec_clock (test_date DATE) TABLESPACE cdads_data;
INSERT INTO sec_clock VALUES (NULL);

-- Rwanda public holidays for the coming month. Check them against gov.rw/holidays.
INSERT INTO holidays VALUES (DATE '2026-12-25', 'Christmas Day');
INSERT INTO holidays VALUES (DATE '2026-12-26', 'Boxing Day');
INSERT INTO holidays VALUES (DATE '2027-01-01', 'New Year''s Day');
COMMIT;

-- The list to review each month. ADD_MONTHS carries over into the next year correctly.
CREATE OR REPLACE VIEW v_upcoming_holidays AS
SELECT holiday_date, holiday_name
  FROM holidays
 WHERE holiday_date >= TRUNC(SYSDATE)
   AND holiday_date <= ADD_MONTHS(TRUNC(SYSDATE), 1);
