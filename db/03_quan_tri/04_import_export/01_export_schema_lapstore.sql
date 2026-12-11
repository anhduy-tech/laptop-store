-- ============================================================
-- DE THI MUC 4 - EXPORT (xuat) mot schema bang Data Pump. Chay trong container qua HOST expdp.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER = LAPTOP;
COL directory_name FORMAT A12
COL directory_path FORMAT A44
HOST mkdir -p /opt/oracle/oradata/dpdump
CREATE OR REPLACE DIRECTORY dp_dir AS '/opt/oracle/oradata/dpdump';
GRANT READ, WRITE ON DIRECTORY dp_dir TO lapstore;
SELECT directory_name, directory_path FROM dba_directories WHERE directory_name = 'DP_DIR';
PAUSE >> Enter de export toan bo schema LAPSTORE <<
HOST expdp lapstore/LapStore_2026@//localhost:1521/LAPTOP schemas=LAPSTORE directory=DP_DIR dumpfile=lapstore.dmp logfile=exp_lapstore.log reuse_dumpfiles=y
HOST ls -l /opt/oracle/oradata/dpdump
PAUSE >> Enter de export rieng cau truc (khong du lieu) va mot so bang <<
HOST expdp lapstore/LapStore_2026@//localhost:1521/LAPTOP schemas=LAPSTORE content=METADATA_ONLY directory=DP_DIR dumpfile=lapstore_ddl.dmp logfile=exp_ddl.log reuse_dumpfiles=y
HOST expdp lapstore/LapStore_2026@//localhost:1521/LAPTOP tables=BRAND,PRODUCT,PRODUCT_VARIANT directory=DP_DIR dumpfile=lapstore_catalog.dmp logfile=exp_catalog.log reuse_dumpfiles=y
HOST ls -l /opt/oracle/oradata/dpdump
