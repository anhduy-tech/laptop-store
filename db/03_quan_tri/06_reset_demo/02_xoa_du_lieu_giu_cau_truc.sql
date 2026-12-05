-- ============================================================
-- XOA DU LIEU, GIU CAU TRUC: tat khoa ngoai -> TRUNCATE moi bang -> bat lai khoa ngoai. Chay bang LAPSTORE.
-- Quyen GRANT cho role/user ung dung van con vi bang khong bi DROP.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT lapstore/LapStore_2026@//localhost:1521/LAPTOP
PAUSE >> Se XOA SACH du lieu moi bang cua LAPSTORE. Ctrl+C de huy, Enter de tiep tuc <<
BEGIN
  FOR c IN (SELECT table_name, constraint_name FROM user_constraints WHERE constraint_type = 'R' AND status = 'ENABLED') LOOP
    EXECUTE IMMEDIATE 'ALTER TABLE ' || c.table_name || ' DISABLE CONSTRAINT ' || c.constraint_name;
  END LOOP;
  FOR t IN (SELECT table_name FROM user_tables) LOOP
    EXECUTE IMMEDIATE 'TRUNCATE TABLE ' || t.table_name;
  END LOOP;
  FOR c IN (SELECT table_name, constraint_name FROM user_constraints WHERE constraint_type = 'R' AND status = 'DISABLED') LOOP
    EXECUTE IMMEDIATE 'ALTER TABLE ' || c.table_name || ' ENABLE CONSTRAINT ' || c.constraint_name;
  END LOOP;
END;
/
DECLARE n NUMBER; tong NUMBER := 0;
BEGIN
  FOR t IN (SELECT table_name FROM user_tables) LOOP
    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM "' || t.table_name || '"' INTO n; tong := tong + n;
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('Tong so dong con lai trong schema: ' || tong);
END;
/
