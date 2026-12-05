-- Kien truc Oracle: instance, database, PDB, SGA, tham so (slide Chuong 1-2) | De thi muc 4 - Instance
SET ECHO ON
SET LINESIZE 230 PAGESIZE 60 WRAP OFF FEEDBACK ON VERIFY OFF SQLBLANKLINES ON
CONNECT / AS SYSDBA

PROMPT === Instance va database (chay o CDB$ROOT) ===
ALTER SESSION SET CONTAINER = CDB$ROOT;
SELECT instance_name, status, logins, database_status, startup_time FROM v$instance;
SELECT name, open_mode, log_mode, cdb FROM v$database;
SELECT con_id, name, open_mode, restricted FROM v$pdbs;
PAUSE >> Enter <<
PROMPT === Bo nho SGA va mot so tham so ===
SHOW SGA
SHOW PARAMETERS sga_target
SHOW PARAMETERS shared_pool_size
SHOW PARAMETERS open_cursors
SHOW PARAMETERS db_recovery_file_dest
SHOW SPPARAMETER open_cursors
PAUSE >> Enter <<
PROMPT === Container hien tai va cac service ===
ALTER SESSION SET CONTAINER = LAPTOP;
SHOW CON_NAME
SELECT name, network_name FROM v$services ORDER BY name;
