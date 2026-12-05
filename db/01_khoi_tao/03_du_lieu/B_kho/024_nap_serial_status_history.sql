-- Dữ liệu cho bảng serial_status_history (module B). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 024.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Lịch sử trạng thái serial: nhập kho
INSERT INTO serial_status_history (serial_id, from_status, to_status, to_branch_id, ref_type, ref_id, changed_by, changed_at)
SELECT s.id, NULL, 'IN_STOCK', s.branch_id, 'RECEIPT', i.receipt_id, a.id, SYSTIMESTAMP - NUMTODSINTERVAL(20, 'DAY')
FROM serial_item s JOIN goods_receipt_item i ON i.id = s.goods_receipt_item_id JOIN app_user a ON a.username = 'admin';

-- Lịch sử trạng thái serial: bán
INSERT INTO serial_status_history (serial_id, from_status, to_status, from_branch_id, ref_type, ref_id, changed_by, changed_at)
SELECT s.id, 'IN_STOCK', 'SOLD', s.branch_id, 'ORDER', o.id, o.handled_by, s.sold_at
FROM serial_item s JOIN order_item oi ON oi.id = s.order_item_id JOIN customer_order o ON o.id = oi.order_id
WHERE s.status = 'SOLD';

