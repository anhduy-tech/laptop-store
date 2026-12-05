-- Quyen he thong, quyen doi tuong, role (chuc danh) (slide Chuong 3 phan 2-3) | De thi muc 4
SET ECHO ON
SET LINESIZE 230 PAGESIZE 60 WRAP OFF FEEDBACK ON VERIFY OFF SQLBLANKLINES ON
CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER = LAPTOP;

COL grantee FORMAT A20
COL privilege FORMAT A28
COL granted_role FORMAT A20
COL table_name FORMAT A26
PROMPT === Quyen he thong cua cac user de tai ===
SELECT grantee, privilege, admin_option FROM dba_sys_privs WHERE grantee LIKE 'LAP%' ORDER BY grantee, privilege;
PAUSE >> Enter <<
PROMPT === Role duoc gan cho user (chuc danh) ===
SELECT grantee, granted_role, admin_option, default_role FROM dba_role_privs WHERE grantee LIKE 'LAP%' ORDER BY grantee;
PAUSE >> Enter <<
PROMPT === Quyen doi tuong cua tung role tren bang cua LAPSTORE (tom tat) ===
SELECT grantee, COUNT(*) AS so_bang, SUM(CASE WHEN privilege='SELECT' THEN 1 ELSE 0 END) AS xem,
       SUM(CASE WHEN privilege='INSERT' THEN 1 ELSE 0 END) AS them, SUM(CASE WHEN privilege='UPDATE' THEN 1 ELSE 0 END) AS sua,
       SUM(CASE WHEN privilege='DELETE' THEN 1 ELSE 0 END) AS xoa
FROM dba_tab_privs WHERE owner = 'LAPSTORE' AND grantee LIKE 'LAP_R_%' GROUP BY grantee ORDER BY grantee;
PAUSE >> Enter <<
PROMPT === Chi tiet quyen role ban hang tren cac bang don hang ===
SELECT grantee, table_name, privilege FROM dba_tab_privs
WHERE owner='LAPSTORE' AND grantee='LAP_R_SALES' AND table_name IN ('CUSTOMER_ORDER','ORDER_ITEM','PAYMENT') ORDER BY table_name, privilege;
PAUSE >> Enter <<
PROMPT === Quyen cua role dinh san CONNECT, RESOURCE ===
SELECT role, privilege FROM role_sys_privs WHERE role IN ('CONNECT','RESOURCE') ORDER BY role, privilege;
PROMPT === Danh sach role cua de tai ===
SELECT role, password_required FROM dba_roles WHERE role LIKE 'LAP%' ORDER BY role;
