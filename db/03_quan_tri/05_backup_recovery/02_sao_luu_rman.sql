-- ============================================================
-- Sao luu PDB LAPTOP bang RMAN (full / incremental level 0). Can ARCHIVELOG.
-- Nho copy ca thu muc db vao /tmp/laptop-db trong container.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT / AS SYSDBA
SELECT log_mode FROM v$database;
HOST rman target / cmdfile=/tmp/laptop-db/03_quan_tri/05_backup_recovery/rman_sao_luu.rman
PROMPT Backup tang dan (incremental level 1) chay trong RMAN: BACKUP INCREMENTAL LEVEL 1 PLUGGABLE DATABASE laptop;
