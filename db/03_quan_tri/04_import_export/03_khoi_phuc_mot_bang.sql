-- ============================================================
-- Khoi phuc MOT BANG tu file dump (table_exists_action=TRUNCATE giu nguyen quyen da GRANT tren bang)
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
@@../_sys_laptop.sql
SELECT COUNT(*) AS truoc_khi_xoa FROM lapstore.notification_log;
DELETE FROM lapstore.notification_log;
COMMIT;
SELECT COUNT(*) AS sau_khi_xoa FROM lapstore.notification_log;
PAUSE >> Enter de nap lai tu file dump <<
HOST impdp system/"$ORACLE_PWD"@//localhost:1521/LAPTOP directory=DP_DIR dumpfile=lapstore.dmp logfile=imp_one_table.log tables=LAPSTORE.NOTIFICATION_LOG table_exists_action=TRUNCATE
SELECT COUNT(*) AS sau_khi_nap_lai FROM lapstore.notification_log;
