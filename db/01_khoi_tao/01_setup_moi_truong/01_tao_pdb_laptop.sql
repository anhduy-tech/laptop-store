-- ============================================================
-- 01_tao_pdb_laptop.sql | TAO PDB LAPTOP tu PDB$SEED (slide Chuong 1: Create from Template)
-- Chay bang SYS o CDB$ROOT. Kiem tra duong dan PDB mau truoc:
--   SELECT name FROM v$datafile WHERE con_id = (SELECT con_id FROM v$pdbs WHERE name='PDB$SEED');
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT / AS SYSDBA
WHENEVER SQLERROR EXIT SQL.SQLCODE
SHOW CON_NAME
SELECT name, open_mode FROM v$pdbs;

CREATE PLUGGABLE DATABASE laptop
  ADMIN USER laptop_admin IDENTIFIED BY "LaptopAdmin_2026"
  ROLES = (DBA)
  FILE_NAME_CONVERT = ('/opt/oracle/oradata/FREE/pdbseed/',
                       '/opt/oracle/oradata/FREE/LAPTOP/');

ALTER PLUGGABLE DATABASE laptop OPEN;
ALTER PLUGGABLE DATABASE laptop SAVE STATE;
SELECT name, open_mode FROM v$pdbs;
WHENEVER SQLERROR CONTINUE
