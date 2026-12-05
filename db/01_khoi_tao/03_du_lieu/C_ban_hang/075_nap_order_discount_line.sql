-- Dữ liệu cho bảng order_discount_line (module C). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 075.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO order_discount_line (order_id, source_type, source_id, name_snapshot, amount, reason)
SELECT o.id, m.stype, COALESCE(v.id, c.id), m.nm, m.amt, m.rs
FROM (
    SELECT 'CT2611-0001' AS code, 'VOUCHER' AS stype, 'NEWUSER' AS ref, 'NEWUSER' AS nm, 500000 AS amt, 'Voucher khách mới' AS rs FROM dual
    UNION ALL SELECT 'CT2611-0002', 'VOUCHER', 'NEWUSER', 'NEWUSER', 500000, 'Voucher khách mới' FROM dual
    UNION ALL SELECT 'LS2611-0002', 'VOUCHER', 'FREESHIP', 'FREESHIP', 30000, 'Miễn phí vận chuyển' FROM dual
) m
JOIN customer_order o ON o.order_code = m.code
LEFT JOIN voucher v ON v.code = m.ref
LEFT JOIN campaign c ON c.code = m.ref AND v.id IS NULL;

