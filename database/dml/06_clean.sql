-- Name: Hirwa Mihigo Honore
--Student ID: 20252SEN088
--Group: I
--Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

SET SERVEROUTPUT ON
SET DEFINE OFF

-- Re-run: drop the work tables first (ignore ORA-00942 the first time).
-- DROP TABLE zomato_clean PURGE;  DROP TABLE stg_clean PURGE;  DROP TABLE clean_log PURGE;

-- ---------- Helper functions (locale-safe: decimals always use a point) ----------
CREATE OR REPLACE FUNCTION fn_to_num (p_text IN VARCHAR2) RETURN NUMBER DETERMINISTIC IS
BEGIN
  RETURN TO_NUMBER(p_text, '99999999999.999999999999', 'NLS_NUMERIC_CHARACTERS=''.,''');
END fn_to_num;
/

-- Minutes since midnight from 'HH:MM', 'HH:MM:SS' or a spreadsheet fraction of a day (0.458333333).
-- The source uses hour 24 for the first minutes after midnight, so the result can be 1440 or more.
CREATE OR REPLACE FUNCTION fn_minutes (p_text IN VARCHAR2) RETURN NUMBER DETERMINISTIC IS
BEGIN
  IF p_text IS NULL THEN
    RETURN NULL;
  ELSIF REGEXP_LIKE(p_text, '^[0-9]{1,2}:[0-9]{2}(:[0-9]{2})?$') THEN
    RETURN TO_NUMBER(REGEXP_SUBSTR(p_text, '^[0-9]+')) * 60
         + TO_NUMBER(REGEXP_SUBSTR(p_text, ':([0-9]{2})', 1, 1, NULL, 1));
  ELSE
    RETURN ROUND(fn_to_num(p_text) * 1440);
  END IF;
END fn_minutes;
/

-- One text format for every time: 'HH:MI' (hour may be 24 here; Step 12 fixes it).
CREATE OR REPLACE FUNCTION fn_norm_time (p_text IN VARCHAR2) RETURN VARCHAR2 DETERMINISTIC IS
  v_min NUMBER := fn_minutes(p_text);
BEGIN
  IF v_min IS NULL THEN
    RETURN NULL;
  END IF;
  RETURN LPAD(TO_CHAR(TRUNC(v_min / 60)), 2, '0') || ':' || LPAD(TO_CHAR(MOD(v_min, 60)), 2, '0');
END fn_norm_time;
/

-- ---------- Log table and working copy (stg_zomato stays untouched) ----------
CREATE TABLE clean_log (
  step_no       NUMBER(3),
  step_name     VARCHAR2(120),
  rows_changed  NUMBER,
  note          VARCHAR2(300),
  logged_at     DATE DEFAULT SYSDATE
);

CREATE TABLE stg_clean AS SELECT * FROM stg_zomato;

DECLARE
  v_cnt   NUMBER;
  v_n     NUMBER;
  v_cells NUMBER := 0;
  v_set   VARCHAR2(32767);
  v_where VARCHAR2(32767);
  PROCEDURE log_step (p_no NUMBER, p_name VARCHAR2, p_cnt NUMBER, p_note VARCHAR2 DEFAULT NULL) IS
  BEGIN
    INSERT INTO clean_log (step_no, step_name, rows_changed, note) VALUES (p_no, p_name, p_cnt, p_note);
  END;
