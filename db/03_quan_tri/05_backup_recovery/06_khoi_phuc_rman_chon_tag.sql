-- ============================================================
-- 06_khoi_phuc_rman_chon_tag.sql | Khoi phuc tablespace bang RMAN theo dung TAG do nguoi dung nhap
-- Cach chay: @/tmp/laptop-db/03_quan_tri/05_backup_recovery/06_khoi_phuc_rman_chon_tag.sql
-- ============================================================
SET ECHO ON
SET DEFINE ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON

CONNECT / AS SYSDBA

PROMPT === Danh sach cac ban backup RMAN hien co (xem cot Tag) ===
HOST printf "LIST BACKUP SUMMARY;\nEXIT;\n" | rman target /

ACCEPT p_ts  CHAR PROMPT 'Nhap ten tablespace muon khoi phuc (vd: TS_DEMO): ' DEFAULT 'TS_DEMO'
ACCEPT p_tag CHAR PROMPT 'Nhap ten TAG muon khoi phuc (vd: LAP_20261211_151500): '

PAUSE >> Nhan Enter de OFFLINE, RESTORE FROM TAG '&p_tag', RECOVER va ONLINE tablespace &p_ts (Ctrl+C de huy) <<

ALTER SESSION SET CONTAINER = LAPTOP;
ALTER TABLESPACE &p_ts OFFLINE IMMEDIATE;

HOST printf "RESTORE TABLESPACE laptop:&p_ts FROM TAG '&p_tag';\nRECOVER TABLESPACE laptop:&p_ts;\nEXIT;\n" | rman target /

ALTER TABLESPACE &p_ts ONLINE;
SELECT tablespace_name, status FROM dba_tablespaces WHERE tablespace_name = UPPER('&p_ts');
