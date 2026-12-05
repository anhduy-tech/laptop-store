-- 5 truy van thong tin tablespace/datafile theo slide Chuong 2 + dung luong | De thi muc 4 - Tablespace & Datafile
SET ECHO ON
SET LINESIZE 230 PAGESIZE 60 WRAP OFF FEEDBACK ON VERIFY OFF SQLBLANKLINES ON
CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER = LAPTOP;

COL tablespace_name FORMAT A20
COL file_name FORMAT A62
PROMPT === 1. Ten va vi tri datafile cua tung tablespace ===
SELECT tablespace_name, file_name FROM dba_data_files ORDER BY tablespace_name, file_id;
PAUSE >> Enter <<
PROMPT === 2. Moi tablespace: so datafile va trang thai ===
SELECT t.tablespace_name, t.status, t.contents, COUNT(f.file_id) AS so_datafile
FROM dba_tablespaces t LEFT JOIN dba_data_files f ON f.tablespace_name = t.tablespace_name
GROUP BY t.tablespace_name, t.status, t.contents ORDER BY t.tablespace_name;
PAUSE >> Enter <<
PROMPT === 3. Datafile co bat tu mo rong khong ===
SELECT file_name, autoextensible, ROUND(maxbytes/1024/1024) AS max_mb, ROUND(increment_by*8192/1024/1024) AS buoc_mb FROM dba_data_files ORDER BY file_id;
PAUSE >> Enter <<
PROMPT === 4. Dung luong va ngay tao cua tung datafile ===
SELECT f.file_name, ROUND(f.bytes/1024/1024) AS mb, d.creation_time
FROM dba_data_files f JOIN v$datafile d ON d.file# = f.file_id ORDER BY d.creation_time;
PAUSE >> Enter <<
PROMPT === 5. Tong dung luong va % da dung cua tung tablespace ===
SELECT tablespace_name, ROUND(tablespace_size*8192/1024/1024,1) AS tong_mb, ROUND(used_space*8192/1024/1024,1) AS da_dung_mb, ROUND(used_percent,2) AS phan_tram
FROM dba_tablespace_usage_metrics ORDER BY tablespace_name;
SELECT tablespace_name, ROUND(SUM(bytes)/1024/1024,1) AS trong_mb FROM dba_free_space GROUP BY tablespace_name ORDER BY 1;
PAUSE >> Enter <<
PROMPT === Tablespace tam (temp) ===
SELECT tablespace_name, file_name, ROUND(bytes/1024/1024) AS mb FROM dba_temp_files;
