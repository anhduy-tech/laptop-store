-- Dữ liệu cho bảng voucher_redemption (module C). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 034.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Lượt dùng voucher LAP10
INSERT INTO voucher_redemption (voucher_id, order_id, customer_id, customer_phone, status, discount_amount, reserved_at, used_at)
SELECT v.id, o.id, o.customer_id, o.customer_phone, 'USED', o.discount_total, o.placed_at, o.completed_at
FROM voucher v JOIN customer_order o ON o.order_code IN ('LS2611-0003', 'LS2611-0006') WHERE v.code = 'LAP10';

