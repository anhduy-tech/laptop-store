-- Phien dang ket noi: moi cong cua ung dung dung user DB nao | bao mat theo cong
SET ECHO ON
SET LINESIZE 230 PAGESIZE 60 WRAP OFF FEEDBACK ON VERIFY OFF SQLBLANKLINES ON
CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER = LAPTOP;

COL username FORMAT A20
COL program FORMAT A30
COL machine FORMAT A24
PROMPT === Phien ket noi theo user ===
SELECT username, COUNT(*) AS so_phien, MAX(logon_time) AS dang_nhap_gan_nhat FROM v$session WHERE username IS NOT NULL GROUP BY username ORDER BY so_phien DESC;
PAUSE >> Enter <<
PROMPT === Chi tiet phien cua user ung dung ===
SELECT username, program, machine, status, logon_time FROM v$session WHERE username LIKE 'LAP%' ORDER BY username, logon_time;
