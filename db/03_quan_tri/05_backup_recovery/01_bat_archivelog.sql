-- ============================================================
-- Bat che do ARCHIVELOG (bat buoc de khoi phuc datafile). Chi chay MOT lan; anh huong toan CDB, can restart.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT / AS SYSDBA
SELECT log_mode FROM v$database;
HOST mkdir -p /opt/oracle/oradata/fra
ALTER SYSTEM SET db_recovery_file_dest_size = 10G SCOPE = BOTH;
ALTER SYSTEM SET db_recovery_file_dest = '/opt/oracle/oradata/fra' SCOPE = BOTH;
PAUSE >> Enter de khoi dong lai o che do MOUNT va bat ARCHIVELOG <<
SHUTDOWN IMMEDIATE
STARTUP MOUNT
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;
ARCHIVE LOG LIST
SELECT log_mode FROM v$database;
BEGIN
  FOR p IN (SELECT name FROM v$pdbs WHERE name = 'LAPTOP' AND open_mode = 'MOUNTED') LOOP
    EXECUTE IMMEDIATE 'ALTER PLUGGABLE DATABASE laptop OPEN READ WRITE';
  END LOOP;
END;
/
ALTER PLUGGABLE DATABASE laptop SAVE STATE;
SELECT name, open_mode, restricted FROM v$pdbs;
