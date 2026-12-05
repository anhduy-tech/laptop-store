-- ============================================================
-- 03_kiem_tra_phan_quyen.sql | DEMO: dang nhap bang tung user ung dung, thu thao tac duoc / khong duoc
-- Ket qua mong doi duoc ghi ngay duoi moi lenh. Nhap Enter de sang buoc tiep.
-- ============================================================
SET ECHO ON
SET LINESIZE 200 PAGESIZE 50 FEEDBACK ON VERIFY OFF SQLBLANKLINES ON
PROMPT === 1. Cong SHOP (khach hang) ===
CONNECT lap_app_shop/AppShop_2026@//localhost:1521/LAPTOP
SELECT COUNT(*) AS so_san_pham FROM lapstore.product;
-- Mong doi: doc duoc danh muc
SELECT COUNT(*) FROM lapstore.app_user;
-- Mong doi: ORA-00942 (khach hang khong duoc thay tai khoan nhan vien)
DELETE FROM lapstore.product;
-- Mong doi: ORA-01031 (khong co quyen xoa san pham)
PAUSE >> Enter <<

PROMPT === 2. Cong SALES (ban hang) ===
CONNECT lap_app_sales/AppSales_2026@//localhost:1521/LAPTOP
SELECT COUNT(*) AS so_don FROM lapstore.customer_order;
-- Mong doi: doc duoc don hang
UPDATE lapstore.product_variant SET current_price = current_price WHERE 1 = 0;
-- Mong doi: ORA-01031 (ban hang khong duoc sua gia/cau hinh)
CREATE TABLE lapstore.hack (id NUMBER);
-- Mong doi: ORA-01031 (khong co quyen tao bang)
ROLLBACK;
PAUSE >> Enter <<

PROMPT === 3. Cong WAREHOUSE (kho) ===
CONNECT lap_app_warehouse/AppWarehouse_2026@//localhost:1521/LAPTOP
UPDATE lapstore.product_variant SET current_price = current_price WHERE 1 = 0;
-- Mong doi: thanh cong (0 dong) - kho duoc sua thong tin san pham
SELECT COUNT(*) FROM lapstore.refund;
-- Mong doi: ORA-00942 (kho khong duoc xem hoan tien)
ROLLBACK;
PAUSE >> Enter <<

PROMPT === 4. Cong ADMIN ===
CONNECT lap_app_admin/AppAdmin_2026@//localhost:1521/LAPTOP
SELECT COUNT(*) AS so_nguoi_dung FROM lapstore.app_user;
DROP TABLE lapstore.brand;
-- Mong doi: ORA-01031 (ke ca admin ung dung cung khong co DDL)
PAUSE >> Enter <<

PROMPT === 5. Tong ket quyen theo role (SYS) ===
CONNECT / AS SYSDBA
ALTER SESSION SET CONTAINER = LAPTOP;
COL grantee FORMAT A18
SELECT grantee, COUNT(*) AS so_quyen_bang FROM dba_tab_privs WHERE owner = 'LAPSTORE' AND grantee LIKE 'LAP_R_%' GROUP BY grantee ORDER BY grantee;
