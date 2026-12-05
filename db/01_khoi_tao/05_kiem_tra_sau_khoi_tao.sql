-- ============================================================
-- DE THI MUC 2 - chung minh: bang nam trong tablespace moi, khoa chinh/khoa ngoai/rang buoc, du lieu >= 5 ban ghi moi bang
-- Chay bang LAPSTORE sau khi da tao bang va nap du lieu.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT lapstore/LapStore_2026@//localhost:1521/LAPTOP
COL table_name FORMAT A34
COL tablespace_name FORMAT A16
COL constraint_name FORMAT A38
COL r_constraint_name FORMAT A38
PROMPT === 1. Du lieu cua de tai nam trong tablespace nao ===
SELECT default_tablespace, temporary_tablespace FROM user_users;
SELECT tablespace_name, COUNT(*) AS so_bang FROM user_tables GROUP BY tablespace_name;
SELECT tablespace_name, segment_type, COUNT(*) AS so_segment FROM user_segments GROUP BY tablespace_name, segment_type ORDER BY 3 DESC;

PROMPT === 2. Khoa chinh, khoa ngoai, rang buoc (CHECK, UNIQUE, NOT NULL) ===
SELECT CASE constraint_type WHEN 'P' THEN 'PRIMARY KEY' WHEN 'R' THEN 'FOREIGN KEY' WHEN 'U' THEN 'UNIQUE' WHEN 'C' THEN 'CHECK / NOT NULL' END AS loai, COUNT(*) AS so_luong
FROM user_constraints GROUP BY constraint_type ORDER BY so_luong DESC;
SELECT table_name, constraint_name, r_constraint_name FROM user_constraints
WHERE constraint_type = 'R' AND table_name IN ('PRODUCT', 'ORDER_ITEM', 'CUSTOMER_ORDER') ORDER BY table_name, constraint_name;

PROMPT === 3. So dong tung bang (de thi: toi thieu 5 ban ghi moi bang) ===
DECLARE
  n NUMBER; thieu NUMBER := 0; tong NUMBER := 0;
BEGIN
  FOR t IN (SELECT table_name FROM user_tables ORDER BY table_name) LOOP
    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM "' || t.table_name || '"' INTO n;
    tong := tong + 1;
    IF n < 5 THEN
      thieu := thieu + 1;
      DBMS_OUTPUT.PUT_LINE(RPAD(t.table_name, 34) || LPAD(n, 5) || '   <-- CHUA DU 5 BAN GHI');
    END IF;
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('Tong so bang: ' || tong || ' | bang chua du 5 ban ghi: ' || thieu);
END;
/

DECLARE n NUMBER;
BEGIN
  FOR t IN (SELECT table_name FROM user_tables ORDER BY table_name) LOOP
    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM "' || t.table_name || '"' INTO n;
    DBMS_OUTPUT.PUT_LINE(RPAD(t.table_name, 34) || LPAD(n, 5));
  END LOOP;
END;
/
