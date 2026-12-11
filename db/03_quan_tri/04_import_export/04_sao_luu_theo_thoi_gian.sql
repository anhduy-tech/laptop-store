-- ============================================================
-- 04_sao_luu_theo_thoi_gian.sql | Sao luu Data Pump schema LAPSTORE theo moc thoi gian (YYYYMMDD_HH24MISS)
-- Moi lan chay tao 1 file .dmp rieng theo thoi gian, khong ghi de ban cu.
-- Cach chay: @/tmp/laptop-db/03_quan_tri/04_import_export/04_sao_luu_theo_thoi_gian.sql
-- ============================================================
SET ECHO ON
SET DEFINE ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON

CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER = LAPTOP;

HOST mkdir -p /opt/oracle/oradata/dpdump
CREATE OR REPLACE DIRECTORY dp_dir AS '/opt/oracle/oradata/dpdump';
GRANT READ, WRITE ON DIRECTORY dp_dir TO lapstore;

COLUMN ts NEW_VALUE v_ts NOPRINT
SELECT TO_CHAR(SYSDATE, 'YYYYMMDD_HH24MISS') AS ts FROM dual;

PROMPT === Tao ban sao luu Data Pump: lapstore_&v_ts..dmp ===
HOST expdp lapstore/LapStore_2026@//localhost:1521/LAPTOP schemas=LAPSTORE directory=DP_DIR dumpfile=lapstore_&v_ts..dmp logfile=exp_&v_ts..log

PROMPT === Danh sach cac ban sao luu Data Pump hien co (moi nhat o tren) ===
HOST ls -lht /opt/oracle/oradata/dpdump/*.dmp 2>/dev/null || echo "(Chua co file .dmp)"
