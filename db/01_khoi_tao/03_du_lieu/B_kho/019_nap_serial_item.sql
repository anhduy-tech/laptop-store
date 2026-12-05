-- Dữ liệu cho bảng serial_item (module B). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 019.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Serial từng máy (IN_STOCK)
INSERT INTO serial_item (variant_id, serial_number, branch_id, status, goods_receipt_item_id, cost_price)
SELECT i.variant_id, v.sku || '-' || LPAD(n.k, 3, '0'), r.branch_id, 'IN_STOCK', i.id, i.unit_cost
FROM goods_receipt_item i
JOIN goods_receipt r ON r.id = i.receipt_id
JOIN product_variant v ON v.id = i.variant_id
JOIN (SELECT LEVEL AS k FROM dual CONNECT BY LEVEL <= 20) n ON n.k <= i.quantity;

