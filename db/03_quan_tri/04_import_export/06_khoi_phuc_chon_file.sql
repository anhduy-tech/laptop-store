-- ============================================================
-- 06_khoi_phuc_chon_file.sql | Khoi phuc du lieu schema LAPSTORE tu file .dmp do nguoi dung nhap ten
-- Cach chay: @/tmp/laptop-db/03_quan_tri/04_import_export/06_khoi_phuc_chon_file.sql
-- ============================================================
SET ECHO ON
SET DEFINE ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON

CONNECT lapstore/LapStore_2026@//localhost:1521/LAPTOP

PROMPT === Danh sach file sao luu Data Pump (.dmp) hien co ===
HOST ls -lht /opt/oracle/oradata/dpdump/*.dmp 2>/dev/null || echo "(Chua co file .dmp nao trong /opt/oracle/oradata/dpdump)"

ACCEPT p_dumpfile CHAR PROMPT 'Nhap ten file .dmp muon khoi phuc (vd: lapstore_20261211_151500.dmp): '

PROMPT === Kiem tra file da chon: /opt/oracle/oradata/dpdump/&p_dumpfile ===
HOST ls -lh "/opt/oracle/oradata/dpdump/&p_dumpfile"
PAUSE >> Neu file dung va ton tai, nhan Enter de BAT DAU khoi phuc (Ctrl+C de huy) <<

PROMPT === 1. Tat khoa ngoai va lam rong 69 bang truoc khi nap ===
BEGIN
  FOR c IN (SELECT table_name, constraint_name FROM user_constraints WHERE constraint_type = 'R' AND status = 'ENABLED') LOOP
    EXECUTE IMMEDIATE 'ALTER TABLE ' || c.table_name || ' DISABLE CONSTRAINT ' || c.constraint_name;
  END LOOP;
  FOR t IN (SELECT table_name FROM user_tables) LOOP
    EXECUTE IMMEDIATE 'TRUNCATE TABLE ' || t.table_name;
  END LOOP;
END;
/

PROMPT === 2. Nap du lieu tu file &p_dumpfile ===
HOST impdp lapstore/LapStore_2026@//localhost:1521/LAPTOP directory=DP_DIR dumpfile=&p_dumpfile logfile=imp_&p_dumpfile..log schemas=LAPSTORE content=DATA_ONLY table_exists_action=APPEND

PROMPT === 3. Bat lai toan bo khoa ngoai ===
BEGIN
  FOR c IN (SELECT table_name, constraint_name FROM user_constraints WHERE constraint_type = 'R' AND status = 'DISABLED') LOOP
    EXECUTE IMMEDIATE 'ALTER TABLE ' || c.table_name || ' ENABLE CONSTRAINT ' || c.constraint_name;
  END LOOP;
END;
/

PROMPT === 4. Kiem tra so dong sau khi khoi phuc ===
SELECT (SELECT COUNT(*) FROM product) AS so_san_pham,
       (SELECT COUNT(*) FROM serial_item) AS so_serial,
       (SELECT COUNT(*) FROM customer_order) AS so_don_hang,
       (SELECT COUNT(*) FROM shift_assignment) AS so_phan_ca
FROM dual;
