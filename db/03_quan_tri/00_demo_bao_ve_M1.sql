-- ============================================================
-- 00_demo_bao_ve_M1.sql | Kich ban [M1] kiem chung ha tang Oracle 26ai (dung tung phan cho bam Enter)
-- Cach chay trong sqlplus /nolog:
--   @/tmp/laptop-db/03_quan_tri/00_demo_bao_ve_M1.sql
-- ============================================================
SET ECHO ON
SET DEFINE OFF
SET LINESIZE 200 PAGESIZE 60 WRAP OFF TRIMSPOOL ON FEEDBACK ON VERIFY OFF SQLBLANKLINES ON

CONNECT / AS SYSDBA

COL name            FORMAT A14
COL open_mode       FORMAT A14
COL restricted      FORMAT A12
COL log_mode        FORMAT A16
COL tablespace_name FORMAT A18
COL file_name       FORMAT A52
COL autoextensible  FORMAT A14
COL username        FORMAT A20
COL quota           FORMAT A14
COL account_status  FORMAT A18
COL profile         FORMAT A18
COL default_tablespace FORMAT A18

PROMPT
PROMPT ============================================================
PROMPT [1/5] KIEM TRA PDB LAPTOP VA CHE DO ARCHIVELOG
PROMPT ============================================================
SELECT name, open_mode, restricted FROM v$pdbs WHERE name = 'LAPTOP';
SELECT log_mode FROM v$database;

PAUSE >> Nhan Enter de sang [2/5] Tablespace TS_LAPSTORE, AUTOEXTEND va Quota <<

PROMPT
PROMPT ============================================================
PROMPT [2/5] VAO PDB LAPTOP - TABLESPACE, AUTOEXTEND VA QUOTA
PROMPT ============================================================
ALTER SESSION SET CONTAINER = LAPTOP;

SELECT tablespace_name, file_name,
       ROUND(bytes / 1024 / 1024) AS size_mb,
       autoextensible,
       ROUND(maxbytes / 1024 / 1024) AS max_mb
FROM dba_data_files
WHERE tablespace_name = 'TS_LAPSTORE';

SELECT username, tablespace_name,
       CASE WHEN max_bytes = -1 THEN 'UNLIMITED' ELSE TO_CHAR(max_bytes) END AS quota
FROM dba_ts_quotas
WHERE tablespace_name = 'TS_LAPSTORE'
ORDER BY username;

PAUSE >> Nhan Enter de sang [3/5] Dem 69 bang, 140 khoa ngoai, 18 VIEW AI <<

PROMPT
PROMPT ============================================================
PROMPT [3/5] DEM SO BANG (69), KHOA NGOAI (140) VA VIEW CHI DOC (18)
PROMPT ============================================================
SELECT (SELECT COUNT(*) FROM dba_tables WHERE owner = 'LAPSTORE') AS so_bang,
       (SELECT COUNT(*) FROM dba_constraints WHERE owner = 'LAPSTORE' AND constraint_type = 'R') AS so_fk,
       (SELECT COUNT(*) FROM dba_views WHERE owner = 'LAPSTORE') AS so_view
FROM dual;

PAUSE >> Nhan Enter de sang [4/5] Liet ke 10 user (1 owner + 5 app + 4 AI) <<

PROMPT
PROMPT ============================================================
PROMPT [4/5] 10 USER UNG DUNG VA AI CUNG PROFILE, TABLESPACE
PROMPT ============================================================
SELECT username, account_status, profile, default_tablespace
FROM dba_users
WHERE username LIKE 'LAP%'
ORDER BY username;

PAUSE >> Nhan Enter de sang [5/5] Phien ket noi 5 cong (v$session) va file backup <<

PROMPT
PROMPT ============================================================
PROMPT [5/5] PHIEN DANG KET NOI TU 5 CONG WEB VA FILE DUMP / BACKUP
PROMPT ============================================================
SELECT username, COUNT(*) AS so_session
FROM v$session
WHERE username LIKE 'LAP%'
GROUP BY username
ORDER BY username;

PROMPT >>> Kiem tra tep Data Pump (.dmp) va RMAN backup (.bkp):
HOST ls -lh /opt/oracle/oradata/dpdump /tmp/laptop*.bkp 2>/dev/null || echo "(Chua chay backup/export truoc buoi demo)"

PROMPT
PROMPT === HOAN TAT [M1] - CHUYEN SANG TAB 2 ADMIN (:8084) ===
