-- Name: Hirwa Mihigo Honore
-- Student ID: 20252SEN088
-- Group: I
-- Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER = i_20252sen088_mihigo_cdads_db;

-- Wider lines so the output is readable
SET LINESIZE 200

-- Show the PDB name and the date and time for the screenshots
SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI') AS run_at FROM dual;

-- Proof the PDB exists and is open (should say READ WRITE)
SELECT name, open_mode FROM v$pdbs;

-- Proof of the user's default and temporary tablespaces
SELECT username, default_tablespace, temporary_tablespace
FROM dba_users WHERE username = 'MIHIGO_ADMIN';

-- Proof of sizes. Data and temp files live in separate views, so UNION ALL
-- joins the two lists. increment_by is in blocks, so multiply by block size.
SELECT f.tablespace_name, f.bytes/1024/1024 AS size_mb, f.autoextensible,
       f.increment_by * t.block_size/1024/1024 AS next_mb,
       f.maxbytes/1024/1024 AS max_mb
FROM (SELECT tablespace_name, bytes, autoextensible, increment_by, maxbytes
        FROM dba_data_files
      UNION ALL
      SELECT tablespace_name, bytes, autoextensible, increment_by, maxbytes
        FROM dba_temp_files) f
JOIN dba_tablespaces t ON t.tablespace_name = f.tablespace_name
WHERE f.tablespace_name LIKE 'CDADS%';

-- Proof of the archive log mode
SELECT name, log_mode FROM v$database;