-- ============================================================
-- 05_truy_van_ban_sao_luu.sql | Truy van tat ca ban sao luu (Data Pump + RMAN), log va dung luong dia
-- Cach chay: @/tmp/laptop-db/03_quan_tri/04_import_export/05_truy_van_ban_sao_luu.sql
-- ============================================================
SET ECHO ON
SET DEFINE OFF
SET LINESIZE 200 PAGESIZE 60 WRAP OFF FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON

CONNECT / AS SYSDBA

COL log_mode       FORMAT A16
COL file_type      FORMAT A22
COL status         FORMAT A22
COL input_type     FORMAT A16
COL start_time     FORMAT A20
COL end_time       FORMAT A20
COL output_bytes_display FORMAT A12
COL tag            FORMAT A24
COL handle         FORMAT A54

PROMPT
PROMPT ============================================================
PROMPT [1/4] DANH SACH BAN SAO LUU DATA PUMP (.dmp) VA LOG (.log)
PROMPT ============================================================
HOST ls -lht /opt/oracle/oradata/dpdump 2>/dev/null || echo "(Thu muc dpdump trong)"
PROMPT >>> 8 dong cuoi cua file log export/import moi nhat:
HOST LATEST=$(ls -t /opt/oracle/oradata/dpdump/*.log 2>/dev/null | head -n 1); if [ -n "$LATEST" ]; then echo "--- $LATEST ---"; tail -n 8 "$LATEST"; else echo "(Chua co file log)"; fi

PROMPT
PROMPT ============================================================
PROMPT [2/4] CHE DO LOG, DUNG LUONG FRA VA LICH SU JOB RMAN
PROMPT ============================================================
SELECT log_mode FROM v$database;

SELECT file_type, percent_space_used, percent_space_reclaimable, number_of_files
FROM v$recovery_area_usage
WHERE number_of_files > 0;

SELECT session_key,
       input_type,
       status,
       TO_CHAR(start_time, 'YYYY-MM-DD HH24:MI:SS') AS start_time,
       TO_CHAR(end_time, 'YYYY-MM-DD HH24:MI:SS') AS end_time,
       output_bytes_display
FROM v$rman_backup_job_details
ORDER BY session_key DESC
FETCH FIRST 10 ROWS ONLY;

PROMPT
PROMPT ============================================================
PROMPT [3/4] CHI TIET CAC BAN BACKUP RMAN (TAG, FILE VAT LY)
PROMPT ============================================================
SELECT recid,
       NVL(tag, '-') AS tag,
       status,
       TO_CHAR(completion_time, 'YYYY-MM-DD HH24:MI:SS') AS start_time,
       handle
FROM v$backup_piece
WHERE handle IS NOT NULL
ORDER BY completion_time DESC
FETCH FIRST 20 ROWS ONLY;

HOST ls -lht /tmp/laptop*.bkp /tmp/c-* 2>/dev/null || echo "(Khong co tep RMAN trong /tmp)"

PROMPT
PROMPT ============================================================
PROMPT [4/4] DUNG LUONG O DIA CAC THU MUC TRONG CONTAINER
PROMPT ============================================================
HOST du -sh /tmp /opt/oracle/oradata/dpdump /opt/oracle/oradata/fra /opt/oracle/oradata/FREE/LAPTOP 2>/dev/null