BEGIN
  ------------------------------------------------------------------
  -- Step 1: trim spaces and strip control characters (CR, LF, TAB) in every column
  ------------------------------------------------------------------
  FOR r IN (SELECT column_name FROM user_tab_columns WHERE table_name = 'STG_CLEAN' ORDER BY column_id) LOOP
    v_set   := v_set   || CASE WHEN v_set IS NOT NULL THEN ', ' END
               || r.column_name || ' = TRIM(REGEXP_REPLACE(' || r.column_name || ', ''[[:cntrl:]]'', ''''))';
    v_where := v_where || CASE WHEN v_where IS NOT NULL THEN ' OR ' END
               || 'DECODE(' || r.column_name || ', TRIM(REGEXP_REPLACE(' || r.column_name || ', ''[[:cntrl:]]'', '''')), 0, 1) = 1';
  END LOOP;
  EXECUTE IMMEDIATE 'UPDATE stg_clean SET ' || v_set || ' WHERE ' || v_where;
  log_step(1, 'Trim spaces and control characters (20 columns)', SQL%ROWCOUNT, 'Expected 0: the file has no stray spaces');

  ------------------------------------------------------------------
  -- Step 2: the text NaN means missing, so replace it with NULL
  ------------------------------------------------------------------
  v_set := NULL; v_where := NULL;
  FOR r IN (SELECT column_name FROM user_tab_columns WHERE table_name = 'STG_CLEAN' ORDER BY column_id) LOOP
    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM stg_clean WHERE UPPER(' || r.column_name || ') = ''NAN''' INTO v_n;
    v_cells := v_cells + v_n;
    v_set   := v_set   || CASE WHEN v_set IS NOT NULL THEN ', ' END
               || r.column_name || ' = CASE WHEN UPPER(' || r.column_name || ') = ''NAN'' THEN NULL ELSE ' || r.column_name || ' END';
    v_where := v_where || CASE WHEN v_where IS NOT NULL THEN ' OR ' END || 'UPPER(' || r.column_name || ') = ''NAN''';
  END LOOP;
  EXECUTE IMMEDIATE 'UPDATE stg_clean SET ' || v_set || ' WHERE ' || v_where;
  log_step(2, 'Replace text NaN with NULL', SQL%ROWCOUNT, v_cells || ' cells changed (expected 9,131 cells in 4,225 rows)');

  ------------------------------------------------------------------
  -- Steps 3 and 4: merge spelling variants and letter-case variants
  ------------------------------------------------------------------
  UPDATE stg_clean SET city = 'Metropolitan' WHERE city = 'Metropolitian';
  log_step(3, 'Correct spelling Metropolitian to Metropolitan (City column)', SQL%ROWCOUNT, 'Expected 34,087');

  UPDATE stg_clean
     SET type_of_vehicle      = LOWER(type_of_vehicle),
         type_of_order        = INITCAP(type_of_order),
         weather_conditions   = INITCAP(weather_conditions),
         road_traffic_density = INITCAP(road_traffic_density),
         festival             = INITCAP(festival),
         city                 = INITCAP(city)
   WHERE (type_of_vehicle      IS NOT NULL AND type_of_vehicle      <> LOWER(type_of_vehicle))
      OR (type_of_order        IS NOT NULL AND type_of_order        <> INITCAP(type_of_order))
      OR (weather_conditions   IS NOT NULL AND weather_conditions   <> INITCAP(weather_conditions))
      OR (road_traffic_density IS NOT NULL AND road_traffic_density <> INITCAP(road_traffic_density))
      OR (festival             IS NOT NULL AND festival             <> INITCAP(festival))
      OR (city                 IS NOT NULL AND city                 <> INITCAP(city));
  log_step(4, 'Merge letter-case variants of category values', SQL%ROWCOUNT, 'Expected 0: no case variants exist');

  ------------------------------------------------------------------
  -- Step 5: one time format. HH:MM:SS and fractions of a day become HH:MM
  ------------------------------------------------------------------
  UPDATE stg_clean
     SET time_orderd       = fn_norm_time(time_orderd),
         time_order_picked = fn_norm_time(time_order_picked)
   WHERE (time_orderd       IS NOT NULL AND time_orderd       <> fn_norm_time(time_orderd))
      OR (time_order_picked IS NOT NULL AND time_order_picked <> fn_norm_time(time_order_picked));
  log_step(5, 'Convert mixed time formats to HH:MM (two time columns)', SQL%ROWCOUNT,
           'Expected 8,645 rows: 4,068 order fractions, 4,127 pickup fractions, 880 pickup HH:MM:SS');

  ------------------------------------------------------------------
  -- Step 6: remove duplicates, keeping the first row of each ID
  ------------------------------------------------------------------
  DELETE FROM stg_clean WHERE ROWID NOT IN (SELECT MIN(ROWID) FROM stg_clean GROUP BY id);
  log_step(6, 'Remove duplicate orders (same ID)', SQL%ROWCOUNT, 'Expected 0: the file has no duplicate IDs');
  COMMIT;
END;
/

-- ---------- Step 7: convert text to NUMBER and DATE in a typed table ----------
CREATE TABLE zomato_clean AS
SELECT id                                   AS order_id,
       delivery_person_id                   AS courier_id,
       fn_to_num(delivery_person_ratings)   AS courier_rating,
       fn_to_num(restaurant_latitude)       AS pickup_latitude,
       fn_to_num(restaurant_longitude)      AS pickup_longitude,
       fn_to_num(delivery_location_latitude)  AS drop_latitude,
       fn_to_num(delivery_location_longitude) AS drop_longitude,
       TO_DATE(order_date, 'DD-MM-YYYY')    AS order_date,
       time_orderd                          AS order_clock,
       time_order_picked                    AS pickup_clock,
       type_of_vehicle                      AS vehicle_type,
       fn_to_num(time_taken_min)            AS time_taken_mins
  FROM stg_clean;

