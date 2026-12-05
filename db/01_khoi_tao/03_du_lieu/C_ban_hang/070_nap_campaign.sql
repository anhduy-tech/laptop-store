-- Dữ liệu cho bảng campaign (module C). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 070.
SET DEFINE OFF
SET SQLBLANKLINES ON
-- ---------- Khuyến mãi, voucher ----------
INSERT INTO campaign (code, name, discount_type, discount_value, max_discount, min_order_value, priority, is_stackable, status, start_at, end_at, approved_by)
SELECT 'TET27', 'Mua sắm Tết 2027', 'PERCENT', 5, 1500000, 12000000, 15, FALSE, 'SCHEDULED',
       SYSTIMESTAMP + NUMTODSINTERVAL(60, 'DAY'), SYSTIMESTAMP + NUMTODSINTERVAL(75, 'DAY'), a.id
FROM app_user a WHERE a.username = 'admin';

INSERT INTO campaign (code, name, discount_type, discount_value, max_discount, min_order_value, priority, is_stackable, status, start_at, end_at, approved_by)
SELECT 'GAMING500', 'Gaming giảm 500.000đ', 'AMOUNT', 500000, NULL, 20000000, 12, TRUE, 'ACTIVE',
       SYSTIMESTAMP - NUMTODSINTERVAL(5, 'DAY'), SYSTIMESTAMP + NUMTODSINTERVAL(25, 'DAY'), a.id
FROM app_user a WHERE a.username = 'admin';

