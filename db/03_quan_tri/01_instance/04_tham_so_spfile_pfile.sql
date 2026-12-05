-- ============================================================
-- Tham so khoi tao, SPFILE / PFILE (slide Chuong 2) - dung open_cursors la tham so an toan, doi duoc khi dang chay
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
SET DEFINE ON
CONNECT / AS SYSDBA
COL name FORMAT A22
COL value FORMAT A40
SHOW PARAMETERS spfile
SELECT name, value, isdefault, ismodified, issys_modifiable FROM v$parameter WHERE name IN ('open_cursors','processes','sga_target');
COLUMN gt NEW_VALUE oc_cu
SELECT value AS gt FROM v$parameter WHERE name = 'open_cursors';
PAUSE >> Enter de doi open_cursors thanh 400 (SCOPE=BOTH: ap dung ngay va ghi vao spfile) <<
ALTER SYSTEM SET open_cursors = 400 SCOPE = BOTH;
SELECT name, value FROM v$parameter WHERE name = 'open_cursors';
SELECT name, value FROM v$spparameter WHERE name = 'open_cursors';
PAUSE >> Enter de tao PFILE (file van ban) tu SPFILE <<
CREATE PFILE = '/tmp/init_laptop_demo.ora' FROM SPFILE;
HOST head -15 /tmp/init_laptop_demo.ora
PAUSE >> Enter de khoi phuc gia tri cu <<
ALTER SYSTEM SET open_cursors = &oc_cu SCOPE = BOTH;
SELECT name, value FROM v$parameter WHERE name = 'open_cursors';
SET DEFINE OFF
