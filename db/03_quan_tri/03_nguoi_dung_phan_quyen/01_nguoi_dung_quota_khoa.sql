-- ============================================================
-- DE THI MUC 4 - QUAN TRI NGUOI DUNG (slide Chuong 3 phan 1): tao user, quota, dang nhap, khoa/mo khoa, het han mat khau
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
@@../_sys_laptop.sql
COL username FORMAT A12
COL account_status FORMAT A18
COL tablespace_name FORMAT A16
BEGIN
  FOR u IN (SELECT username FROM dba_users WHERE username IN ('LAP_NV1','LAP_NV2')) LOOP
    EXECUTE IMMEDIATE 'DROP USER ' || u.username || ' CASCADE';
  END LOOP;
END;
/
PROMPT === 1. Tao user: nv1 co quota 1M, nv2 khong co quota ===
CREATE USER lap_nv1 IDENTIFIED BY "Nv1_2026" DEFAULT TABLESPACE ts_lapstore TEMPORARY TABLESPACE ts_lapstore_temp QUOTA 1M ON ts_lapstore;
CREATE USER lap_nv2 IDENTIFIED BY "Nv2_2026" DEFAULT TABLESPACE ts_lapstore TEMPORARY TABLESPACE ts_lapstore_temp;
SELECT username, account_status, default_tablespace, temporary_tablespace FROM dba_users WHERE username LIKE 'LAP_NV%';
SELECT username, tablespace_name, max_bytes FROM dba_ts_quotas WHERE username LIKE 'LAP_NV%';
PAUSE >> Enter <<

PROMPT === 2. Chua co CREATE SESSION thi khong dang nhap duoc ===
CONNECT lap_nv1/Nv1_2026@//localhost:1521/LAPTOP
PROMPT Ket qua mong doi: ORA-01045 (user lacks CREATE SESSION privilege)
@@../_sys_laptop.sql
GRANT CREATE SESSION, CREATE TABLE TO lap_nv1, lap_nv2;
PAUSE >> Enter <<

PROMPT === 3. Quota: nv1 co quota thi tao bang va them du lieu duoc, nv2 khong co quota thi bi chan ===
CONNECT lap_nv1/Nv1_2026@//localhost:1521/LAPTOP
CREATE TABLE t_nv1 (id NUMBER, ten VARCHAR2(40));
INSERT INTO t_nv1 VALUES (1, 'nv1 co quota');
COMMIT;
CONNECT lap_nv2/Nv2_2026@//localhost:1521/LAPTOP
CREATE TABLE t_nv2 (id NUMBER, ten VARCHAR2(40));
INSERT INTO t_nv2 VALUES (1, 'nv2 khong quota');
PROMPT Ket qua mong doi: ORA-01950 (no privileges on tablespace TS_LAPSTORE)
@@../_sys_laptop.sql
ALTER USER lap_nv2 QUOTA 500K ON ts_lapstore;
SELECT username, tablespace_name, bytes, max_bytes FROM dba_ts_quotas WHERE username LIKE 'LAP_NV%' ORDER BY username;
PAUSE >> Enter <<

PROMPT === 4. Khoa / mo khoa tai khoan ===
ALTER USER lap_nv1 ACCOUNT LOCK;
SELECT username, account_status, lock_date FROM dba_users WHERE username = 'LAP_NV1';
CONNECT lap_nv1/Nv1_2026@//localhost:1521/LAPTOP
PROMPT Ket qua mong doi: ORA-28000 (the account is locked)
@@../_sys_laptop.sql
ALTER USER lap_nv1 ACCOUNT UNLOCK;
SELECT username, account_status FROM dba_users WHERE username = 'LAP_NV1';
PAUSE >> Enter <<

PROMPT === 5. Het han mat khau va doi mat khau ===
ALTER USER lap_nv1 PASSWORD EXPIRE;
SELECT username, account_status, expiry_date FROM dba_users WHERE username = 'LAP_NV1';
ALTER USER lap_nv1 IDENTIFIED BY "Nv1_2027";
SELECT username, account_status FROM dba_users WHERE username = 'LAP_NV1';
PAUSE >> Enter de don dep <<
DROP USER lap_nv1 CASCADE;
DROP USER lap_nv2 CASCADE;
