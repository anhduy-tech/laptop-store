-- ============================================================
-- DE THI MUC 4 - Datafile: BAT/TAT AUTOEXTEND, DI CHUYEN khi OFFLINE (tuong thich Oracle Free)
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
@@../_sys_laptop.sql
COL tablespace_name FORMAT A18
COL file_name FORMAT A62
BEGIN
  FOR t IN (SELECT tablespace_name FROM dba_tablespaces WHERE tablespace_name = 'TS_DEMO') LOOP
    EXECUTE IMMEDIATE 'DROP TABLESPACE ts_demo INCLUDING CONTENTS AND DATAFILES';
  END LOOP;
END;
/
CREATE SMALLFILE TABLESPACE ts_demo DATAFILE '/opt/oracle/oradata/FREE/LAPTOP/ts_demo01.dbf' SIZE 20M AUTOEXTEND OFF;
ALTER TABLESPACE ts_demo ADD DATAFILE '/opt/oracle/oradata/FREE/LAPTOP/ts_demo02.dbf' SIZE 10M;

PROMPT === 1. BAT tu dong mo rong (AUTOEXTEND ON) ===
ALTER DATABASE DATAFILE '/opt/oracle/oradata/FREE/LAPTOP/ts_demo01.dbf' AUTOEXTEND ON NEXT 5M MAXSIZE 200M;
SELECT file_name, autoextensible, ROUND(maxbytes/1024/1024) AS max_mb, ROUND(increment_by*8192/1024/1024) AS buoc_mb FROM dba_data_files WHERE tablespace_name = 'TS_DEMO' ORDER BY file_id;
PAUSE >> Enter de TAT autoextend <<
ALTER DATABASE DATAFILE '/opt/oracle/oradata/FREE/LAPTOP/ts_demo01.dbf' AUTOEXTEND OFF;
SELECT file_name, autoextensible FROM dba_data_files WHERE tablespace_name = 'TS_DEMO' ORDER BY file_id;
PAUSE >> Enter <<

PROMPT === 2. DI CHUYEN datafile khi OFFLINE (tuong thich Oracle Free) ===
ALTER TABLESPACE ts_demo OFFLINE NORMAL;
HOST mkdir -p /opt/oracle/oradata/moved
HOST mv /opt/oracle/oradata/FREE/LAPTOP/ts_demo02.dbf /opt/oracle/oradata/moved/ts_demo02.dbf
ALTER TABLESPACE ts_demo RENAME DATAFILE '/opt/oracle/oradata/FREE/LAPTOP/ts_demo02.dbf' TO '/opt/oracle/oradata/moved/ts_demo02.dbf';
ALTER TABLESPACE ts_demo ONLINE;
SELECT file_name, status FROM dba_data_files WHERE tablespace_name = 'TS_DEMO' ORDER BY file_id;
PAUSE >> Enter de dua file ve duong dan ban dau <<
ALTER TABLESPACE ts_demo OFFLINE NORMAL;
HOST mv /opt/oracle/oradata/moved/ts_demo02.dbf /opt/oracle/oradata/FREE/LAPTOP/ts_demo02.dbf
ALTER TABLESPACE ts_demo RENAME DATAFILE '/opt/oracle/oradata/moved/ts_demo02.dbf' TO '/opt/oracle/oradata/FREE/LAPTOP/ts_demo02.dbf';
ALTER TABLESPACE ts_demo ONLINE;
SELECT file_name, status FROM dba_data_files WHERE tablespace_name = 'TS_DEMO' ORDER BY file_id;
DROP TABLESPACE ts_demo INCLUDING CONTENTS AND DATAFILES;