-- Three new columns for the real date and time values (built in Step 12).
ALTER TABLE zomato_clean ADD (order_time VARCHAR2(5), pickup_time DATE, final_order_date DATE);

DECLARE
  v_cnt NUMBER;
  PROCEDURE log_step (p_no NUMBER, p_name VARCHAR2, p_cnt NUMBER, p_note VARCHAR2 DEFAULT NULL) IS
  BEGIN
    INSERT INTO clean_log (step_no, step_name, rows_changed, note) VALUES (p_no, p_name, p_cnt, p_note);
  END;
BEGIN
  SELECT COUNT(*) INTO v_cnt FROM zomato_clean;
  log_step(7, 'Convert text to NUMBER and DATE (ratings, coordinates, date, time taken)', v_cnt, 'Expected 45,584 rows converted, no conversion errors');

  -- Step 8: negative restaurant coordinates are sign errors (the same places appear with both signs)
  UPDATE zomato_clean
     SET pickup_latitude = ABS(pickup_latitude), pickup_longitude = ABS(pickup_longitude)
   WHERE pickup_latitude < 0 OR pickup_longitude < 0;
  log_step(8, 'Fix negative restaurant coordinates (ABS)', SQL%ROWCOUNT, 'Expected 431 rows (431 latitudes and 162 longitudes in total)');

  -- Step 9: coordinates near 0,0 are placeholders, not places. Keep the order, empty the locations.
  UPDATE zomato_clean
     SET pickup_latitude = NULL, pickup_longitude = NULL, drop_latitude = NULL, drop_longitude = NULL
   WHERE ABS(pickup_latitude) < 1 AND ABS(pickup_longitude) < 1;
  log_step(9, 'Set placeholder coordinates (0,0) to NULL', SQL%ROWCOUNT, 'Expected 3,640 rows: pickup and drop-off both emptied');

  UPDATE zomato_clean
     SET drop_latitude = NULL, drop_longitude = NULL
   WHERE ABS(drop_latitude) < 1 AND ABS(drop_longitude) < 1;
  log_step(10, 'Set stray placeholder drop-off coordinates to NULL', SQL%ROWCOUNT, 'Expected 0');

  -- Step 11: ratings above 5 are impossible (all are 6.0); the true value is unknown, so NULL
  UPDATE zomato_clean SET courier_rating = NULL WHERE courier_rating > 5;
  log_step(11, 'Set ratings above 5 to NULL', SQL%ROWCOUNT, 'Expected 53');

  -- Step 12: build real dates and times. The source writes hour 24 for the first minutes after
  -- midnight. pickup_time = order date + minutes since midnight (so 24:05 becomes 00:05 next day).
  -- An order at 24:00 is stored as 00:00 on the next calendar day.
  UPDATE zomato_clean
     SET final_order_date = order_date + CASE WHEN fn_minutes(order_clock) >= 1440 THEN 1 ELSE 0 END,
         order_time = CASE WHEN order_clock IS NULL THEN NULL
                           ELSE LPAD(TO_CHAR(TRUNC(MOD(fn_minutes(order_clock), 1440) / 60)), 2, '0') || ':' ||
                                LPAD(TO_CHAR(MOD(fn_minutes(order_clock), 60)), 2, '0') END,
         pickup_time = order_date + NUMTODSINTERVAL(fn_minutes(pickup_clock), 'MINUTE');
  log_step(12, 'Build order date, HH:MM order time and full pickup date-time', SQL%ROWCOUNT, 'Expected 45,584 rows');

  SELECT COUNT(*) INTO v_cnt FROM zomato_clean WHERE final_order_date <> order_date;
  log_step(13, 'Orders at 24:00 moved to 00:00 of the next day', v_cnt, 'Expected 430');

  SELECT COUNT(*) INTO v_cnt FROM zomato_clean WHERE TRUNC(pickup_time) <> order_date;
  log_step(14, 'Pickups after midnight (24:xx) moved to the next day', v_cnt, 'Expected 1,320');
  COMMIT;
END;
/

SELECT step_no, step_name, rows_changed, note FROM clean_log ORDER BY step_no;
SELECT COUNT(*) AS rows_in_zomato_clean FROM zomato_clean;
