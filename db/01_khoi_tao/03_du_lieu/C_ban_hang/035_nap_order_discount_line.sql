-- Dữ liệu cho bảng order_discount_line (module C). Nguồn gốc: V2__seed_sample_data.sql. Thứ tự chạy toàn cục: 035.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Dòng giảm giá theo voucher
INSERT INTO order_discount_line (order_id, source_type, source_id, name_snapshot, amount, reason)
SELECT o.id, 'VOUCHER', v.id, v.code, o.discount_total, 'Áp dụng voucher LAP10'
FROM voucher v JOIN customer_order o ON o.order_code IN ('LS2611-0003', 'LS2611-0006') WHERE v.code = 'LAP10';

