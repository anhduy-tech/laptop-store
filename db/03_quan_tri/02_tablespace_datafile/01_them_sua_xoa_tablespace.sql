-- ============================================================
-- DE THI MUC 4 - Tablespace: THEM, SUA, XOA (slide Chuong 2). Dung TS_DEMO, khong dong vao TS_LAPSTORE.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
@@../_sys_laptop.sql
COL tablespace_name FORMAT A18
COL file_name FORMAT A62
COL status FORMAT A10
-- Don dep neu lan truoc chay do
BEGIN
  FOR u IN (SELECT username FROM dba_users WHERE username = 'LAP_DEMO') LOOP
    EXECUTE IMMEDIATE 'DROP USER lap_demo CASCADE';
  END LOOP;
  FOR t IN (SELECT tablespace_name FROM dba_tablespaces WHERE tablespace_name IN ('TS_DEMO','TS_DEMO_X','TS_TEMP_DEMO')) LOOP
    EXECUTE IMMEDIATE 'DROP TABLESPACE ' || t.tablespace_name || ' INCLUDING CONTENTS AND DATAFILES';
  END LOOP;
END;
/
PROMPT === 1. Cac tablespace hien co ===
SELECT tablespace_name, status, contents, extent_management, segment_space_management FROM dba_tablespaces ORDER BY 1;
PAUSE >> Enter <<

PROMPT === 2. THEM tablespace va them datafile ===
CREATE SMALLFILE TABLESPACE ts_demo DATAFILE '/opt/oracle/oradata/FREE/LAPTOP/ts_demo01.dbf' SIZE 20M AUTOEXTEND OFF;
ALTER TABLESPACE ts_demo ADD DATAFILE '/opt/oracle/oradata/FREE/LAPTOP/ts_demo02.dbf' SIZE 10M;
SELECT file_id, tablespace_name, file_name, ROUND(bytes/1024/1024) AS mb, autoextensible FROM dba_data_files WHERE tablespace_name = 'TS_DEMO' ORDER BY file_id;
PAUSE >> Enter <<

PROMPT === 3. SUA tablespace: doi ten, doi kich thuoc datafile, offline/online ===
ALTER TABLESPACE ts_demo RENAME TO ts_demo_x;
SELECT tablespace_name, status FROM dba_tablespaces WHERE tablespace_name LIKE 'TS_DEMO%';
ALTER TABLESPACE ts_demo_x RENAME TO ts_demo;
ALTER DATABASE DATAFILE '/opt/oracle/oradata/FREE/LAPTOP/ts_demo01.dbf' RESIZE 30M;
ALTER TABLESPACE ts_demo OFFLINE NORMAL;
SELECT tablespace_name, status FROM dba_tablespaces WHERE tablespace_name = 'TS_DEMO';
ALTER TABLESPACE ts_demo ONLINE;
PAUSE >> Enter <<

PROMPT === 3b. READ ONLY roi thu ghi du lieu (bai tap Chuong 2) ===
CREATE USER lap_demo IDENTIFIED BY "Demo_2026" DEFAULT TABLESPACE ts_demo QUOTA UNLIMITED ON ts_demo;
GRANT CREATE SESSION, CREATE TABLE TO lap_demo;
CREATE TABLE lap_demo.thu (id NUMBER, ghi_chu VARCHAR2(60)) TABLESPACE ts_demo;
INSERT INTO lap_demo.thu VALUES (1, 'Truoc khi read only');
COMMIT;
ALTER TABLESPACE ts_demo READ ONLY;
SELECT tablespace_name, status FROM dba_tablespaces WHERE tablespace_name = 'TS_DEMO';
INSERT INTO lap_demo.thu VALUES (2, 'Khi tablespace read only');
PROMPT Ket qua mong doi: loi (ORA-01647 hoac ORA-00372): tablespace chi doc, khong ghi duoc
ALTER TABLESPACE ts_demo READ WRITE;
INSERT INTO lap_demo.thu VALUES (3, 'Sau khi mo lai READ WRITE');
COMMIT;
SELECT * FROM lap_demo.thu ORDER BY id;
PAUSE >> Enter <<

PROMPT === 4. Tablespace tam (TEMPORARY): tao, them tempfile, xoa ===
CREATE SMALLFILE TEMPORARY TABLESPACE ts_temp_demo TEMPFILE '/opt/oracle/oradata/FREE/LAPTOP/ts_temp_demo01.dbf' SIZE 10M;
ALTER TABLESPACE ts_temp_demo ADD TEMPFILE '/opt/oracle/oradata/FREE/LAPTOP/ts_temp_demo02.dbf' SIZE 10M;
SELECT tablespace_name, file_name, ROUND(bytes/1024/1024) AS mb FROM dba_temp_files ORDER BY tablespace_name, file_id;
DROP TABLESPACE ts_temp_demo INCLUDING CONTENTS AND DATAFILES;
PAUSE >> Enter <<

PROMPT === 5. XOA tablespace (kem file vat ly) ===
HOST ls -l /opt/oracle/oradata/FREE/LAPTOP/
DROP USER lap_demo CASCADE;
DROP TABLESPACE ts_demo INCLUDING CONTENTS AND DATAFILES;
SELECT tablespace_name FROM dba_tablespaces ORDER BY 1;
HOST ls -l /opt/oracle/oradata/FREE/LAPTOP/
