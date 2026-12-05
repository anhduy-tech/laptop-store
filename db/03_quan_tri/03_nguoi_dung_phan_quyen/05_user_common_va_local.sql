-- ============================================================
-- User COMMON (C##) va LOCAL trong kien truc multitenant (slide Chuong 3 phan 1)
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER = CDB$ROOT;
SHOW CON_NAME
BEGIN
  FOR u IN (SELECT username FROM dba_users WHERE username = 'C##LAPADMIN') LOOP EXECUTE IMMEDIATE 'DROP USER c##lapadmin CASCADE'; END LOOP;
END;
/
PROMPT === 1. Tao user khong co tien to C## o CDB$ROOT se loi ===
CREATE USER lapadmin2 IDENTIFIED BY "Admin2_2026";
PROMPT Ket qua mong doi: ORA-65096 (invalid common user or role name)
PAUSE >> Enter <<
PROMPT === 2. User common: ten bat dau C##, ton tai o moi container ===
CREATE USER c##lapadmin IDENTIFIED BY "Common_2026" CONTAINER = ALL;
GRANT CREATE SESSION TO c##lapadmin CONTAINER = ALL;
COL username FORMAT A16
SELECT con_id, username, common FROM cdb_users WHERE username = 'C##LAPADMIN' ORDER BY con_id;
PAUSE >> Enter <<
PROMPT === 3. Dang nhap vao PDB LAPTOP bang user common ===
CONNECT c##lapadmin/Common_2026@//localhost:1521/LAPTOP
SHOW USER
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS container FROM dual;
CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER = CDB$ROOT;
DROP USER c##lapadmin CASCADE;
