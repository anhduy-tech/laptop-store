-- ============================================================
-- Mo rong: PROFILE (gioi han tai nguyen, chinh sach mat khau) - slide Chuong 3 nhac "resource limits" trong security domain.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
@@../_sys_laptop.sql
COL profile FORMAT A18
COL resource_name FORMAT A26
BEGIN
  FOR u IN (SELECT username FROM dba_users WHERE username = 'LAP_NV1') LOOP EXECUTE IMMEDIATE 'DROP USER lap_nv1 CASCADE'; END LOOP;
  FOR p IN (SELECT DISTINCT profile FROM dba_profiles WHERE profile = 'LAP_STAFF_PROFILE') LOOP EXECUTE IMMEDIATE 'DROP PROFILE lap_staff_profile CASCADE'; END LOOP;
END;
/
CREATE PROFILE lap_staff_profile LIMIT
  SESSIONS_PER_USER 2 CONNECT_TIME 480 IDLE_TIME 15
  FAILED_LOGIN_ATTEMPTS 3 PASSWORD_LOCK_TIME 1/24
  PASSWORD_LIFE_TIME 90 PASSWORD_REUSE_TIME 180 PASSWORD_REUSE_MAX 3;
SELECT resource_name, limit FROM dba_profiles WHERE profile = 'LAP_STAFF_PROFILE' AND limit <> 'DEFAULT' ORDER BY resource_name;
CREATE USER lap_nv1 IDENTIFIED BY "Nv1_2026" DEFAULT TABLESPACE ts_lapstore PROFILE lap_staff_profile;
GRANT CREATE SESSION TO lap_nv1;
SELECT username, profile, account_status FROM dba_users WHERE username = 'LAP_NV1';
PAUSE >> Enter de thu nhap sai mat khau 3 lan <<
CONNECT lap_nv1/sai1@//localhost:1521/LAPTOP
CONNECT lap_nv1/sai2@//localhost:1521/LAPTOP
CONNECT lap_nv1/sai3@//localhost:1521/LAPTOP
CONNECT lap_nv1/Nv1_2026@//localhost:1521/LAPTOP
PROMPT Ket qua mong doi: ORA-28000 (tai khoan bi khoa vi vuot FAILED_LOGIN_ATTEMPTS)
@@../_sys_laptop.sql
SELECT username, account_status, lock_date FROM dba_users WHERE username = 'LAP_NV1';
ALTER USER lap_nv1 ACCOUNT UNLOCK;
ALTER PROFILE lap_staff_profile LIMIT FAILED_LOGIN_ATTEMPTS 5;
SELECT resource_name, limit FROM dba_profiles WHERE profile = 'LAP_STAFF_PROFILE' AND resource_name = 'FAILED_LOGIN_ATTEMPTS';
PAUSE >> Enter de don dep <<
DROP USER lap_nv1 CASCADE;
DROP PROFILE lap_staff_profile CASCADE;
