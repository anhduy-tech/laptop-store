-- Thu muc va tien trinh Data Pump | De thi muc 4 - Import/Export
SET ECHO ON
SET LINESIZE 230 PAGESIZE 60 WRAP OFF FEEDBACK ON VERIFY OFF SQLBLANKLINES ON
CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER = LAPTOP;

COL directory_name FORMAT A14
COL directory_path FORMAT A50
SELECT directory_name, directory_path FROM dba_directories ORDER BY directory_name;
SELECT owner_name, job_name, operation, job_mode, state FROM dba_datapump_jobs;
HOST ls -l /opt/oracle/oradata/dpdump
