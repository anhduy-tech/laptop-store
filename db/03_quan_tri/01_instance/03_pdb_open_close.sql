-- ============================================================
-- DE THI MUC 4 - Instance: READ ONLY va RESTRICTED o muc PDB (NHANH, khong tat instance)
-- Slide Chuong 1: ALTER PLUGGABLE DATABASE ... OPEN / CLOSE. Nen dung khi demo tren lop.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT / AS SYSDBA
SELECT name, open_mode, restricted FROM v$pdbs;
PAUSE >> Enter <<

PROMPT === A. PDB LAPTOP o che do READ ONLY ===
ALTER PLUGGABLE DATABASE laptop CLOSE IMMEDIATE;
ALTER PLUGGABLE DATABASE laptop OPEN READ ONLY;
SELECT name, open_mode, restricted FROM v$pdbs;
HOST sleep 5
CONNECT lapstore/LapStore_2026@//localhost:1521/LAPTOP
SELECT COUNT(*) AS so_thuong_hieu FROM brand;
INSERT INTO brand (name) VALUES ('THU GHI KHI READ ONLY');
PROMPT Doc duoc, ghi bi chan: ORA-16000
CONNECT / AS SYSDBA
PAUSE >> Enter de sang RESTRICTED <<

PROMPT === B. PDB LAPTOP o che do RESTRICTED ===
ALTER PLUGGABLE DATABASE laptop CLOSE IMMEDIATE;
ALTER PLUGGABLE DATABASE laptop OPEN RESTRICTED;
SELECT name, open_mode, restricted FROM v$pdbs;
HOST sleep 5
CONNECT lapstore/LapStore_2026@//localhost:1521/LAPTOP
PROMPT Ket qua mong doi: ORA-01035 (chi user co quyen RESTRICTED SESSION)
CONNECT sys/ChangeMe_123@//localhost:1521/LAPTOP AS SYSDBA
SELECT USER AS dang_nhap_la, SYS_CONTEXT('USERENV','CON_NAME') AS container FROM dual;
CONNECT / AS SYSDBA
PAUSE >> Enter de tro lai READ WRITE <<

PROMPT === C. Tro lai READ WRITE va luu trang thai ===
ALTER PLUGGABLE DATABASE laptop CLOSE IMMEDIATE;
ALTER PLUGGABLE DATABASE laptop OPEN READ WRITE;
ALTER PLUGGABLE DATABASE laptop SAVE STATE;
SELECT name, open_mode, restricted FROM v$pdbs;
