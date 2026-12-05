-- ============================================================
-- DE THI MUC 4 - CHUC DANH = ROLE (slide Chuong 3 phan 3): tao role, gan quyen cho role, gan role cho user / role khac,
-- role mac dinh, SET ROLE, role co mat khau, thu hoi, xoa. Dung bang that cua LAPSTORE.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
@@../_sys_laptop.sql
COL role FORMAT A20
COL grantee FORMAT A18
COL granted_role FORMAT A20
COL privilege FORMAT A22
BEGIN
  FOR u IN (SELECT username FROM dba_users WHERE username IN ('LAP_NV1','LAP_NV2')) LOOP EXECUTE IMMEDIATE 'DROP USER ' || u.username || ' CASCADE'; END LOOP;
  FOR r IN (SELECT role FROM dba_roles WHERE role LIKE 'LAP_DEMO_%') LOOP EXECUTE IMMEDIATE 'DROP ROLE ' || r.role; END LOOP;
END;
/
PROMPT === 1. Role dinh san CONNECT, RESOURCE, DBA co nhung quyen gi ===
SELECT role, privilege FROM role_sys_privs WHERE role IN ('CONNECT','RESOURCE') ORDER BY role, privilege;
PAUSE >> Enter <<

PROMPT === 2. Tao role va gan quyen cho role ===
CREATE ROLE lap_demo_xem;                                   -- chi xem
CREATE ROLE lap_demo_ban;                                   -- ban hang
CREATE ROLE lap_demo_bimat IDENTIFIED BY "Role_2026";       -- role co mat khau
GRANT CREATE SESSION TO lap_demo_xem;
CONNECT lapstore/LapStore_2026@//localhost:1521/LAPTOP
GRANT SELECT ON brand TO lap_demo_xem;
GRANT SELECT ON product TO lap_demo_xem;
GRANT SELECT, INSERT, UPDATE ON customer TO lap_demo_ban;
GRANT SELECT, INSERT ON customer_order TO lap_demo_ban;
GRANT SELECT ON refund TO lap_demo_bimat;
@@../_sys_laptop.sql
GRANT lap_demo_xem TO lap_demo_ban;                         -- role long role
SELECT grantee, granted_role, admin_option FROM dba_role_privs WHERE grantee LIKE 'LAP_DEMO%';
PAUSE >> Enter <<

PROMPT === 3. Gan role cho user, dat role mac dinh ===
CREATE USER lap_nv1 IDENTIFIED BY "Nv1_2026" DEFAULT TABLESPACE ts_lapstore;
GRANT lap_demo_xem, lap_demo_ban, lap_demo_bimat TO lap_nv1;
ALTER USER lap_nv1 DEFAULT ROLE lap_demo_xem;
SELECT grantee, granted_role, default_role FROM dba_role_privs WHERE grantee = 'LAP_NV1' ORDER BY granted_role;
PAUSE >> Enter <<

PROMPT === 4. Dang nhap bang nv1: chi role mac dinh co hieu luc, SET ROLE de bat them ===
CONNECT lap_nv1/Nv1_2026@//localhost:1521/LAPTOP
SELECT * FROM session_roles;
SELECT COUNT(*) AS so_thuong_hieu FROM lapstore.brand;
INSERT INTO lapstore.customer (phone, full_name) VALUES ('0999000111', 'Khach thu role');
PROMPT Ket qua mong doi: ORA-01031 (role ban hang chua duoc bat)
SET ROLE lap_demo_ban;
SELECT * FROM session_roles;
SELECT COUNT(*) AS so_khach FROM lapstore.customer;
SELECT COUNT(*) FROM lapstore.refund;
PROMPT Ket qua mong doi: ORA-00942 (role bimat co mat khau chua duoc bat)
SET ROLE lap_demo_bimat;
PROMPT Ket qua mong doi: ORA-01979 (thieu mat khau role)
SET ROLE lap_demo_bimat IDENTIFIED BY "Role_2026";
SELECT COUNT(*) AS so_hoan_tien FROM lapstore.refund;
SET ROLE ALL EXCEPT lap_demo_bimat;
SELECT * FROM session_roles;
SET ROLE NONE;
@@../_sys_laptop.sql
PAUSE >> Enter <<

PROMPT === 5. Truy van thong tin role, thu hoi, xoa ===
SELECT role, password_required FROM dba_roles WHERE role LIKE 'LAP_DEMO%' ORDER BY role;
SELECT role, owner, table_name, privilege FROM role_tab_privs WHERE role LIKE 'LAP_DEMO%' ORDER BY role, table_name;
REVOKE lap_demo_ban FROM lap_nv1;
DROP ROLE lap_demo_bimat;
DROP ROLE lap_demo_ban;
DROP ROLE lap_demo_xem;
DROP USER lap_nv1 CASCADE;
