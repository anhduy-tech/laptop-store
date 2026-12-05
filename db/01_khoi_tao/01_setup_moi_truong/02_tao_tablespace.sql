-- ============================================================
-- 02_tao_tablespace.sql | DE THI MUC 2: tablespace MOI hoan toan chua du lieu de tai
-- (PDB tao tu PDB$SEED khong co tablespace USERS nen day la tablespace moi that su)
-- Chay bang SYS trong PDB LAPTOP.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT / AS SYSDBA
WHENEVER SQLERROR EXIT SQL.SQLCODE
ALTER SESSION SET CONTAINER = LAPTOP;
SHOW CON_NAME
HOST mkdir -p /opt/oracle/oradata/FREE/LAPTOP

-- Tablespace du lieu (permanent): 300 MB, tu mo rong toi 2 GB
CREATE TABLESPACE ts_lapstore
  DATAFILE '/opt/oracle/oradata/FREE/LAPTOP/ts_lapstore01.dbf' SIZE 300M
  AUTOEXTEND ON NEXT 50M MAXSIZE 2G
  EXTENT MANAGEMENT LOCAL
  SEGMENT SPACE MANAGEMENT AUTO;

-- Tablespace tam (temporary) rieng cho user de tai: dung TEMPFILE (slide Chuong 2)
CREATE TEMPORARY TABLESPACE ts_lapstore_temp
  TEMPFILE '/opt/oracle/oradata/FREE/LAPTOP/ts_lapstore_temp01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

COL tablespace_name FORMAT A20
COL file_name FORMAT A62
SELECT tablespace_name, status, contents, extent_management, segment_space_management
FROM dba_tablespaces ORDER BY tablespace_name;
SELECT tablespace_name, file_name, ROUND(bytes/1024/1024) AS mb, autoextensible
FROM dba_data_files ORDER BY tablespace_name;
SELECT tablespace_name, file_name, ROUND(bytes/1024/1024) AS mb FROM dba_temp_files ORDER BY tablespace_name;
WHENEVER SQLERROR CONTINUE
