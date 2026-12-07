-- ============================================================
-- DE THI MUC 4 - KHOI PHUC DATAFILE BI MAT bang RMAN (cach A: tablespace offline). Can ARCHIVELOG.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT / AS SYSDBA
SELECT log_mode FROM v$database;
ALTER SESSION SET CONTAINER = LAPTOP;
COL file_name FORMAT A62
BEGIN
  FOR u IN (SELECT username FROM dba_users WHERE username = 'LAP_DEMO') LOOP EXECUTE IMMEDIATE 'DROP USER lap_demo CASCADE'; END LOOP;
  FOR t IN (SELECT tablespace_name FROM dba_tablespaces WHERE tablespace_name = 'TS_DEMO') LOOP EXECUTE IMMEDIATE 'DROP TABLESPACE ts_demo INCLUDING CONTENTS AND DATAFILES'; END LOOP;
END;
/
CREATE SMALLFILE TABLESPACE ts_demo DATAFILE '/opt/oracle/oradata/FREE/LAPTOP/ts_demo01.dbf' SIZE 20M;
CREATE USER lap_demo IDENTIFIED BY "Demo_2026" DEFAULT TABLESPACE ts_demo QUOTA UNLIMITED ON ts_demo;
GRANT CREATE SESSION, CREATE TABLE TO lap_demo;
CREATE TABLE lap_demo.sample_data TABLESPACE ts_demo AS SELECT LEVEL AS id, 'Dong so ' || LEVEL AS note FROM dual CONNECT BY LEVEL <= 100;
SELECT COUNT(*) AS so_dong FROM lap_demo.sample_data;
PAUSE >> Enter de SAO LUU bang RMAN <<
HOST rman target / cmdfile=/tmp/laptop-db/03_quan_tri/05_backup_recovery/rman_sao_luu.rman
PAUSE >> Enter de them du lieu SAU backup <<
INSERT INTO lap_demo.sample_data SELECT 100 + LEVEL, 'Sau backup ' || LEVEL FROM dual CONNECT BY LEVEL <= 50;
COMMIT;
ALTER SESSION SET CONTAINER = CDB$ROOT;
ALTER SYSTEM ARCHIVE LOG CURRENT;
ALTER SESSION SET CONTAINER = LAPTOP;
SELECT COUNT(*) AS so_dong FROM lap_demo.sample_data;
PAUSE >> Enter de MO PHONG MAT DATAFILE <<
ALTER TABLESPACE ts_demo OFFLINE IMMEDIATE;
HOST rm -f /opt/oracle/oradata/FREE/LAPTOP/ts_demo01.dbf
SELECT COUNT(*) FROM lap_demo.sample_data;
PROMPT Ket qua mong doi: ORA-00376 / ORA-01110
PAUSE >> Enter de RESTORE + RECOVER bang RMAN <<
HOST rman target / cmdfile=/tmp/laptop-db/03_quan_tri/05_backup_recovery/rman_khoi_phuc_tablespace.rman
ALTER TABLESPACE ts_demo ONLINE;
SELECT COUNT(*) AS so_dong_sau_khoi_phuc FROM lap_demo.sample_data;
PROMPT Ket qua mong doi: 150 dong (100 luc backup + 50 luc sau, nho ap dung redo)
