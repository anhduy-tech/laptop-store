-- ============================================================
-- DE THI MUC 4 - Instance: READ ONLY va RESTRICTED SESSION o muc toan instance (can khoi dong lai, cham)
-- Neu it thoi gian dung 03_pdb_open_close.sql (chi doi che do cua PDB LAPTOP, nhanh hon).
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT / AS SYSDBA
PROMPT === A. Mo database o che do READ ONLY (phai o trang thai MOUNT) ===
SHUTDOWN IMMEDIATE
STARTUP MOUNT
ALTER DATABASE OPEN READ ONLY;
SELECT name, open_mode FROM v$database;
BEGIN
  FOR p IN (SELECT name FROM v$pdbs WHERE name = 'LAPTOP' AND open_mode = 'MOUNTED') LOOP
    EXECUTE IMMEDIATE 'ALTER PLUGGABLE DATABASE laptop OPEN READ ONLY';
  END LOOP;
END;
/
SELECT name, open_mode, restricted FROM v$pdbs;
HOST sleep 5
PAUSE >> Enter de thu ghi du lieu bang user lapstore <<
CONNECT lapstore/LapStore_2026@//localhost:1521/LAPTOP
INSERT INTO brand (name) VALUES ('THU GHI KHI READ ONLY');
PROMPT Ket qua mong doi: ORA-16000 (database dang mo che do chi doc)
CONNECT / AS SYSDBA
PAUSE >> Enter de tro lai READ WRITE <<
SHUTDOWN IMMEDIATE
STARTUP
@@../_open_pdb.sql

PROMPT === B. STARTUP RESTRICT: chi user co quyen RESTRICTED SESSION moi vao duoc ===
SHUTDOWN IMMEDIATE
STARTUP RESTRICT
SELECT instance_name, status, logins FROM v$instance;
PAUSE >> Enter de tat che do restricted <<
ALTER SYSTEM DISABLE RESTRICTED SESSION;
SELECT instance_name, status, logins FROM v$instance;
@@../_open_pdb.sql
