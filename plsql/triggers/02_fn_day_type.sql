-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET DEFINE OFF

-- Returns HOLIDAY, WEEKDAY or WEEKEND. A holiday wins, even when it falls on a weekend.
CREATE OR REPLACE FUNCTION fn_day_type (p_date IN DATE DEFAULT NULL) RETURN VARCHAR2 IS
  v_date  DATE;
  v_count PLS_INTEGER;
BEGIN
  SELECT TRUNC(COALESCE(p_date, MAX(test_date), SYSDATE)) INTO v_date FROM sec_clock;

  SELECT COUNT(*) INTO v_count FROM holidays WHERE holiday_date = v_date;
  IF v_count > 0 THEN
    RETURN 'HOLIDAY';
  END IF;

  -- Days since Monday (ISO week), so the result does not depend on the session language.
  IF v_date - TRUNC(v_date, 'IW') < 5 THEN
    RETURN 'WEEKDAY';
  END IF;
  RETURN 'WEEKEND';
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20083, 'Could not check the day type: ' || SQLERRM, TRUE);
END fn_day_type;
/
SHOW ERRORS
