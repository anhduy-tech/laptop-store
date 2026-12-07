-- ============================================================
-- DE THI MUC 4 - KHOI PHUC DATAFILE BI MAT, cach trong slide Chuong 2:
--   B1: ALTER DATABASE CREATE DATAFILE '<duong dan day du>';
--   B2: RECOVER DATAFILE '<duong dan day du>';   (ap dung redo da archive)
-- Dieu kien: database o che do ARCHIVELOG (chay 05_backup_recovery/01_bat_archivelog.sql truoc),
-- va TS_DEMO phai duoc tao SAU khi bat ARCHIVELOG (de moi thay doi nam trong archived redo log).
-- Neu RECOVER bao loi o muc PDB, dung cach RMAN trong 05_backup_recovery/03_demo_mat_datafile_rman.sql.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT / AS SYSDBA
SELECT log_mode FROM v$database;
PAUSE >> Phai la ARCHIVELOG. Enter de tiep tuc <<
ALTER SESSION SET CONTAINER = LAPTOP;
COL file_name FORMAT A62
BEGIN
  FOR u IN (SELECT username FROM dba_users WHERE username = 'LAP_DEMO') LOOP EXECUTE IMMEDIATE 'DROP USER lap_demo CASCADE'; END LOOP;
  FOR t IN (SELECT tablespace_name FROM dba_tablespaces WHERE tablespace_name = 'TS_DEMO') LOOP EXECUTE IMMEDIATE 'DROP TABLESPACE ts_demo INCLUDING CONTENTS AND DATAFILES'; END LOOP;
END;
/
PROMPT === Chuan bi du lieu mau trong TS_DEMO ===
CREATE SMALLFILE TABLESPACE ts_demo DATAFILE '/opt/oracle/oradata/FREE/LAPTOP/ts_demo01.dbf' SIZE 20M;
CREATE USER lap_demo IDENTIFIED BY "Demo_2026" DEFAULT TABLESPACE ts_demo QUOTA UNLIMITED ON ts_demo;
GRANT CREATE SESSION, CREATE TABLE TO lap_demo;
CREATE TABLE lap_demo.sample_data TABLESPACE ts_demo AS SELECT LEVEL AS id, 'Dong so ' || LEVEL AS note FROM dual CONNECT BY LEVEL <= 150;
SELECT COUNT(*) AS so_dong FROM lap_demo.sample_data;
ALTER SESSION SET CONTAINER = CDB$ROOT;
ALTER SYSTEM ARCHIVE LOG CURRENT;
ALTER SESSION SET CONTAINER = LAPTOP;
PAUSE >> Enter de MO PHONG MAT DATAFILE <<

PROMPT === 1. Mat datafile: dua tablespace offline, xoa file vat ly ===
ALTER TABLESPACE ts_demo OFFLINE IMMEDIATE;
HOST rm -f /opt/oracle/oradata/FREE/LAPTOP/ts_demo01.dbf
HOST ls -l /opt/oracle/oradata/FREE/LAPTOP/
SELECT COUNT(*) FROM lap_demo.sample_data;
PROMPT Ket qua mong doi: ORA-00376 / ORA-01110 (file khong doc duoc)
PAUSE >> Enter de khoi phuc <<

PROMPT === 2. B1: tao lai datafile rong, B2: ap dung redo (RECOVER) ===
ALTER DATABASE CREATE DATAFILE '/opt/oracle/oradata/FREE/LAPTOP/ts_demo01.dbf';
SET AUTORECOVERY ON
RECOVER DATAFILE '/opt/oracle/oradata/FREE/LAPTOP/ts_demo01.dbf';
SET AUTORECOVERY OFF
ALTER TABLESPACE ts_demo ONLINE;
SELECT COUNT(*) AS so_dong_sau_khoi_phuc FROM lap_demo.sample_data;
PROMPT Ket qua mong doi: 150 dong (du lieu duoc dung lai tu redo log)
PAUSE >> Enter de don dep <<
DROP USER lap_demo CASCADE;
DROP TABLESPACE ts_demo INCLUDING CONTENTS AND DATAFILES;
