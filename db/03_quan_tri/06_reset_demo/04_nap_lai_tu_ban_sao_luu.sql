-- ============================================================
-- NAP LAI DU LIEU tu ban sao luu Data Pump lapstore_baseline.dmp (thay cho nap tu file INSERT).
-- Impdp DATA_ONLY nap vao bang da co san nen phai TAT khoa ngoai truoc, nap xong BAT lai (Data Pump khong tu sap thu tu cha-con).
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT lapstore/LapStore_2026@//localhost:1521/LAPTOP
PROMPT === 1. Tat khoa ngoai va lam rong cac bang ===
BEGIN
  FOR c IN (SELECT table_name, constraint_name FROM user_constraints WHERE constraint_type = 'R' AND status = 'ENABLED') LOOP
    EXECUTE IMMEDIATE 'ALTER TABLE ' || c.table_name || ' DISABLE CONSTRAINT ' || c.constraint_name;
  END LOOP;
  FOR t IN (SELECT table_name FROM user_tables) LOOP
    EXECUTE IMMEDIATE 'TRUNCATE TABLE ' || t.table_name;
  END LOOP;
END;
/
PAUSE >> Enter de import du lieu tu lapstore_baseline.dmp <<
HOST impdp lapstore/LapStore_2026@//localhost:1521/LAPTOP directory=DP_DIR dumpfile=lapstore_baseline.dmp logfile=imp_baseline.log schemas=LAPSTORE content=DATA_ONLY table_exists_action=APPEND
PROMPT === 2. Bat lai khoa ngoai ===
BEGIN
  FOR c IN (SELECT table_name, constraint_name FROM user_constraints WHERE constraint_type = 'R' AND status = 'DISABLED') LOOP
    EXECUTE IMMEDIATE 'ALTER TABLE ' || c.table_name || ' ENABLE CONSTRAINT ' || c.constraint_name;
  END LOOP;
END;
/
SELECT COUNT(*) AS so_san_pham FROM product;
SELECT COUNT(*) AS so_don_hang FROM customer_order;
