-- ============================================================
-- DE THI MUC 4 - PHAN QUYEN (slide Chuong 3 phan 2): quyen he thong WITH ADMIN OPTION (thu hoi KHONG lan truyen),
-- quyen doi tuong WITH GRANT OPTION (thu hoi CO lan truyen). Chuoi A -> B -> C.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
@@../_sys_laptop.sql
COL grantee FORMAT A10
COL privilege FORMAT A16
BEGIN
  FOR u IN (SELECT username FROM dba_users WHERE username IN ('LAP_A','LAP_B','LAP_C')) LOOP
    EXECUTE IMMEDIATE 'DROP USER ' || u.username || ' CASCADE';
  END LOOP;
END;
/
CREATE USER lap_a IDENTIFIED BY "A_2026" DEFAULT TABLESPACE ts_lapstore QUOTA 1M ON ts_lapstore;
CREATE USER lap_b IDENTIFIED BY "B_2026" DEFAULT TABLESPACE ts_lapstore QUOTA 1M ON ts_lapstore;
CREATE USER lap_c IDENTIFIED BY "C_2026" DEFAULT TABLESPACE ts_lapstore QUOTA 1M ON ts_lapstore;
GRANT CREATE SESSION TO lap_a, lap_b, lap_c;

PROMPT === 1. QUYEN HE THONG WITH ADMIN OPTION ===
GRANT CREATE TABLE TO lap_a WITH ADMIN OPTION;
CONNECT lap_a/A_2026@//localhost:1521/LAPTOP
CREATE TABLE tbl_a (id NUMBER, ten VARCHAR2(30));
INSERT INTO tbl_a VALUES (1, 'du lieu cua A');
COMMIT;
GRANT CREATE TABLE TO lap_b WITH ADMIN OPTION;
CONNECT lap_b/B_2026@//localhost:1521/LAPTOP
GRANT CREATE TABLE TO lap_c;
@@../_sys_laptop.sql
SELECT grantee, privilege, admin_option FROM dba_sys_privs WHERE grantee IN ('LAP_A','LAP_B','LAP_C') ORDER BY grantee;
PAUSE >> Enter de thu hoi quyen cua A <<
REVOKE CREATE TABLE FROM lap_a;
SELECT grantee, privilege, admin_option FROM dba_sys_privs WHERE grantee IN ('LAP_A','LAP_B','LAP_C') ORDER BY grantee;
PROMPT Ket qua mong doi: A mat quyen nhung B va C VAN CON (quyen he thong khong lan truyen khi thu hoi)
PAUSE >> Enter <<

PROMPT === 2. QUYEN DOI TUONG WITH GRANT OPTION ===
CONNECT lap_a/A_2026@//localhost:1521/LAPTOP
GRANT SELECT ON tbl_a TO lap_b WITH GRANT OPTION;
CONNECT lap_b/B_2026@//localhost:1521/LAPTOP
GRANT SELECT ON lap_a.tbl_a TO lap_c;
CONNECT lap_c/C_2026@//localhost:1521/LAPTOP
SELECT * FROM lap_a.tbl_a;
@@../_sys_laptop.sql
SELECT grantee, grantor, table_name, privilege, grantable FROM dba_tab_privs WHERE owner = 'LAP_A' ORDER BY grantee;
PAUSE >> Enter de thu hoi quyen cua B <<
CONNECT lap_a/A_2026@//localhost:1521/LAPTOP
REVOKE SELECT ON tbl_a FROM lap_b;
CONNECT lap_c/C_2026@//localhost:1521/LAPTOP
SELECT * FROM lap_a.tbl_a;
PROMPT Ket qua mong doi: ORA-00942 - C mat quyen theo B (quyen doi tuong thu hoi CO lan truyen)
@@../_sys_laptop.sql
SELECT grantee, grantor, table_name, privilege FROM dba_tab_privs WHERE owner = 'LAP_A' ORDER BY grantee;
PAUSE >> Enter de don dep <<
DROP USER lap_a CASCADE;
DROP USER lap_b CASCADE;
DROP USER lap_c CASCADE;
