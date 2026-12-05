-- Thong tin sao luu va phuc hoi: log mode, archive log, backup RMAN | De thi muc 4 - khoi phuc datafile
SET ECHO ON
SET LINESIZE 230 PAGESIZE 60 WRAP OFF FEEDBACK ON VERIFY OFF SQLBLANKLINES ON
CONNECT / AS SYSDBA

ALTER SESSION SET CONTAINER = CDB$ROOT;
COL name FORMAT A60
PROMPT === Che do luu nhat ky (can ARCHIVELOG de khoi phuc datafile) ===
SELECT log_mode, force_logging FROM v$database;
ARCHIVE LOG LIST
PAUSE >> Enter <<
PROMPT === Vung phuc hoi (fast recovery area) ===
SELECT name, ROUND(space_limit/1024/1024) AS gioi_han_mb, ROUND(space_used/1024/1024) AS da_dung_mb FROM v$recovery_file_dest;
PAUSE >> Enter <<
PROMPT === Archived log gan day ===
SELECT sequence#, first_time, name FROM v$archived_log ORDER BY sequence# DESC FETCH FIRST 10 ROWS ONLY;
PAUSE >> Enter <<
PROMPT === Cac lan backup RMAN ===
SELECT session_key, input_type, status, TO_CHAR(start_time,'DD/MM HH24:MI') AS bat_dau, ROUND(elapsed_seconds) AS giay
FROM v$rman_backup_job_details ORDER BY start_time DESC FETCH FIRST 10 ROWS ONLY;
SELECT bs.recid, bs.backup_type, bs.incremental_level, bs.completion_time FROM v$backup_set bs ORDER BY bs.completion_time DESC FETCH FIRST 10 ROWS ONLY;
PAUSE >> Enter <<
PROMPT === Datafile can phuc hoi (neu co) va trang thai datafile ===
SELECT file#, status, error, recover FROM v$datafile_header ORDER BY file#;
SELECT * FROM v$recover_file;
