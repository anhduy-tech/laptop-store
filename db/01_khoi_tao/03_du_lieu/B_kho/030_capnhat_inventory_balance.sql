-- Dữ liệu cho bảng inventory_balance (module B). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 030.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Cập nhật số lượng đang giữ
UPDATE inventory_balance b SET b.held_qty = (SELECT NVL(SUM(h.quantity), 0) FROM stock_hold h WHERE h.variant_id = b.variant_id AND h.branch_id = b.branch_id AND h.status = 'ACTIVE');

