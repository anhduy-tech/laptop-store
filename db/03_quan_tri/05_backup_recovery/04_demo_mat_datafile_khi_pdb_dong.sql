-- ============================================================
-- Cach B (mo phong su co that, hanh vi phu thuoc phien ban - chay thu truoc): dong PDB, xoa datafile, mo lai bi loi, khoi phuc.
-- Chay SAU 03_demo_mat_datafile_rman.sql (can co backup va TS_DEMO).
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT / AS SYSDBA
ALTER PLUGGABLE DATABASE laptop CLOSE IMMEDIATE;
HOST rm -f /opt/oracle/oradata/FREE/LAPTOP/ts_demo01.dbf
ALTER PLUGGABLE DATABASE laptop OPEN;
PROMPT Ket qua mong doi: ORA-01157 (khong mo duoc vi thieu datafile)
PAUSE >> Enter de khoi phuc bang RMAN <<
HOST rman target / cmdfile=/tmp/laptop-db/03_quan_tri/05_backup_recovery/rman_khoi_phuc_tablespace.rman
ALTER PLUGGABLE DATABASE laptop OPEN;
ALTER PLUGGABLE DATABASE laptop SAVE STATE;
SELECT name, open_mode FROM v$pdbs;
ALTER SESSION SET CONTAINER = LAPTOP;
SELECT COUNT(*) FROM lap_demo.sample_data;
