-- ============================================================
-- 05_sao_luu_rman_theo_thoi_gian.sql | Sao luu RMAN PDB LAPTOP co gan TAG & ten file theo thoi gian (YYYYMMDD_HH24MISS)
-- Can bat ARCHIVELOG truoc (01_bat_archivelog.sql).
-- Cach chay: @/tmp/laptop-db/03_quan_tri/05_backup_recovery/05_sao_luu_rman_theo_thoi_gian.sql
-- ============================================================
SET ECHO ON
SET DEFINE ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON

CONNECT / AS SYSDBA
SELECT log_mode FROM v$database;

COLUMN ts NEW_VALUE v_ts NOPRINT
SELECT TO_CHAR(SYSDATE, 'YYYYMMDD_HH24MISS') AS ts FROM dual;

PROMPT === Tao ban sao luu RMAN voi TAG = LAP_&v_ts ===
HOST printf "CONFIGURE CONTROLFILE AUTOBACKUP ON;\nCONFIGURE CONTROLFILE AUTOBACKUP FORMAT FOR DEVICE TYPE DISK TO '/tmp/%%F';\nBACKUP INCREMENTAL LEVEL 0 PLUGGABLE DATABASE laptop TAG 'LAP_&v_ts' FORMAT '/tmp/laptop_&v_ts._%%U.bkp';\nBACKUP ARCHIVELOG ALL NOT BACKED UP 1 TIMES TAG 'ARCH_&v_ts' FORMAT '/tmp/laptop_arch_&v_ts._%%U.bkp';\nLIST BACKUP SUMMARY;\n" > /tmp/rman_ts_&v_ts..rman
HOST rman target / cmdfile=/tmp/rman_ts_&v_ts..rman
HOST rm -f /tmp/rman_ts_&v_ts..rman
