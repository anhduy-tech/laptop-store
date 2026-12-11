-- ============================================================
-- 00_demo_bao_ve_M8_quan_tri.sql | Kich ban [M8] Demo Quan tri CSDL Oracle (dung PAUSE tung muc)
-- Gom 3 mang: (1) Quan ly Instance & SPFILE/PFILE
--             (2) Quan ly Tablespace & Datafile (tao TS moi, copy data that sang, truy van, READ ONLY, don sach)
--             (3) Truy van danh sach ban sao luu Data Pump (.dmp) & RMAN (TAG) dang co
-- Cach chay trong sqlplus /nolog:
--   @/tmp/laptop-db/03_quan_tri/00_demo_bao_ve_M8_quan_tri.sql
-- ============================================================
SET ECHO ON
SET DEFINE OFF
SET LINESIZE 200 PAGESIZE 60 WRAP OFF TRIMSPOOL ON FEEDBACK ON VERIFY OFF SQLBLANKLINES ON

CONNECT / AS SYSDBA

COL instance_name   FORMAT A14
COL status          FORMAT A12
COL logins          FORMAT A12
COL database_status FORMAT A16
COL name            FORMAT A22
COL open_mode       FORMAT A14
COL log_mode        FORMAT A14
COL restricted      FORMAT A12
COL value           FORMAT A36
COL issys_modifiable FORMAT A16
COL tablespace_name FORMAT A18
COL table_name      FORMAT A22
COL file_name       FORMAT A54
COL autoextensible  FORMAT A14
COL sku             FORMAT A28
COL variant_name    FORMAT A42
COL tag             FORMAT A22
COL handle          FORMAT A52

PROMPT
PROMPT ============================================================
PROMPT [1/3] QUAN LY INSTANCE VA THAM SO KHOI TAO (SPFILE / PFILE)
PROMPT ============================================================
SELECT instance_name, status, logins, database_status FROM v$instance;
SELECT name, open_mode, log_mode FROM v$database;
SELECT name, open_mode, restricted FROM v$pdbs;

PROMPT >>> Xem cac tham so khoi tao va demo doi tham so dong (SCOPE = BOTH) + xuat PFILE:
SHOW PARAMETER spfile
SELECT name, value, issys_modifiable
FROM v$parameter
WHERE name IN ('open_cursors', 'processes', 'sga_target')
ORDER BY name;

COLUMN oc_old NEW_VALUE v_oc_cu NOPRINT
SELECT value AS oc_old FROM v$parameter WHERE name = 'open_cursors';

ALTER SYSTEM SET open_cursors = 400 SCOPE = BOTH;
SELECT name, value FROM v$parameter WHERE name = 'open_cursors';
CREATE PFILE = '/tmp/init_laptop_demo.ora' FROM SPFILE;
HOST head -10 /tmp/init_laptop_demo.ora
SET DEFINE ON
ALTER SYSTEM SET open_cursors = &v_oc_cu SCOPE = BOTH;
SET DEFINE OFF
HOST rm -f /tmp/init_laptop_demo.ora

PAUSE >> Nhan Enter de sang [2/3] Quan ly Tablespace & Datafile (tao TS moi, copy data, truy van) <<

PROMPT
PROMPT ============================================================
PROMPT [2/3] QUAN LY TABLESPACE & DATAFILE (TAO TS_DEMO, COPY DATA TU TS_LAPSTORE)
PROMPT ============================================================
ALTER SESSION SET CONTAINER = LAPTOP;

-- Don truoc neu lan chay truoc bi ngat ngang
BEGIN
  FOR t IN (SELECT table_name FROM dba_tables WHERE owner = 'LAPSTORE' AND table_name = 'VARIANT_TS_DEMO') LOOP
    EXECUTE IMMEDIATE 'DROP TABLE lapstore.variant_ts_demo PURGE';
  END LOOP;
  FOR ts IN (SELECT tablespace_name FROM dba_tablespaces WHERE tablespace_name = 'TS_DEMO') LOOP
    EXECUTE IMMEDIATE 'DROP TABLESPACE ts_demo INCLUDING CONTENTS AND DATAFILES';
  END LOOP;
END;
/

