-- ============================================================
-- DE THI MUC 4 - Instance: START va SHUTDOWN (slide Chuong 2: cac giai doan NOMOUNT -> MOUNT -> OPEN, 4 kieu shutdown)
-- Chay bang SYS o CDB$ROOT. Dung ung dung Spring Boot truoc. SHUTDOWN NORMAL/TRANSACTIONAL se cho neu con phien khac.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT / AS SYSDBA
COL instance_name FORMAT A14
COL name FORMAT A14
PROMPT === A. Trang thai instance, database, PDB ===
SELECT instance_name, status, logins, database_status FROM v$instance;
SELECT name, open_mode, log_mode FROM v$database;
SELECT name, open_mode, restricted FROM v$pdbs;
PAUSE >> Enter <<

PROMPT === B. SHUTDOWN IMMEDIATE roi khoi dong tung giai doan: NOMOUNT -> MOUNT -> OPEN ===
SHUTDOWN IMMEDIATE
PAUSE >> Enter de STARTUP NOMOUNT (doc spfile, tao SGA va background process) <<
STARTUP NOMOUNT
SELECT status FROM v$instance;
PAUSE >> Enter de MOUNT (doc control file) <<
ALTER DATABASE MOUNT;
SELECT status FROM v$instance;
PAUSE >> Enter de OPEN (mo datafile va redo log) <<
ALTER DATABASE OPEN;
SELECT status FROM v$instance;
@@../_open_pdb.sql
PAUSE >> Enter de sang SHUTDOWN NORMAL <<

PROMPT === C. SHUTDOWN NORMAL (cho moi phien tu thoat) ===
SHUTDOWN NORMAL
STARTUP
@@../_open_pdb.sql
PAUSE >> Enter de sang SHUTDOWN TRANSACTIONAL <<

PROMPT === D. SHUTDOWN TRANSACTIONAL (cho giao dich dang chay ket thuc) ===
PROMPT Goi y demo: mo cua so 2, dang nhap lapstore, INSERT mot dong (khong COMMIT); lenh duoi se treo den khi ROLLBACK/COMMIT.
SHUTDOWN TRANSACTIONAL
STARTUP
@@../_open_pdb.sql
PAUSE >> Enter de sang SHUTDOWN ABORT <<

PROMPT === E. SHUTDOWN ABORT (nhu mat dien, lan mo sau phai instance recovery) ===
SHUTDOWN ABORT
STARTUP
@@../_open_pdb.sql
PAUSE >> Enter de sang STARTUP FORCE <<

PROMPT === F. STARTUP FORCE (= SHUTDOWN ABORT roi STARTUP khi instance dang chay) ===
STARTUP FORCE
@@../_open_pdb.sql
PROMPT Xong phan START / SHUTDOWN.
