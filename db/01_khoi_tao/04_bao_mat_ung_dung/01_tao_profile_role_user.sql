-- ============================================================
-- 01_tao_profile_role_user.sql | BAO MAT: moi CONG cua ung dung dung MOT user DB rieng
-- Mo hinh: ROLE (chuc danh) gom quyen -> USER ung dung nhan role. User ung dung chi co CREATE SESSION
-- + role, KHONG so huu bang, KHONG co quota => khong tao/xoa duoc bang, chi lam DML theo ma tran quyen.
-- Chay bang SYS trong PDB LAPTOP (sau khi da co user LAPSTORE).
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT / AS SYSDBA
WHENEVER SQLERROR EXIT SQL.SQLCODE
ALTER SESSION SET CONTAINER = LAPTOP;

-- Profile cho tai khoan dich vu: khong het han mat khau, khong ngat phien nhan roi (connection pool)
DECLARE
  n NUMBER;
  PROCEDURE ensure_role(p_role VARCHAR2) IS
  BEGIN
    SELECT COUNT(*) INTO n FROM dba_roles WHERE role = UPPER(p_role);
    IF n = 0 THEN
      EXECUTE IMMEDIATE 'CREATE ROLE ' || p_role;
    END IF;
  END;
  PROCEDURE ensure_user(p_user VARCHAR2, p_password VARCHAR2, p_role VARCHAR2) IS
  BEGIN
    SELECT COUNT(*) INTO n FROM dba_users WHERE username = UPPER(p_user);
    IF n = 0 THEN
      EXECUTE IMMEDIATE 'CREATE USER ' || p_user || ' IDENTIFIED BY "' || p_password || '"' ||
                        ' DEFAULT TABLESPACE ts_lapstore TEMPORARY TABLESPACE ts_lapstore_temp' ||
                        ' QUOTA 0 ON ts_lapstore PROFILE lap_app_profile';
    ELSE
      EXECUTE IMMEDIATE 'ALTER USER ' || p_user || ' IDENTIFIED BY "' || p_password || '"' ||
                        ' DEFAULT TABLESPACE ts_lapstore TEMPORARY TABLESPACE ts_lapstore_temp' ||
                        ' PROFILE lap_app_profile';
    END IF;
    EXECUTE IMMEDIATE 'GRANT CREATE SESSION TO ' || p_user;
    EXECUTE IMMEDIATE 'GRANT ' || p_role || ' TO ' || p_user;
    EXECUTE IMMEDIATE 'ALTER USER ' || p_user || ' DEFAULT ROLE ' || p_role;
  END;
BEGIN
  SELECT COUNT(*) INTO n FROM dba_profiles WHERE profile = 'LAP_APP_PROFILE';
  IF n = 0 THEN
    EXECUTE IMMEDIATE 'CREATE PROFILE lap_app_profile LIMIT SESSIONS_PER_USER 50 FAILED_LOGIN_ATTEMPTS 10 PASSWORD_LOCK_TIME 1/24 PASSWORD_LIFE_TIME UNLIMITED IDLE_TIME UNLIMITED';
  END IF;

  ensure_role('lap_r_shop');
  ensure_role('lap_r_sales');
  ensure_role('lap_r_consult');
  ensure_role('lap_r_warehouse');
  ensure_role('lap_r_admin');

  ensure_user('lap_app_shop', 'AppShop_2026', 'lap_r_shop');
  ensure_user('lap_app_sales', 'AppSales_2026', 'lap_r_sales');
  ensure_user('lap_app_consult', 'AppConsult_2026', 'lap_r_consult');
  ensure_user('lap_app_warehouse', 'AppWarehouse_2026', 'lap_r_warehouse');
  ensure_user('lap_app_admin', 'AppAdmin_2026', 'lap_r_admin');
END;
/

COL username FORMAT A20
COL profile FORMAT A16
SELECT username, account_status, profile, default_tablespace FROM dba_users WHERE username LIKE 'LAP_APP_%' ORDER BY username;
SELECT grantee, granted_role FROM dba_role_privs WHERE grantee LIKE 'LAP_APP_%' ORDER BY grantee;
WHENEVER SQLERROR CONTINUE
