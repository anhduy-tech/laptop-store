-- Dữ liệu cho bảng role_permission (module E). Nguồn gốc: V5__stocktake_permission.sql. Thứ tự chạy toàn cục: 047.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO role_permission (role_id, permission_id)
SELECT r.id, p.id FROM role r JOIN permission p ON p.code = 'STOCK_STOCKTAKE'
WHERE r.code IN ('WAREHOUSE_PROMO', 'ADMIN');

