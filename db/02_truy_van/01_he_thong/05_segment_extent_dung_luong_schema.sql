-- Segment, extent, dung luong theo bang (slide Chuong 2) | De thi muc 4
SET ECHO ON
SET LINESIZE 230 PAGESIZE 60 WRAP OFF FEEDBACK ON VERIFY OFF SQLBLANKLINES ON
CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER = LAPTOP;

COL segment_name FORMAT A32
COL segment_type FORMAT A18
PROMPT === Segment theo loai cua schema LAPSTORE ===
SELECT segment_type, COUNT(*) AS so_segment, ROUND(SUM(bytes)/1024/1024,2) AS mb FROM dba_segments WHERE owner='LAPSTORE' GROUP BY segment_type ORDER BY mb DESC;
PAUSE >> Enter <<
PROMPT === 10 segment lon nhat ===
SELECT segment_name, segment_type, tablespace_name, extents, blocks, ROUND(bytes/1024) AS kb FROM dba_segments WHERE owner='LAPSTORE' ORDER BY bytes DESC FETCH FIRST 10 ROWS ONLY;
PAUSE >> Enter <<
PROMPT === Cac extent cua bang CUSTOMER_ORDER ===
SELECT extent_id, file_id, block_id, blocks, ROUND(bytes/1024) AS kb FROM dba_extents WHERE owner='LAPSTORE' AND segment_name='CUSTOMER_ORDER' ORDER BY extent_id;
PROMPT === Kich thuoc block ===
SELECT value AS db_block_size FROM v$parameter WHERE name='db_block_size';
