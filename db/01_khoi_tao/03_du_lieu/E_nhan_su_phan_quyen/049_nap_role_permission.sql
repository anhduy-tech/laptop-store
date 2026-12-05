-- Dữ liệu cho bảng role_permission (module E). Nguồn gốc: V6__stock_hold_release_permission.sql. Thứ tự chạy toàn cục: 049.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO role_permission (role_id, permission_id)
SELECT r.id, p.id FROM role r JOIN permission p ON p.code = 'STOCK_HOLD_RELEASE'
WHERE r.code IN ('WAREHOUSE_PROMO', 'ADMIN');