PROMPT >>> 2.1. Tao tablespace moi TS_DEMO (20M, AUTOEXTEND ON NEXT 5M MAXSIZE 100M):
CREATE SMALLFILE TABLESPACE ts_demo
  DATAFILE '/opt/oracle/oradata/FREE/LAPTOP/ts_demo01.dbf' SIZE 20M
  AUTOEXTEND ON NEXT 5M MAXSIZE 100M;

ALTER USER lapstore QUOTA UNLIMITED ON ts_demo;

PROMPT >>> 2.2. Copy du lieu that tu bang LAPSTORE.PRODUCT_VARIANT (TS_LAPSTORE) sang TS_DEMO:
CREATE TABLE lapstore.variant_ts_demo TABLESPACE ts_demo AS
SELECT id, sku, variant_name, current_price
FROM lapstore.product_variant;

PROMPT >>> 2.3. Truy van kiem chung datafile, vi tri tablespace cua 2 bang va du lieu vua copy:
SELECT tablespace_name, file_name, ROUND(bytes/1024/1024) AS size_mb, autoextensible
FROM dba_data_files
WHERE tablespace_name IN ('TS_LAPSTORE', 'TS_DEMO')
ORDER BY tablespace_name;

SELECT table_name, tablespace_name
FROM dba_tables
WHERE owner = 'LAPSTORE' AND table_name IN ('PRODUCT_VARIANT', 'VARIANT_TS_DEMO')
ORDER BY table_name;

SELECT COUNT(*) AS so_bien_the_da_copy FROM lapstore.variant_ts_demo;

SELECT id, sku, variant_name, current_price
FROM lapstore.variant_ts_demo
ORDER BY id
FETCH FIRST 5 ROWS ONLY;

PROMPT >>> 2.4. Chuyen TS_DEMO sang READ ONLY va thu xoa du lieu (mong doi: ORA-00372 chan ghi):
ALTER TABLESPACE ts_demo READ ONLY;
DELETE FROM lapstore.variant_ts_demo WHERE ROWNUM = 1;

PAUSE >> Nhan Enter de don sach TS_DEMO va sang [3/3] Kiem tra danh sach Backup co san <<

PROMPT >>> 2.5. Mo lai READ WRITE va xoa sach bang thu nghiem + tablespace TS_DEMO:
ALTER TABLESPACE ts_demo READ WRITE;
DROP TABLE lapstore.variant_ts_demo PURGE;
ALTER USER lapstore QUOTA 0 ON ts_demo;
DROP TABLESPACE ts_demo INCLUDING CONTENTS AND DATAFILES;
SELECT tablespace_name, status FROM dba_tablespaces ORDER BY 1;

PROMPT
PROMPT ============================================================
PROMPT [3/3] KIEM TRA CAC BAN SAO LUU CO SAN (DATA PUMP .DMP & RMAN TAG)
PROMPT ============================================================
CONNECT / AS SYSDBA

PROMPT >>> 3.1. Cac tep sao luu Data Pump (.dmp) trong /opt/oracle/oradata/dpdump:
HOST ls -lht /opt/oracle/oradata/dpdump/*.dmp 2>/dev/null || echo "(Chua co file .dmp)"

PROMPT >>> 3.2. Cac ban sao luu RMAN (v$backup_piece, trang thai AVAILABLE):
SELECT recid, tag, handle,
       ROUND(bytes/1024/1024, 2) AS size_mb,
       TO_CHAR(completion_time, 'YYYY-MM-DD HH24:MI:SS') AS thoi_gian
FROM v$backup_piece
WHERE status = 'A'
ORDER BY completion_time DESC
FETCH FIRST 10 ROWS ONLY;

PROMPT
PROMPT ============================================================
PROMPT HOAN TAT [M8] QUAN TRI! BUOC TIEP THEO (NEU CHAY LIVE KHOI PHUC):
PROMPT   1) Sao luu Ban #2 (du lieu moi): @/tmp/laptop-db/03_quan_tri/04_import_export/04_sao_luu_theo_thoi_gian.sql
PROMPT   2) Nap lai Ban #1 (du lieu cu):  @/tmp/laptop-db/03_quan_tri/04_import_export/06_khoi_phuc_chon_file.sql
PROMPT   -> Quay lai trinh duyet bam F5 de thay toan bo du lieu vua them bien mat!
PROMPT ============================================================
SET DEFINE OFF
