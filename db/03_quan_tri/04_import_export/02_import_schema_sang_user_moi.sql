-- ============================================================
-- DE THI MUC 4 - IMPORT (nhap) schema: nap file dump vao schema moi LAPSTORE_COPY (REMAP_SCHEMA) de chung minh khoi phuc duoc
-- Can chay 01_export_schema_lapstore.sql truoc.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
@@../_sys_laptop.sql
BEGIN
  FOR u IN (SELECT username FROM dba_users WHERE username = 'LAPSTORE_COPY') LOOP EXECUTE IMMEDIATE 'DROP USER lapstore_copy CASCADE'; END LOOP;
END;
/
CREATE USER lapstore_copy IDENTIFIED BY "Copy_2026" DEFAULT TABLESPACE ts_lapstore TEMPORARY TABLESPACE ts_lapstore_temp QUOTA UNLIMITED ON ts_lapstore;
GRANT CREATE SESSION TO lapstore_copy;
PAUSE >> Enter de import <<
HOST impdp system/"$ORACLE_PWD"@//localhost:1521/LAPTOP directory=DP_DIR dumpfile=lapstore.dmp logfile=imp_lapstore.log remap_schema=LAPSTORE:LAPSTORE_COPY
SELECT (SELECT COUNT(*) FROM lapstore.product) AS goc, (SELECT COUNT(*) FROM lapstore_copy.product) AS ban_sao FROM dual;
SELECT owner, COUNT(*) AS so_bang FROM dba_tables WHERE owner IN ('LAPSTORE','LAPSTORE_COPY') GROUP BY owner ORDER BY owner;
PAUSE >> Enter de don dep <<
DROP USER lapstore_copy CASCADE;
