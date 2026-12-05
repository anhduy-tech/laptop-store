-- ============================================================
-- 03_tao_user_chu_so_huu.sql | DE THI MUC 2: user MOI, quota, quyen toi thieu
-- LAPSTORE la chu so huu schema (so huu toan bo bang). Ung dung KHONG ket noi bang user nay
-- khi chay that (xem 04_bao_mat_ung_dung: moi cong dung mot user rieng).
-- Chay bang SYS trong PDB LAPTOP.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT / AS SYSDBA
WHENEVER SQLERROR EXIT SQL.SQLCODE
ALTER SESSION SET CONTAINER = LAPTOP;

CREATE USER lapstore IDENTIFIED BY "LapStore_2026"
  DEFAULT TABLESPACE ts_lapstore
  TEMPORARY TABLESPACE ts_lapstore_temp
  QUOTA UNLIMITED ON ts_lapstore;

-- Quyen he thong toi thieu de tao cau truc (khong co quyen DBA)
GRANT CREATE SESSION, CREATE TABLE, CREATE SEQUENCE, CREATE VIEW,
      CREATE PROCEDURE, CREATE TRIGGER, CREATE TYPE, CREATE SYNONYM TO lapstore;

COL username FORMAT A14
COL default_tablespace FORMAT A18
COL temporary_tablespace FORMAT A20
SELECT username, account_status, default_tablespace, temporary_tablespace FROM dba_users WHERE username = 'LAPSTORE';
COL tablespace_name FORMAT A18
SELECT username, tablespace_name, max_bytes FROM dba_ts_quotas WHERE username = 'LAPSTORE';
SELECT grantee, privilege FROM dba_sys_privs WHERE grantee = 'LAPSTORE' ORDER BY privilege;
WHENEVER SQLERROR CONTINUE
