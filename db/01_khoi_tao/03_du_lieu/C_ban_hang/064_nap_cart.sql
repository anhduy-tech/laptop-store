-- Dữ liệu cho bảng cart (module C). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 064.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- ---------- Giỏ hàng, địa chỉ khách ----------
INSERT INTO cart (cart_token, customer_id, status, expires_at)
SELECT m.tok, c.id, m.st, SYSTIMESTAMP + NUMTODSINTERVAL(m.d, 'DAY')
FROM (
    SELECT '8a1f0000-0000-4000-8000-000000000001' AS tok, '0901234567' AS phone, 'ACTIVE' AS st, 7 AS d FROM dual
    UNION ALL SELECT '8a1f0000-0000-4000-8000-000000000002', '0912345678', 'ACTIVE', 7 FROM dual
    UNION ALL SELECT '8a1f0000-0000-4000-8000-000000000003', '0933456789', 'ORDERED', 7 FROM dual
    UNION ALL SELECT '8a1f0000-0000-4000-8000-000000000004', '0944567890', 'ACTIVE', 3 FROM dual
    UNION ALL SELECT '8a1f0000-0000-4000-8000-000000000005', '-', 'ACTIVE', 1 FROM dual
) m LEFT JOIN customer c ON c.phone = NULLIF(m.phone, '-');

