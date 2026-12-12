-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER = i_20252sen088_mihigo_cdads_db;

-- Storage for tables: starts at 100M, grows by 10M, stops at 1G
CREATE TABLESPACE cdads_data
  DATAFILE 'C:\app\ORADATA\ORCL\i_20252sen088_mihigo_cdads_db\cdads_data01.dbf'
  SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

-- Storage for indexes, kept apart from the tables
CREATE TABLESPACE cdads_idx
  DATAFILE 'C:\app\ORADATA\ORCL\i_20252sen088_mihigo_cdads_db\cdads_idx01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Scratch space for large sorts and joins (uses TEMPFILE, not DATAFILE)
CREATE TEMPORARY TABLESPACE cdads_temp
  TEMPFILE 'C:\app\ORADATA\ORCL\i_20252sen088_mihigo_cdads_db\cdads_temp01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Make these the user's defaults, and allow unlimited space use
ALTER USER mihigo_admin
  DEFAULT TABLESPACE cdads_data
  TEMPORARY TABLESPACE cdads_temp
  QUOTA UNLIMITED ON cdads_data
  QUOTA UNLIMITED ON cdads_idx;

-- Turn on the EM Express web page: 55 + last two digits of the student ID
EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(5588);

