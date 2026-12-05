-- ============================================================
-- SAO LUU truoc khi demo: export schema LAPSTORE (du lieu + cau truc) thanh ban goc lapstore_baseline.dmp
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
@@../_sys_laptop.sql
HOST mkdir -p /opt/oracle/oradata/dpdump
CREATE OR REPLACE DIRECTORY dp_dir AS '/opt/oracle/oradata/dpdump';
GRANT READ, WRITE ON DIRECTORY dp_dir TO lapstore;
HOST expdp lapstore/LapStore_2026@//localhost:1521/LAPTOP schemas=LAPSTORE directory=DP_DIR dumpfile=lapstore_baseline.dmp logfile=exp_baseline.log reuse_dumpfiles=y
HOST ls -l /opt/oracle/oradata/dpdump/lapstore_baseline.dmp
