-- Nguoi dung, quota, profile, tai khoan common/local (slide Chuong 3 phan 1) | De thi muc 4 - Quan tri nguoi dung
SET ECHO ON
SET LINESIZE 230 PAGESIZE 60 WRAP OFF FEEDBACK ON VERIFY OFF SQLBLANKLINES ON
CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER = LAPTOP;

COL username FORMAT A20
COL profile FORMAT A18
COL default_tablespace FORMAT A18
COL temporary_tablespace FORMAT A20
PROMPT === Danh sach user cua de tai ===
SELECT username, account_status, profile, default_tablespace, temporary_tablespace, created, lock_date, expiry_date
FROM dba_users WHERE username LIKE 'LAP%' ORDER BY username;
PAUSE >> Enter <<
PROMPT === Quota tren tablespace ===
COL tablespace_name FORMAT A18
SELECT username, tablespace_name, ROUND(bytes/1024/1024,2) AS dung_mb, DECODE(max_bytes,-1,'UNLIMITED',ROUND(max_bytes/1024/1024)||' MB') AS han_muc
FROM dba_ts_quotas WHERE username LIKE 'LAP%' ORDER BY username;
PAUSE >> Enter <<
PROMPT === Profile va gioi han tai nguyen ===
SELECT profile, resource_name, resource_type, limit FROM dba_profiles WHERE profile IN ('LAP_APP_PROFILE','LAP_STAFF_PROFILE','DEFAULT') ORDER BY profile, resource_type, resource_name;
PAUSE >> Enter <<
PROMPT === User common (C##) va user local, tu CDB$ROOT ===
ALTER SESSION SET CONTAINER = CDB$ROOT;
COL con_id FORMAT 99
SELECT con_id, username, common FROM cdb_users WHERE username IN ('LAPSTORE','LAPTOP_ADMIN','SYS','SYSTEM') OR username LIKE 'C##%' ORDER BY con_id, username;
