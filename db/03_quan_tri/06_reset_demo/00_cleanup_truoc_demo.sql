-- ============================================================
-- 00_cleanup_truoc_demo.sql | Don sach backup RMAN/Data Pump cu, archived log thua va doi tuong thu nghiem
-- KHONG xoa PDB LAPTOP hay du lieu 69 bang (de reset 69 bang ve goc, chay them 00_CHAY_KHOI_TAO_TOAN_BO.sql hoac 06_khoi_phuc_chon_file.sql).
-- Cach chay: @/tmp/laptop-db/03_quan_tri/06_reset_demo/00_cleanup_truoc_demo.sql
-- ============================================================
SET ECHO ON
SET DEFINE OFF
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON

CONNECT / AS SYSDBA

PROMPT === 1. Dung luong o dia TRUOC khi don ===
HOST du -sh /tmp /opt/oracle/oradata/dpdump /opt/oracle/oradata/fra /opt/oracle/oradata/FREE/LAPTOP 2>/dev/null

PROMPT === 2. Don sach backup RMAN, archived log va dong bo Control File ===
HOST printf "CROSSCHECK BACKUP;\nDELETE NOPROMPT EXPIRED BACKUP;\nDELETE NOPROMPT BACKUP;\nCROSSCHECK ARCHIVELOG ALL;\nDELETE NOPROMPT EXPIRED ARCHIVELOG ALL;\nDELETE NOPROMPT ARCHIVELOG ALL;\nEXIT;\n" | rman target /
HOST rm -f /tmp/laptop*.bkp /tmp/c-* /tmp/rman_ts_*.rman /tmp/init_laptop_demo.ora

PROMPT === 3. Don sach file Data Pump (.dmp, .log) cu ===
HOST rm -f /opt/oracle/oradata/dpdump/*.dmp /opt/oracle/oradata/dpdump/*.log

PROMPT === 4. Don doi tuong thu nghiem neu con sot (TS_DEMO, LAP_DEMO, LAPSTORE_COPY...) ===
ALTER SESSION SET CONTAINER = LAPTOP;
BEGIN
  FOR t IN (SELECT table_name FROM dba_tables WHERE owner = 'LAPSTORE' AND table_name = 'VARIANT_TS_DEMO') LOOP
    EXECUTE IMMEDIATE 'DROP TABLE lapstore.variant_ts_demo PURGE';
    DBMS_OUTPUT.PUT_LINE('Da xoa bang thu nghiem: LAPSTORE.VARIANT_TS_DEMO');
  END LOOP;
  FOR u IN (SELECT username FROM dba_users WHERE username IN ('LAP_DEMO', 'LAPSTORE_COPY', 'LAP_NV1', 'LAP_A', 'LAP_B', 'LAP_C')) LOOP
    EXECUTE IMMEDIATE 'DROP USER ' || u.username || ' CASCADE';
    DBMS_OUTPUT.PUT_LINE('Da xoa user thu nghiem: ' || u.username);
  END LOOP;
  FOR t IN (SELECT tablespace_name FROM dba_tablespaces WHERE tablespace_name IN ('TS_DEMO', 'TS_DEMO_X')) LOOP
    EXECUTE IMMEDIATE 'DROP TABLESPACE ' || t.tablespace_name || ' INCLUDING CONTENTS AND DATAFILES';
    DBMS_OUTPUT.PUT_LINE('Da xoa tablespace thu nghiem: ' || t.tablespace_name);
  END LOOP;
END;
/

PROMPT === 5. Dung luong o dia SAU khi don ===
HOST du -sh /tmp /opt/oracle/oradata/dpdump /opt/oracle/oradata/fra /opt/oracle/oradata/FREE/LAPTOP 2>/dev/null
SELECT file_type, percent_space_used, number_of_files FROM v$recovery_area_usage WHERE number_of_files > 0;
PROMPT === DA DON SACH BACKUP, LOG VA DOI TUONG THU NGHIEM ===
