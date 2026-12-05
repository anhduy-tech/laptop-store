-- ============================================================
-- XOA TAT CA BANG roi TAO LAI cau truc + du lieu (giu nguyen user, tablespace, role va quyen o muc he thong).
-- Luu y: quyen GRANT tren bang mat khi DROP TABLE, nen sau khi chay xong phai chay lai 04_bao_mat_ung_dung/02_cap_quyen_theo_vai_tro.sql
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF TRIMSPOOL ON SQLBLANKLINES ON SERVEROUTPUT ON
CONNECT lapstore/LapStore_2026@//localhost:1521/LAPTOP
PAUSE >> Se DROP toan bo bang cua LAPSTORE. Ctrl+C de huy, Enter de tiep tuc <<
BEGIN
  FOR t IN (SELECT table_name FROM user_tables) LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS PURGE';
  END LOOP;
END;
/
SELECT COUNT(*) AS so_bang_con_lai FROM user_tables;
@@../../01_khoi_tao/02_tao_bang/00_chay_tao_bang.sql
@@../../01_khoi_tao/03_du_lieu/00_chay_du_lieu.sql
@@../../01_khoi_tao/04_bao_mat_ung_dung/02_cap_quyen_theo_vai_tro.sql
