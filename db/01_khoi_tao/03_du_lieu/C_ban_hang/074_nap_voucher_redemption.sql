-- Dữ liệu cho bảng voucher_redemption (module C). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 074.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO voucher_redemption (voucher_id, order_id, customer_id, customer_phone, status, discount_amount, reserved_at, used_at)
SELECT v.id, o.id, o.customer_id, o.customer_phone, m.st, m.amt, o.placed_at,
       CASE WHEN m.st = 'USED' THEN o.completed_at END
FROM (
    SELECT 'NEWUSER' AS vcode, 'CT2611-0001' AS code, 'USED' AS st, 500000 AS amt FROM dual
    UNION ALL SELECT 'NEWUSER', 'CT2611-0002', 'USED', 500000 FROM dual
    UNION ALL SELECT 'FREESHIP', 'LS2611-0002', 'RESERVED', 30000 FROM dual
) m
JOIN voucher v ON v.code = m.vcode
JOIN customer_order o ON o.order_code = m.code;

