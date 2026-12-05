-- Dữ liệu cho bảng role_permission (module E). Nguồn gốc: V3__product_manage_permission.sql. Thứ tự chạy toàn cục: 045.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO role_permission (role_id, permission_id)
SELECT r.id, p.id FROM role r JOIN permission p ON p.code = 'PRODUCT_MANAGE'
WHERE r.code IN ('WAREHOUSE_PROMO', 'ADMIN');

