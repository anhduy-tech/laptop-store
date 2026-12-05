-- ============================================================
-- 00_xoa_pdb_laptop.sql | XOA PDB LAPTOP CU DE LAM LAI TU DAU (an toan khi chua co PDB)
-- Chay bang SYS o CDB$ROOT. Xoa PDB = xoa SACH tablespace, user, role, profile, du lieu ben trong.
-- Nho dung ung dung Spring Boot truoc khi chay.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER = CDB$ROOT;
DECLARE
  n NUMBER;
BEGIN
  SELECT COUNT(*) INTO n FROM v$pdbs WHERE name = 'LAPTOP';
  IF n = 0 THEN
    DBMS_OUTPUT.PUT_LINE('Khong co PDB LAPTOP, khong can xoa.');
    RETURN;
  END IF;
  BEGIN
    EXECUTE IMMEDIATE 'ALTER PLUGGABLE DATABASE laptop CLOSE IMMEDIATE';
  EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Bo qua buoc dong PDB: ' || SQLERRM);
  END;
  EXECUTE IMMEDIATE 'DROP PLUGGABLE DATABASE laptop INCLUDING DATAFILES';
  DBMS_OUTPUT.PUT_LINE('Da xoa PDB LAPTOP.');
END;
/
SELECT name, open_mode FROM v$pdbs;
