-- Dữ liệu cho bảng voucher (module C). Nguồn gốc: V10__seed_exam_topup.sql. Thứ tự chạy toàn cục: 072.
SET DEFINE OFF
SET SQLBLANKLINES ON
INSERT INTO voucher (code, name, audience, discount_type, discount_value, max_discount, min_order, total_limit, per_customer_limit, used_count, reserved_count, stackable_with_campaign, start_at, end_at, status)
VALUES ('STUDENT5', 'Sinh viên giảm 5%', 'PERSONAL', 'PERCENT', 5, 1000000, 8000000, 50, 1, 1, 0, FALSE,
        SYSTIMESTAMP - NUMTODSINTERVAL(10, 'DAY'), SYSTIMESTAMP + NUMTODSINTERVAL(90, 'DAY'), 'ACTIVE');

INSERT INTO voucher (code, name, audience, discount_type, discount_value, max_discount, min_order, total_limit, per_customer_limit, used_count, reserved_count, stackable_with_campaign, start_at, end_at, status)
VALUES ('FREESHIP', 'Miễn phí vận chuyển', 'PUBLIC', 'AMOUNT', 30000, NULL, 5000000, 200, 2, 0, 0, TRUE,
        SYSTIMESTAMP - NUMTODSINTERVAL(2, 'DAY'), SYSTIMESTAMP + NUMTODSINTERVAL(45, 'DAY'), 'ACTIVE');

