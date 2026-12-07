-- ============================================================
-- Cau truc luu tru: tablespace > segment > extent > block (slide Chuong 2). Chay bang LAPSTORE.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER = LAPTOP;
SELECT value AS db_block_size FROM v$parameter WHERE name = 'db_block_size';
CONNECT lapstore/LapStore_2026@//localhost:1521/LAPTOP
COL segment_name FORMAT A30
COL segment_type FORMAT A16
PROMPT === 1. Kich thuoc block va so segment theo loai ===
SELECT segment_type, COUNT(*) AS so_segment, ROUND(SUM(bytes)/1024/1024, 2) AS mb FROM user_segments GROUP BY segment_type ORDER BY mb DESC;
PAUSE >> Enter <<
PROMPT === 2. 10 segment lon nhat ===
SELECT segment_name, segment_type, tablespace_name, extents, blocks, ROUND(bytes/1024) AS kb FROM user_segments ORDER BY bytes DESC FETCH FIRST 10 ROWS ONLY;
PAUSE >> Enter <<
PROMPT === 3. Segment lon len theo extent ===
CREATE TABLE seg_demo (id NUMBER, pad VARCHAR2(200)) TABLESPACE ts_lapstore;
SELECT COUNT(*) AS so_segment FROM user_segments WHERE segment_name = 'SEG_DEMO';
PROMPT (Bang moi tao thuong chua co segment: deferred segment creation)
INSERT INTO seg_demo SELECT LEVEL, RPAD('x', 200, 'x') FROM dual CONNECT BY LEVEL <= 100;
COMMIT;
SELECT segment_name, extents, blocks, ROUND(bytes/1024) AS kb FROM user_segments WHERE segment_name = 'SEG_DEMO';
PAUSE >> Enter de them 50.000 dong <<
INSERT INTO seg_demo SELECT LEVEL, RPAD('x', 200, 'x') FROM dual CONNECT BY LEVEL <= 50000;
COMMIT;
SELECT segment_name, extents, blocks, ROUND(bytes/1024) AS kb FROM user_segments WHERE segment_name = 'SEG_DEMO';
SELECT extent_id, tablespace_name, blocks, ROUND(bytes/1024) AS kb FROM user_extents WHERE segment_name = 'SEG_DEMO' ORDER BY extent_id;
PAUSE >> Enter de don dep <<
DROP TABLE seg_demo PURGE;
